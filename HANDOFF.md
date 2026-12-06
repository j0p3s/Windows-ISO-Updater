# HANDOFF — Windows ISO Updater

## 1. Goal
- Maintain and release the Windows ISO Updater: one self-elevating `.cmd` (batch + PowerShell/WPF GUI) that updates a Windows 10/11 ISO (updates, drivers, re-signing, rebuild). Latest work: 4.7.5 (download hardening), 4.8.0 (update checker + verified one-click updater), 4.8.1 (cleanup fixes), 4.8.2 (docs only), 4.8.3 (updater fix). All released stable.

## 2. Current status
- App version **4.8.4** (stable, released 2026-12-06 with `release.yml` on `main`, tag `v4.8.4`, `.cmd` + `.sha256` attached; PR #35 squash-merged as `ab09dbc`, CI green). The ISO hash list was refreshed first (`python3 src/isohashes.py`: 0 new). Hardening from a review of 4.8.3 by Claude Sonnet 4.5 and GPT-5.2 (PAL via OpenRouter; Opus failed with 402, no credits): `Test-UpdateUri` / `Get-ResponseUri` in `src/41_engine_update.ps1` refuse update downloads (and the `.sha256`) whose final address is not `github.com`, `objects.githubusercontent.com` or `release-assets.githubusercontent.com` over HTTPS; `Get-UpdateFailureText` returns a code (`limit`, `proxy`, `unexpected`, `offline`) and `Get-UpdateFailureMsg` in `src/52_gui_update.ps1` maps it to translated texts (literal `T '...'` calls, because `src/lang/keys.py` only finds literals); `Test-UpdateNewer` understands `-beta` suffixes; `Invoke-WithMountedIso` polls up to ~15 s for the drive letter and the dismount is non-throwing. `tests/update.tests.ps1` now also runs the real swap helper on dummy files in a folder with spaces (Windows only). On Windows the same 7 suites fail with or without changes (they target Linux/macOS; use CI): automatic-languages, gui-engine, signing, sign-speed, sign-engines, install-check, service. TLS 1.2 is already forced in `src/10_engine_head.ps1`. Not done, left for 4.9: detached-signature check of the update with a public key built into the program (Authenticode cannot sign a `.cmd`; do not reuse `signing/`), rollback to a `.bak` of the old file, ETag caching of the release lookup, NuGet `.sha512` check, retries on tool downloads.
- Previous: 4.8.3 (stable, 2026-12-03). **4.8.3 fixes the updater**: `Invoke-WebRequest` returns the `.sha256` asset as `byte[]` in PS 5.1 (octet-stream), which `[string]` turned into numbers -> "checksum file ... not valid". Unit tests had faked text; they now return bytes. 4.8.0-4.8.2 copies cannot self-update to 4.8.3 (manual download once). Releases 4.7.5, 4.8.0, 4.8.1 and 4.8.2 were all made on 2026-12-03 with `release.yml` on `main`; 4.8.0 and 4.8.1 went through PRs #31 and #32 (squash-merged, CI green). 4.7.4 details: coffee text button `CoffeeBtn` and the maximized start (`Set-WorkAreaMax`).
- The window starts maximized: `$W.Add_Loaded({ Set-WorkAreaMax $true })` in `src/55_gui_main.ps1` (manual work-area maximize; a real WPF Maximized would cover the taskbar).
- **4.7.5** (released): anchored the Microsoft signer regex (`O=Microsoft Corporation` exactly) in `src/30_engine_tools.ps1` and `src/29_engine_isocheck.ps1`; `adksetup.exe` now goes into its own `tools/adk-<random>` folder instead of `%TEMP%`; ADK and NuGet downloads have timeouts and clear errors.
- **4.8.0** (PR #31): update checker + self-update. Engine `src/41_engine_update.ps1` (`ConvertTo-UpdateInfo`, `Test-UpdateNewer`, `Get-ExpectedSha256`, `Save-UpdateFile` = download + SHA-256 + header/version check into `tools/update-<random>`, `Start-UpdateHelper` = hidden PowerShell helper that waits for the program and its parent `cmd`, swaps the versioned `.cmd`, relaunches; starts the old one again on failure). GUI `src/52_gui_update.ps1` (background `WebClient` Task polled from `Invoke-Tick`; `UpdateBtn` in the title bar; `UpdateNowBtn` + `cfg_CheckUpdates` on Options). Settings `CheckUpdates`/`SkippedVersion` are added by a `build.py` `edit()` on `SignCleanup`. Asks once per version; refuses while `$Script:Busy`. Tests: `tests/update.tests.ps1` (24 checks) and a manual helper swap test.
- Commits to GitHub must use the account noreply address (`<id>+j0p3s@users.noreply.github.com`), or the push is rejected with "email privacy restrictions".
- **4.8.1** (PR #32): `Add-TempTrust`/`Remove-TempTrust` in `src/31_engine_sign.ps1` roll back and always close the LocalMachine stores (removal by the store's own matching certs; failures only warn); `Invoke-Job` catch in `src/32_engine_jobs.ps1` runs `Clear-Mounts` for Service/All when `mnt` exists; `Remove-OldUpdateFiles` only removes `tools/update-*` older than 1 hour. Reviewed with PAL (`openai/gpt-5.2` through OpenRouter).
- Review results not acted on: the SHA-256 for the updater comes from the same release (needs a signed `.cmd` or an external checksum to improve); catalog pick by `LastWriteTime` in `src/31_engine_sign.ps1` (fallback path only); `build.py` fixed line ranges on `engine_v1.ps1`. A claim that the update helper's pre-quoted arguments break paths with spaces was tested and is false (works on Windows PowerShell 5.1).
- **4.8.3** (PR #34, released 2026-12-03): `Save-UpdateFile` in `src/41_engine_update.ps1` decodes the `.sha256` asset when `Invoke-WebRequest` returns `byte[]`; `Get-ExpectedSha256` ignores a UTF-8 BOM; both downloads use `-ErrorAction Stop`. Found from a user screenshot ("The update failed: The checksum file of the release is not valid") when updating from 4.8.1. PAL (`openai/gpt-5.2` via OpenRouter) reviewed it and suggested the BOM and `-ErrorAction` changes. Copies of 4.8.0-4.8.2 cannot self-update (manual download once).
- PAL notes: Gemini models are often 503/429/404; OpenRouter works with `openai/gpt-5.2`, while `anthropic/claude-opus-4.5` fails with 402 (credits). Rust port (rust-anything) was evaluated and rejected: WPF + DISM + Windows state does not fit record/replay; at most port one small pure piece as a CLI.
- **v4.7.4 published** stable + latest on 2026-11-14: PR #29 squash-merged as `1408030`, then Actions -> release on `main` (`prerelease=false`). Assets: `.cmd` + `.sha256`; `.cmd` digest `sha256:b68ea469f52d58c0545d993f0a00683d0ebe74a740db0c7843c7840a3350b591`. Only v4.7.3 and v4.7.4 exist as releases.
- Earlier: 4.7.3 added the heart icon button; on 2026-11-13 the owner deleted all older GitHub releases. README/CHANGELOG link to no deleted release.
- License: **GPL-3.0-or-later** since PR #25; versions up to 4.7.1 stay available under MIT.
- `src/isohashes.py` run for 4.7.4: no new hashes (152 in `iso-hashes.json`).
- **Commit history is kept on purpose** (owner, 2026-11-13): needed to trace bugs later. Never rewrite or squash `main`'s existing history.

## 3. Key decisions
- Replies to the owner in the language they write (English in the latest sessions; earlier sessions used Portuguese).
- `CLAUDE.md` holds the durable facts (commands, architecture, gotchas, release); this file holds session state only. Don't duplicate.
- Branch reuse after a merged PR: restart from `origin/main`, then `git merge -s ours origin/ccr-0ebf53e0-gw0121`, then normal push — because **force-push is blocked**.
- PRs: draft first, squash-merge once CI is green (squash keeps one commit per change on `main`). The owner merges or explicitly asks Claude to.
- The coffee button is a real text button (owner asked to replace the icon-only version in 4.7.4).
- New logic goes into numbered `src/NN_engine_*.ps1`, not `src/engine_v1.ps1` (editing it shifts `build.py` line ranges).

## 4. Tried and failed
- `merge_pull_request` with a short SHA → "sha must be exactly 40 characters". Use `git rev-parse HEAD`.
- Force-push to the branch → rejected by repo rules (use the `-s ours` merge above).
- `curl` to api.github.com from the container → "GitHub access to this repository is not enabled"; use the `mcp__github__*` tools (check runs, `actions_list`, `actions_run_trigger`, `get_release_by_tag`).
- The `release` workflow attaches only the `.cmd` + `.sha256`; the ZIP bundles come only from `promote-release`. Don't link a release ZIP in the README for a direct stable release.
- Local test runs: `run-tests.ps1` prints failures as indented `  FAIL ...` lines, so `grep "^FAIL "` misses them. Use `grep -E "^\s*FAIL|^FAILED"` (4.7.4's first CI run failed on `theme.tests.ps1` while a wrong local grep showed 0).
- On a Windows machine 7 suites fail even on unmodified `main` (automatic-languages, gui-engine, signing, sign-speed, sign-engines, install-check, service: they need Linux paths/tools). Compare against a clean `git worktree` of `HEAD` before blaming a change; CI on Linux is the reference.
- The update check is not tested against the real GitHub API; unit tests stub `Invoke-WebRequest`. The WPF button/dialogs were not exercised in a live window.
- New colours in XAML or `New-Brush` need an entry in `$Script:LightColors` (`src/50_gui.ps1`), or `theme.tests.ps1` fails; the coffee button maps `FFDD00`/`1A1A1A` to themselves.
- Unit-test stubs hid a real-world type: the update test faked `Invoke-WebRequest` `.Content` as text, but GitHub serves `.sha256` as octet-stream, so PS 5.1 returns `byte[]` (4.8.0-4.8.2 shipped broken). Stubs must return what the real service returns; check new network code once against the real endpoint in `powershell.exe` (5.1), not only `pwsh`.
- Older: `@()` around a `New-Object List[object]` broke startup on Windows (4.2.0/4.3.0) while tests passed — tests on PS7 don't catch PS5.1 issues.
- Older (4.7.0): forcing HTTP language-pack URLs to HTTPS → `SEC_E_WRONG_PRINCIPAL`; keep the URL from UUP metadata as-is.

## 5. Files that matter
- `CLAUDE.md` — commands, single-suite recipe, architecture, gotchas, release steps. Read first.
- `src/build.py` — assembles the `.cmd`; hard-coded `rng()` ranges + exact `edit()` patches.
- `src/10_engine_head.ps1` — `$Script:AppVersion` (only version source), `$Script:CoffeeUrl`, `$Script:GeneratorUrl`.
- `src/40_gui_xaml.ps1` — window XAML (title-bar buttons incl. `CoffeeBtn`); `src/55_gui_main.ps1` — event handlers.
- `src/32_engine_jobs.ps1` / `src/35_engine_service.ps1` — job entry/"run everything" / servicing order.
- `src/lang/*.json`, `src/lang/keys.py` — translations (pt, es, fr, de, it); `--missing` lists gaps.
- `src/iso-hashes.json`, `src/isohashes.py` — known ISO hashes; refresh before releases.
- `tests/run-tests.ps1` — runs all suites; `tests/fake/` — stand-in tools.
- `CHANGELOG.md` — release notes source; `.github/workflows/{tests,release,promote-release}.yml`.
- `Windows-ISO-updater-GUI_v4.8.0.cmd` — generated; never edit.

## 6. Next steps
1. Wait for the owner's next request. When the next release exists, confirm the in-program update works from a 4.8.4 copy (button, prompt, SHA-256 check, swap, restart) in a live Windows window, both themes, and with the `.cmd` in a protected folder.
2. If old tags still exist after the release cleanup, ask the owner before deleting them (they keep the history findable; release-note compare links use them).
3. For any change, first: `git fetch origin main && git checkout -B ccr-0ebf53e0-gw0121 origin/main`, then `git merge -s ours origin/ccr-0ebf53e0-gw0121`.
4. Before any release, run `python3 src/isohashes.py`. Stable release: bump version, CHANGELOG `## vX.Y.Z — date` starting `**Stable release.**`, README badge/start line/table, `bug_report.yml`; merge; run `release.yml` on `main` with `prerelease=false`.
5. Optional: refresh `docs/screenshots/01-source.png` (ISO check, coffee button, maximized window). `docs/HANDOFF.md` was removed in 4.7.4 (stale).

## 7. Open questions / gotchas
- The coffee text button, the maximized start and the new **Update available** button/prompt are not verified on Windows; check on the next manual run (also that the helper swap works when the `.cmd` sits in a protected folder).
- A full **Run everything** (slipstream + ISO build) on Windows hasn't been verified by logs in recent versions; only manual Windows runs cover DISM/WPF.
- Never publish private data from user logs (user/PC/account names, paths, product keys, Wi-Fi names), `signing/`, or `*.pfx` files.
- Every new GUI string needs all 5 translations or `lang.tests.ps1` fails; CI fails if the rebuilt `.cmd` isn't committed.
