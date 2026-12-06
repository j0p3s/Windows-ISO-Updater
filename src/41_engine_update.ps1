#region ---------------------------------------------------------------- update check and self-update
# The newest stable GitHub release is looked up over HTTPS. An update is only installed after the user agrees,
# and only when the downloaded file matches the SHA-256 published with the release (<file>.cmd.sha256) and
# looks like this program (right header, right version). The running file is replaced by a small helper
# after the program has closed, so nothing is changed while the batch file is still being read.
$Script:UpdateRepo   = 'j0p3s/Windows-ISO-Updater'
$Script:UpdateApiUrl = "https://api.github.com/repos/$($Script:UpdateRepo)/releases/latest"

# Release JSON (text) -> @{ Version; Tag; Name; Url; ShaUrl; Notes; Page }, or $null when it is not a usable stable release.
function ConvertTo-UpdateInfo([string]$Json) {
    try { $r = $Json | ConvertFrom-Json } catch { return $null }
    if (-not $r -or $r.draft -or $r.prerelease) { return $null }
    $tag = [string]$r.tag_name
    if ($tag -notmatch '^v(\d+\.\d+\.\d+)$') { return $null }
    $ver = $Matches[1]
    $name = "Windows-ISO-updater-GUI_v$ver.cmd"
    $have = @($r.assets | ForEach-Object { [string]$_.name })
    if (($have -notcontains $name) -or ($have -notcontains "$name.sha256")) { return $null }
    # the download address is built here from the tag; the address in the JSON is never used
    $base = "https://github.com/$($Script:UpdateRepo)/releases/download/$tag/"
    $notes = ([string]$r.body).Trim()
    if ($notes.Length -gt 900) { $notes = $notes.Substring(0, 900).TrimEnd() + '...' }
    return @{ Version = $ver; Tag = $tag; Name = $name; Url = $base + $name; ShaUrl = $base + $name + '.sha256'; Notes = $notes; Page = "https://github.com/$($Script:UpdateRepo)/releases/tag/$tag" }
}

# True when $Latest is newer than $Current. A pre-release suffix ("4.9.0-beta1") ranks below the same number without it.
function Test-UpdateNewer([string]$Latest, [string]$Current) {
    try {
        $l = ([string]$Latest).Trim() -replace '^v', ''; $c = ([string]$Current).Trim() -replace '^v', ''
        $lp = $l -match '-'; $cp = $c -match '-'
        $lv = [version]($l -replace '[-+].*$', ''); $cv = [version]($c -replace '[-+].*$', '')
        if ($lv -ne $cv) { return ($lv -gt $cv) }
        return ($cp -and -not $lp)   # same number: only a final release replaces a pre-release
    } catch { return $false }
}

# Only these hosts may serve an update (GitHub redirects release assets to its download servers).
function Test-UpdateUri($Uri) {
    try {
        $u = [Uri]"$Uri"
        if ($u.Scheme -ne 'https') { return $false }
        return (@('github.com', 'objects.githubusercontent.com', 'release-assets.githubusercontent.com') -contains $u.Host.ToLowerInvariant())
    } catch { return $false }
}

# Address the answer really came from after redirects (Windows PowerShell 5.1 and PowerShell 7 differ), or $null.
function Get-ResponseUri($Response) {
    try {
        $b = $Response.BaseResponse
        if ($b.ResponseUri) { return $b.ResponseUri }
        if ($b.RequestMessage) { return $b.RequestMessage.RequestUri }
    } catch { }
    return $null
}

# Reason code why the release lookup failed: limit, proxy, unexpected or offline. $Err = the exception (or $null), $Text = what came back (or $null).
function Get-UpdateFailureText($Err, [string]$Text) {
    $code = 0
    $e = $Err
    while ($e) {
        try { if ($e.Response -and $e.Response.StatusCode) { $code = [int]$e.Response.StatusCode; break } } catch { }
        $e = $e.InnerException
    }
    if ($code -eq 403 -or $code -eq 429) { return 'limit' }
    if ($code -eq 407) { return 'proxy' }
    if (-not $Err -and $Text) { return 'unexpected' }
    return 'offline'
}

# First 64-hex word of a "<hash>  <file name>" line (sha256sum format), or $null.
function Get-ExpectedSha256([string]$Text) {
    if ($null -eq $Text) { return $null }
    $Text = $Text.TrimStart([char]0xFEFF)   # a UTF-8 byte order mark in front of the hash
    if ($Text -match '(?m)^\s*([0-9a-fA-F]{64})(\s|$)') { return $Matches[1].ToLowerInvariant() }
    return $null
}

