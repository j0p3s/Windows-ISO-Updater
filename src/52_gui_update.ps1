# ---- update check (engine: src/41_engine_update.ps1) -------------------------------------------------------
# The release information is fetched in the background (a Task polled by the interface timer), so the window
# never waits for the network. $Script:UpdInfo holds the newest release when it is newer than this version.
function Start-UpdateCheck([bool]$Manual) {
    if ($Script:UpdTask -and -not $Script:UpdTask.IsCompleted) { return }
    $Script:UpdManual = $Manual
    $Script:UpdWhen = Get-Date
    try {
        $Script:UpdClient = New-Object System.Net.WebClient
        $Script:UpdClient.Headers.Add('User-Agent', 'Windows-ISO-Updater')
        $Script:UpdClient.Headers.Add('Accept', 'application/vnd.github+json')
        $Script:UpdTask = $Script:UpdClient.DownloadStringTaskAsync([Uri]$Script:UpdateApiUrl)
    } catch {
        $Script:UpdTask = $null
        if ($Manual) { Show-Msg (Get-UpdateFailureMsg (Get-UpdateFailureText $_.Exception $null)) 'Warning' }
    }
}
# Interface text for a failure code from Get-UpdateFailureText.
function Get-UpdateFailureMsg([string]$Code) {
    switch ($Code) {
        'limit'      { return (T 'Could not check for updates (GitHub limit reached, try again later).') }
        'proxy'      { return (T 'Could not check for updates (the proxy needs a sign-in).') }
        'unexpected' { return (T 'Could not check for updates (unexpected answer, a login page of the network?).') }
        default      { return (T 'Could not check for updates (no connection to GitHub).') }
    }
}
# Called by the interface timer.
function Step-UpdateCheck {
    $t = $Script:UpdTask
    if (-not $t) { return }
    if (-not $t.IsCompleted) {
        if (((Get-Date) - $Script:UpdWhen).TotalSeconds -gt 20) { try { $Script:UpdClient.CancelAsync() } catch { } }
        return
    }
    $Script:UpdTask = $null
    $manual = $Script:UpdManual
    $info = $null
    if (-not $t.IsFaulted -and -not $t.IsCanceled) { $info = ConvertTo-UpdateInfo $t.Result }
    try { $Script:UpdClient.Dispose() } catch { }
    if (-not $info) {
        $why = if ($t.IsFaulted) { Get-UpdateFailureText $t.Exception $null } elseif ($t.IsCanceled) { Get-UpdateFailureText $null $null } else { Get-UpdateFailureText $null ([string]$t.Result) }
        if ($manual) { Show-Msg (Get-UpdateFailureMsg $why) 'Warning' }
        return
    }
    if (-not (Test-UpdateNewer $info.Version $Script:AppVersion)) {
        if ($manual) { Show-Msg ((T 'You are up to date (v{0}).') -f $Script:AppVersion) }
        return
    }
    $Script:UpdInfo = $info
    $Script:U.UpdateBtn.Visibility = 'Visible'
    Add-Log "Update available: v$($info.Version)"
    # ask once per version on start; the title-bar button stays for later
    if ($manual -or ([string]$Script:Cfg.SkippedVersion -ne $info.Version)) {
        $Script:Cfg.SkippedVersion = $info.Version
        try { Save-Settings } catch { }
        Invoke-UpdatePrompt
    }
}
function Invoke-UpdatePrompt {
    $i = $Script:UpdInfo
    if (-not $i) { return }
    if ($Script:Busy) { Show-Msg (T 'Finish or stop the running job before updating.') 'Warning'; return }
    $q = ((T 'A new version is available: v{0} (you have v{1}).') -f $i.Version, $Script:AppVersion)
    if ($i.Notes) { $q += "`n`n" + $i.Notes }
    $q += "`n`n" + (T 'Download it, check its SHA-256 and install it now? The program restarts.')
    if (-not (Confirm-Ui $q)) { return }
    try {
        $W.Cursor = [Windows.Input.Cursors]::Wait
        $new = Save-UpdateFile $i
        Start-UpdateHelper $new $env:W10U_SELF
    } catch {
        $Script:W.Cursor = $null
        Show-Msg ((T 'The update failed: {0}') -f $_.Exception.Message) 'Error'
        return
    }
    $Script:W.Cursor = $null
    $Script:W.Close()
}
