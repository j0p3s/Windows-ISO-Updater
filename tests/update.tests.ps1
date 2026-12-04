# Update check: release parsing, version compare, checksum parsing and the verified download (src/41_engine_update.ps1).
$ErrorActionPreference = 'Stop'
$fails = 0
function Check($n, $c) { if ($c) { Microsoft.PowerShell.Utility\Write-Host "PASS $n" } else { Microsoft.PowerShell.Utility\Write-Host "FAIL $n"; $script:fails++ } }
$src = Join-Path $PSScriptRoot '../src/41_engine_update.ps1'
$tokens = $null; $errs = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
Check 'update engine parses' ($errs.Count -eq 0)
$Script:UpdateRepo = 'j0p3s/Windows-ISO-Updater'
foreach ($f in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) { . ([scriptblock]::Create($f.Extent.Text)) }

function Rel($tag, $assets, $draft = $false, $pre = $false) {
    @{ tag_name = $tag; draft = $draft; prerelease = $pre; body = 'notes'; assets = @($assets | ForEach-Object { @{ name = $_; browser_download_url = 'https://evil.example/x' } }) } | ConvertTo-Json -Depth 5
}
$ok = @('Windows-ISO-updater-GUI_v9.1.2.cmd', 'Windows-ISO-updater-GUI_v9.1.2.cmd.sha256')
$i = ConvertTo-UpdateInfo (Rel 'v9.1.2' $ok)
Check 'stable release is parsed' ($i -and $i.Version -eq '9.1.2' -and $i.Name -eq 'Windows-ISO-updater-GUI_v9.1.2.cmd')
Check 'download address is built from the tag, not taken from the JSON' ($i.Url -eq 'https://github.com/j0p3s/Windows-ISO-Updater/releases/download/v9.1.2/Windows-ISO-updater-GUI_v9.1.2.cmd' -and $i.ShaUrl -like '*.cmd.sha256')
Check 'pre-release is ignored' ($null -eq (ConvertTo-UpdateInfo (Rel 'v9.1.2' $ok $false $true)))
Check 'draft is ignored' ($null -eq (ConvertTo-UpdateInfo (Rel 'v9.1.2' $ok $true $false)))
Check 'odd tag is ignored' ($null -eq (ConvertTo-UpdateInfo (Rel '9.1.2-beta' $ok)))
Check 'release without checksum file is ignored' ($null -eq (ConvertTo-UpdateInfo (Rel 'v9.1.2' $ok[0])))
Check 'release without the .cmd is ignored' ($null -eq (ConvertTo-UpdateInfo (Rel 'v9.1.2' $ok[1])))
Check 'garbage JSON gives nothing' ($null -eq (ConvertTo-UpdateInfo 'not json'))
$long = @{ tag_name = 'v9.1.2'; draft = $false; prerelease = $false; body = ('x' * 5000); assets = @(@{ name = $ok[0] }, @{ name = $ok[1] }) } | ConvertTo-Json -Depth 5
Check 'long release notes are shortened' ((ConvertTo-UpdateInfo $long).Notes.Length -lt 1000)

Check 'newer patch' (Test-UpdateNewer '4.7.6' '4.7.5')
Check 'same version is not newer' (-not (Test-UpdateNewer '4.7.5' '4.7.5'))
Check 'older is not newer' (-not (Test-UpdateNewer '4.7.4' '4.7.5'))
Check '4.7.10 is newer than 4.7.9 (numeric, not text)' (Test-UpdateNewer '4.7.10' '4.7.9')
Check 'garbage version is not newer' (-not (Test-UpdateNewer 'abc' '4.7.5'))

$h = ('ab' * 32)
Check 'sha256sum line is read' ((Get-ExpectedSha256 "$h  file.cmd`n") -eq $h)
Check 'upper case checksum is lowered' ((Get-ExpectedSha256 ($h.ToUpper() + ' *file.cmd')) -eq $h)
Check 'checksum after a UTF-8 byte order mark is read' ((Get-ExpectedSha256 ([string][char]0xFEFF + "$h  file.cmd")) -eq $h)
Check 'short or missing checksum is rejected' (($null -eq (Get-ExpectedSha256 'abc123 file')) -and ($null -eq (Get-ExpectedSha256 '')))