# Downloads the new file into its own folder under tools\ and verifies it. Returns the path; throws when anything is wrong.
function Save-UpdateFile($Info) {
    $dir = Join-Path (Join-Path $Script:Root 'tools') ('update-' + [IO.Path]::GetRandomFileName())
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $file = Join-Path $dir $Info.Name
    try {
        # GitHub serves the .sha256 asset as application/octet-stream: Windows PowerShell 5.1 then returns the bytes, not text
        $shaResp = Invoke-WebRequest -Uri $Info.ShaUrl -UseBasicParsing -TimeoutSec 60 -ErrorAction Stop
        $shaFinal = Get-ResponseUri $shaResp
        if ($shaFinal -and -not (Test-UpdateUri $shaFinal)) { throw 'The checksum came from an unexpected address.' }
        $raw = $shaResp.Content
        $shaText = if ($raw -is [byte[]]) { [Text.Encoding]::UTF8.GetString($raw) } else { [string]$raw }
        $expected = Get-ExpectedSha256 $shaText
        if (-not $expected) { throw 'The checksum file of the release is not valid.' }
        $dl = Invoke-WebRequest -Uri $Info.Url -OutFile $file -UseBasicParsing -TimeoutSec 300 -ErrorAction Stop -PassThru
        $final = Get-ResponseUri $dl
        if ($final -and -not (Test-UpdateUri $final)) { throw 'The download came from an unexpected address.' }
        $got = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($got -ne $expected) { throw 'The download does not match its SHA-256 checksum.' }
        $head = [IO.File]::ReadAllText($file)
        if (($head -notmatch '(?m)^@echo off') -or ($head -notmatch '#PS-BEGIN') -or ($head -notmatch "\`$Script:AppVersion\s*=\s*'$([regex]::Escape($Info.Version))'")) {
            throw 'The downloaded file is not the expected version of this program.'
        }
    } catch {
        Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
        throw
    }
    return $file
}

# Starts the helper that waits for this program to close, swaps the file and starts the new version.
function Start-UpdateHelper([string]$NewFile, [string]$OldFile) {
    $dir = Split-Path -Parent $NewFile
    $dest = Join-Path (Split-Path -Parent $OldFile) (Split-Path -Leaf $NewFile)
    $oldIsVersioned = ((Split-Path -Leaf $OldFile) -match '^Windows-ISO-updater-GUI_v\d+\.\d+\.\d+\.cmd$')
    $helper = Join-Path $dir 'apply-update.ps1'
    $script = @'
param([string]$WaitFor, [string]$New, [string]$Old, [string]$Dest, [int]$RemoveOld)
$ErrorActionPreference = 'Stop'
foreach ($p in ($WaitFor -split ',' | ForEach-Object { [int]$_ })) { if ($p -gt 0) { try { Wait-Process -Id $p -Timeout 120 -ErrorAction SilentlyContinue } catch { } } }
$ok = $false
for ($i = 0; $i -lt 25 -and -not $ok; $i++) {
    try {
        $tmp = $Dest + '.new'
        Copy-Item -LiteralPath $New -Destination $tmp -Force
        Move-Item -LiteralPath $tmp -Destination $Dest -Force
        $ok = $true
    } catch { Start-Sleep -Milliseconds 400 }
}
if ($ok -and ($RemoveOld -eq 1) -and ($Old -ne $Dest)) { try { Remove-Item -LiteralPath $Old -Force } catch { } }
$start = if ($ok) { $Dest } else { $Old }
if (-not $ok) { try { Set-Content -LiteralPath (Join-Path (Split-Path -Parent $Old) 'update-failed.txt') -Value ('The update could not be installed: ' + (Get-Date)) } catch { } }
Start-Process -FilePath $start -WorkingDirectory (Split-Path -Parent $start)
'@
    Set-Content -LiteralPath $helper -Value $script -Encoding UTF8
    $parent = 0
    try { $parent = [int](Get-CimInstance Win32_Process -Filter "ProcessId=$PID" -ErrorAction Stop).ParentProcessId } catch { }
    $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', ('"' + $helper + '"'),
        '-WaitFor', "$PID,$parent", '-New', ('"' + $NewFile + '"'), '-Old', ('"' + $OldFile + '"'), '-Dest', ('"' + $dest + '"'), '-RemoveOld', $(if ($oldIsVersioned) { '1' } else { '0' }))
    Start-Process -FilePath $ps -ArgumentList $argList -WindowStyle Hidden
}

# Leftovers of earlier updates (the helper cannot delete its own folder).
function Remove-OldUpdateFiles {
    $t = Join-Path $Script:Root 'tools'
    if (-not (Test-Path -LiteralPath $t)) { return }
    # only folders older than an hour: a second copy of the program may be in the middle of an update
    Get-ChildItem -LiteralPath $t -Directory -Filter 'update-*' -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt (Get-Date).AddHours(-1) } |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $Script:Root 'update-failed.txt') -Force -ErrorAction SilentlyContinue
}
#endregion
