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
Check 'final release replaces its own pre-release' (Test-UpdateNewer '4.9.0' '4.9.0-beta1')
Check 'pre-release of a newer number is newer than the current release' (Test-UpdateNewer '4.9.0-beta1' '4.8.3')
Check 'running a pre-release is not older than itself' (-not (Test-UpdateNewer '4.9.0-beta1' '4.9.0-beta1'))
Check 'current pre-release does not break the compare' (-not (Test-UpdateNewer '4.8.3' '4.9.0-beta1'))
Check '4.10.0 is newer than 4.9.0' (Test-UpdateNewer '4.10.0' '4.9.0')
Check 'GitHub hosts are accepted' ((Test-UpdateUri 'https://github.com/a/b') -and (Test-UpdateUri 'https://objects.githubusercontent.com/x') -and (Test-UpdateUri 'https://release-assets.githubusercontent.com/x'))
Check 'other hosts, http and look-alikes are refused' (-not ((Test-UpdateUri 'http://github.com/a') -or (Test-UpdateUri 'https://evil.example/a') -or (Test-UpdateUri 'https://github.com.evil.example/a') -or (Test-UpdateUri 'garbage')))
Check 'rate limit gets its own text' ((Get-UpdateFailureText ([pscustomobject]@{ Response = [pscustomobject]@{ StatusCode = 403 }; InnerException = $null }) $null) -eq 'limit')
Check 'proxy sign-in gets its own text' ((Get-UpdateFailureText ([pscustomobject]@{ Response = [pscustomobject]@{ StatusCode = 407 }; InnerException = $null }) $null) -eq 'proxy')
Check 'a non-release answer is reported as unexpected' ((Get-UpdateFailureText $null '<html>login</html>') -eq 'unexpected')
Check 'no answer is reported as no connection' ((Get-UpdateFailureText $null $null) -eq 'offline')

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
function Invoke-WebRequest { param($Uri, $OutFile, [switch]$UseBasicParsing, $TimeoutSec, [switch]$PassThru)
    $b = $Script:Served[$Uri]; if ($null -eq $b) { throw "404 $Uri" }
    # like GitHub: the .sha256 asset arrives as bytes (octet-stream) in Windows PowerShell 5.1
    if ($OutFile) { [IO.File]::WriteAllText($OutFile, $b); if ($PassThru) { return [pscustomobject]@{ BaseResponse = [pscustomobject]@{ ResponseUri = $(if ($Script:FinalUri) { [Uri]$Script:FinalUri } else { [Uri]$Uri }) } } } } elseif ($Uri -like '*.sha256' -and -not $Script:ShaAsText) { return [pscustomobject]@{ Content = [Text.Encoding]::UTF8.GetBytes($b) } } else { return [pscustomobject]@{ Content = $b } }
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

Serve $good (Sha $good)
$Script:FinalUri = 'https://evil.example/x.cmd'
$threw = $false; try { Save-UpdateFile $i | Out-Null } catch { $threw = $true }
Check 'download redirected to another host is refused and cleaned up' ($threw -and (Dirs) -eq 0)
$Script:FinalUri = 'https://objects.githubusercontent.com/x.cmd'
$p = Save-UpdateFile $i
Check 'redirect to the GitHub download server is accepted' (Test-Path -LiteralPath $p)
Remove-Item -LiteralPath (Split-Path -Parent $p) -Recurse -Force
$Script:FinalUri = $null

# the swap helper, run for real on dummy files in a folder with spaces (Windows only: it starts the new .cmd)
if ($env:OS -eq 'Windows_NT') {
    $srcText = [IO.File]::ReadAllText($src)
    $m = [regex]::Match($srcText, "(?s)\$script = @'?
(.*?)?
'@")
    Check 'helper script is found in the engine' $m.Success
    $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    foreach ($case in @(@{ N = 'versioned old file is replaced'; Old = 'Windows-ISO-updater-GUI_v9.1.1.cmd'; Gone = $true }, @{ N = 'renamed old file is kept'; Old = 'my copy.cmd'; Gone = $false })) {
        $d = Join-Path $tmp 'swap dir with spaces'; Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue
        $up = Join-Path $d 'update-x'; New-Item -ItemType Directory -Path $up -Force | Out-Null
        $helperPath = Join-Path $up 'apply-update.ps1'; Set-Content -LiteralPath $helperPath -Value $m.Groups[1].Value -Encoding UTF8
        $new = Join-Path $up 'Windows-ISO-updater-GUI_v9.1.2.cmd'; Set-Content -LiteralPath $new -Value '@echo off' -Encoding ASCII
        Add-Content -LiteralPath $new -Value 'echo started> "%~dp0started.flag"' -Encoding ASCII
        $old = Join-Path $d $case.Old; Set-Content -LiteralPath $old -Value 'old' -Encoding ASCII
        $dest = Join-Path $d 'Windows-ISO-updater-GUI_v9.1.2.cmd'
        $args2 = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $helperPath + '"'), '-WaitFor', '0', '-New', ('"' + $new + '"'), '-Old', ('"' + $old + '"'), '-Dest', ('"' + $dest + '"'), '-RemoveOld', $(if ($case.Gone) { '1' } else { '0' }))
        Start-Process -FilePath $ps -ArgumentList $args2 -WindowStyle Hidden -Wait
        Check ("helper: $($case.N) - new file in place") ((Test-Path -LiteralPath $dest) -and ((Get-Content -LiteralPath $dest -Raw) -match 'started'))
        Check ("helper: $($case.N) - old file " + $(if ($case.Gone) { 'removed' } else { 'kept' })) ((Test-Path -LiteralPath $old) -ne $case.Gone)
        $flag = Join-Path $d 'started.flag'; for ($k = 0; $k -lt 40 -and -not (Test-Path -LiteralPath $flag); $k++) { Start-Sleep -Milliseconds 250 }
        Check ("helper: $($case.N) - new version was started") (Test-Path -LiteralPath $flag)
    }
}

Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($fails) { Microsoft.PowerShell.Utility\Write-Host "$fails check(s) failed"; exit 1 }
Microsoft.PowerShell.Utility\Write-Host "ok ($((Get-Content $PSCommandPath | Select-String '^Check ').Count) checks)"