# verified download, with Invoke-WebRequest replaced by files on disk
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('w10u_upd_' + [guid]::NewGuid().ToString('N').Substring(0, 6))
New-Item -ItemType Directory -Path (Join-Path $tmp 'tools') -Force | Out-Null
$Script:Root = $tmp
$good = "@echo off`r`n:: x`r`n#PS-BEGIN`r`n`$Script:AppVersion   = '9.1.2'`r`n"
$Script:Served = @{}
function Invoke-WebRequest { param($Uri, $OutFile, [switch]$UseBasicParsing, $TimeoutSec)
    $b = $Script:Served[$Uri]; if ($null -eq $b) { throw "404 $Uri" }
    # like GitHub: the .sha256 asset arrives as bytes (octet-stream) in Windows PowerShell 5.1
    if ($OutFile) { [IO.File]::WriteAllText($OutFile, $b) } elseif ($Uri -like '*.sha256' -and -not $Script:ShaAsText) { return [pscustomobject]@{ Content = [Text.Encoding]::UTF8.GetBytes($b) } } else { return [pscustomobject]@{ Content = $b } }
}
function Serve($content, $sha) { $Script:Served = @{ $i.Url = $content; $i.ShaUrl = "$sha  $($i.Name)" } }
function Sha($t) { $f = Join-Path $tmp 'h.bin'; [IO.File]::WriteAllText($f, $t); (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLowerInvariant() }
function Dirs { @(Get-ChildItem (Join-Path $tmp 'tools') -Directory -Filter 'update-*').Count }

Serve $good (Sha $good)
$p = Save-UpdateFile $i
Check 'good download is accepted when the checksum arrives as bytes' ((Test-Path -LiteralPath $p) -and (Dirs) -eq 1)
Remove-Item -LiteralPath (Split-Path -Parent $p) -Recurse -Force
$Script:ShaAsText = $true; $p = Save-UpdateFile $i; $Script:ShaAsText = $false
Check 'checksum served as text is accepted too' (Test-Path -LiteralPath $p)
Remove-Item -LiteralPath (Split-Path -Parent $p) -Recurse -Force
$p = Save-UpdateFile $i
Remove-OldUpdateFiles
Check 'a fresh update folder is left alone' ((Dirs) -eq 1)
Get-ChildItem (Join-Path $tmp 'tools') -Directory -Filter 'update-*' | ForEach-Object { $_.LastWriteTime = (Get-Date).AddHours(-2) }
Remove-OldUpdateFiles
Check 'old update folders are cleaned up' ((Dirs) -eq 0)

Serve $good (Sha 'something else')
$threw = $false; try { Save-UpdateFile $i | Out-Null } catch { $threw = $true }
Check 'checksum mismatch is refused and removed' ($threw -and (Dirs) -eq 0)

$wrong = $good.Replace('9.1.2', '9.0.0'); Serve $wrong (Sha $wrong)
$threw = $false; try { Save-UpdateFile $i | Out-Null } catch { $threw = $true }
Check 'file with a different version is refused' ($threw -and (Dirs) -eq 0)

$other = 'just some text'; Serve $other (Sha $other)
$threw = $false; try { Save-UpdateFile $i | Out-Null } catch { $threw = $true }
Check 'file that is not this program is refused' ($threw -and (Dirs) -eq 0)

Serve $good 'zzzz'
$threw = $false; try { Save-UpdateFile $i | Out-Null } catch { $threw = $true }
Check 'invalid checksum file is refused' ($threw -and (Dirs) -eq 0)

Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($fails) { Microsoft.PowerShell.Utility\Write-Host "$fails check(s) failed"; exit 1 }
Microsoft.PowerShell.Utility\Write-Host "ok ($((Get-Content $PSCommandPath | Select-String '^Check ').Count) checks)"
