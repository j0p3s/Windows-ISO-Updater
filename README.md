# Windows ISO Updater

![version](https://img.shields.io/badge/version-4.8.4-2F9BFF) ![platform](https://img.shields.io/badge/Windows-10%20%7C%2011-8B5CF6) ![license](https://img.shields.io/badge/license-GPL--3.0-3DDC97) [![tests](https://github.com/j0p3s/Windows-ISO-Updater/actions/workflows/tests.yml/badge.svg)](https://github.com/j0p3s/Windows-ISO-Updater/actions/workflows/tests.yml) [![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-ffdd00?logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/j0p3s)

**Latest stable release:** [v4.8.3](https://github.com/j0p3s/Windows-ISO-Updater/releases/tag/v4.8.3) fixes the in-program updater (checksum file read as bytes); copies of 4.8.0-4.8.2 must be updated by hand once; everything else works the same as 4.8.2. [Download the app](https://github.com/j0p3s/Windows-ISO-Updater/releases/download/v4.8.3/Windows-ISO-updater-GUI_v4.8.3.cmd) and its [SHA-256](https://github.com/j0p3s/Windows-ISO-Updater/releases/download/v4.8.3/Windows-ISO-updater-GUI_v4.8.3.cmd.sha256). See the [changelog](CHANGELOG.md) for changes and upgrade steps.

**One file. Double-click. Get a fully updated Windows 10 or Windows 11 ISO with your drivers, your signed NVIDIA mod, your answer file and your `$OEM$` folder baked in.**

`Windows-ISO-updater-GUI_vX.X.X.cmd` (the version is part of the file name) is a single-file tool with a dark or light graphical interface in **English, Portuguese, Spanish, French, German or Italian** that:

1. **Downloads Windows 10 or 11 through UUP dump, or unpacks your own ISO** (pick the version on page 1) and detects its build, editions, language and architecture — after checking that it is an **original ISO from Microsoft** (SHA-256)
2. **Downloads every update it needs** from the Microsoft Update Catalog (cumulative update, servicing stack, Safe OS and Setup Dynamic Updates, .NET)
3. **Slipstreams drivers** from this PC or from a `Drivers-Backup` folder (storage and network drivers also go into `boot.wim` and WinRE)
4. **Re-signs modded drivers** (NVCleanstall hardware-ID mods, edited INF files) with your own certificate and installs them during setup
5. **Adds your `autounattend.xml` and `$OEM$` folder**
6. **Checks everything** before the build: answer file, `$OEM$` scripts and drivers, with one-click fixes
7. **Builds a bootable BIOS + UEFI ISO**
8. **Converts ESD / WIM images**, including Windows Store ESD installation editions, from the Tools page
9. **Automatically downloads matching Windows language packs**, converts ESD packs to CAB and integrates them into selected editions before updates; manual CAB imports and direct links remain available

Missing tools (`oscdimg`, `makecat`, `Inf2Cat`, `signtool`) are downloaded automatically from Microsoft and verified.

**Contents:** [Screenshots](#screenshots) · [Quick start](#quick-start) · [The pages](#the-pages) · [Original ISO check](#original-iso-check) · [Speed](#speed) · [Modded drivers](#modded-drivers-nvidia--nvcleanstall) · [Install check](#install-check) · [Display, accessibility and language](#display-and-accessibility) · [Supported Windows versions](#supported-windows-versions) · [Privacy](#privacy-what-stays-on-your-pc) · [Files the tool creates](#files-the-tool-creates) · [Troubleshooting](#troubleshooting) · [Building from source](#building-from-source) · [Changelog](#changelog) · [Legal notice](#legal-notice)

---

## Screenshots

<!-- SCREENSHOTS -->
![Source ISO page: a Windows 10 22H2 ISO unpacked, with its build, architecture and 11 editions detected](docs/screenshots/01-source.png)
*Page 1: the ISO unpacked and analysed. The Activity panel at the bottom shows the live log of every job.*

| | |
|---|---|
| ![Editions page with Windows 10 Pro ticked](docs/screenshots/02-editions.png) | ![Windows updates page with the downloaded October 2025 updates](docs/screenshots/03-updates.png) |
| **2 · Editions:** tick the editions to keep. | **3 · Windows updates:** the October 2025 cumulative update, Safe OS and Setup Dynamic Updates, and .NET, found and downloaded. |
| ![Drivers page listing 116 driver packages from this PC](docs/screenshots/04-drivers.png) | ![Signed NVIDIA / modded drivers page with the signing options](docs/screenshots/05-signed.png) |
| **4 · Drivers:** 116 packages from this PC, 17 of them also go into boot.wim and WinRE. | **5 · Signed NVIDIA / modded:** a modded package with the faster signing options. |
| ![Answer file and $OEM$ page with an autounattend.xml and a $OEM$ folder set](docs/screenshots/06-answer-oem.png) | ![Slipstream + build ISO page while the slipstream runs, with the Speed options and boot.wim updating in the background](docs/screenshots/08-build.png) |
| **6 · Answer file + $OEM$:** your `autounattend.xml` and `$OEM$` folder, copied into the media when the ISO is built. | **7 · Slipstream + build ISO**, while the slipstream runs: boot and speed options, the progress bar, and boot.wim updated in the background (status line, right). |
<!-- /SCREENSHOTS -->

---

## Quick start

1. Download **`Windows-ISO-updater-GUI_vX.X.X.cmd`** from the [latest release](https://github.com/j0p3s/Windows-ISO-Updater/releases/latest) and put it in a folder of its own, for example `C:\W10U-Tool`.
2. Double-click it and accept the administrator prompt.
3. On page **1**, choose **Windows 10** or **Windows 11** and pick its ISO. Set up the other pages as you like.
4. Press **Run everything**.

That's it. The new ISO lands in `C:\W10U\output` (the work folder can be changed under *Options*).

The console line at start shows the version (`Starting Windows ISO Updater v4.8.4 ...`), then the console hides and the window opens.

**Updating:** download the new `Windows-ISO-updater-GUI_vX.X.X.cmd`, put it in the same folder and delete the old one (the file name changes with every version). Your settings, the `signing` folder and the work folder (unpacked media, updates, drivers) are kept — the tool picks up where you left off.

> Requirements: Windows 10 or 11, Windows PowerShell 5.1 (built in), administrator rights, an NTFS drive with about 30 GB free, and an internet connection. You bring your own Windows 10 or 11 ISO and need a valid Windows license for every PC you install it on — see [Legal notice](#legal-notice).

---

## The pages

| # | Page | What it does |
|---|------|--------------|
| 1 | **Source ISO** | Download Windows 10 / 11 inside the app through UUP dump (build, architecture, language, edition; automatic bootable ISO creation), or choose your own ISO. Windows 10 or Windows 11 (the choice follows the ISO you unpack), the download link for it, the [ISO check](#original-iso-check) that tells whether the ISO is an original from Microsoft (SHA-256, or the Microsoft signatures of its setup and boot files for one made with the Media Creation Tool), and unpacking the ISO into the work folder with its build, editions, language and architecture |
| 2 | **Editions** | Tick the editions to update. Unticked ones can be left out, which makes the ISO smaller and the build faster |
| 3 | **Windows updates** | Finds and downloads the newest LCU, SSU, Safe OS DU, Setup DU, .NET 4.8.1 and .NET CU (SHA-1 checked). Optional .NET 3.5 and `/ResetBase`; automatically download matching language packs (ESD converted to CAB), or import / download CABs manually |
| 4 | **Drivers** | *Add drivers from this PC* (`Export-WindowsDriver`) or *Import a drivers folder* (for example `Drivers-Backup` made by `Drivers.cmd`). All subfolders are scanned, and drivers for the wrong architecture are left out. Older versions of a driver that is there in a newer version too (Windows keeps them in its driver store) are unticked: column *Older* |
| 5 | **Signed NVIDIA / modded** | Re-signs edited driver packages so Windows accepts them, with the engine you pick: MakeCat, libwdi-style, generate-cat-file or Inf2Cat (see below) |
| 6 | **Answer file + `$OEM$`** | Your `autounattend.xml` (from [autounattended-generator](https://github.com/j0p3s/autounattended-generator)) and your `$OEM$` folder |
| ✓ | **Install check** | Finds what would break or stall a clean install, and fixes it |
| 7 | **Slipstream + build ISO** | Services WinRE, `install.wim` and `boot.wim` (several editions at the same time), then writes the ISO and logs the time of every step. Options: no "press any key", Windows UEFI CA 2023 boot manager, split `install.wim` for FAT32, [speed options](#speed), output file name |
| | **Options and clean up** | Work folder, **Clean up** (mounted images, temp files, and on request updates, media, ISOs, signed copies, copied drivers, answer file copy, logs — or **Everything**), defaults |
| | **Tools** | Shows DISM, `oscdimg`, `Inf2Cat`, `signtool`, `makecat` and `curl`, and downloads what is missing; ESD to WIM, WIM to ESD and Store ESD to WIM conversions |

The **Activity** panel at the bottom shows the live log, a progress bar and what the current job is doing. **Run everything** (left) runs unpack → updates → slipstream → ISO with what you set on each page.

While a job runs, Windows doesn't go to sleep (the screen can still turn off). The taskbar button shows the progress too. If the window is in the background when a job ends or asks a question, the button flashes. It turns red after an error and yellow while a question is waiting.

### Download Windows 10 / 11 inside the app

On **Source ISO**, choose **Windows 10** or **Windows 11**, then use **Download Windows inside the app (UUP dump)**:

1. Select **x64**, **ARM64** or **x86** (Windows 10 only where available). Optionally enter a build number, such as `19045` or `26100.1`. Press **Find Windows builds** and select a result. Preview / Insider builds are excluded unless you tick their option.
2. Press **Load languages**, select one, then **Load editions** and select an edition. Builds that have no complete installation set report that before downloading.
3. Press **Download and create ISO**. The app retrieves the official UUP dump download-and-convert ZIP and runs its Windows downloader and UUP converter locally. Windows payloads come from Microsoft; UUP / ESD / CAB downloads are converted automatically into a regular bootable Windows installation ISO.
4. The finished ISO is selected in **ISO file**. Press **Unpack and analyze** to use it with updates, language packs and drivers.

If conversion already produces an ISO, it is used directly. If it produces a complete Windows setup folder, the app uses `oscdimg` to create a BIOS + UEFI ISO (UEFI only when no BIOS boot image is present). A bare WIM / ESD or incomplete UUP download cannot be made bootable by changing its file extension: the job reports an error if complete setup media is missing.

Allow several GB of download traffic and **at least 35 GB free on a local NTFS drive**. Use a short work path without spaces or command-shell characters, such as `C:\W10U`; UUP conversion can take an hour or more. Availability depends on [UUP dump](https://uupdump.net/), its API and Microsoft's servers. An API block, expired / unavailable build or conversion failure is reported in Activity; the app does not use unofficial mirrors or bypass service blocks. Use **Open UUP dump** to check service availability.

The app checks the ISO's setup / UEFI files and Windows image build / minimum selected revision, architecture, language and edition before copying it into the output folder. It also writes `.iso.sha256` and `.iso.uup.json` files. Existing source ISOs and unpacked media are preserved. Download packages, tools and intermediate files stay under `downloads\uup` in the work folder for retry and diagnosis; **Clean up → Everything** removes them.

A locally assembled UUP ISO will have a different SHA-256 from Microsoft's published download ISOs. The existing ISO check still applies when you unpack it. This feature does not activate Windows or change licensing or Windows 11 hardware requirements. It downloads third-party UUP dump / converter tools on demand; their notices and license files remain in the package, and these tools are not bundled into this repository.

### Image conversions

On **Tools**, choose **Convert Windows ESD Image to WIM Image**, **Convert Windows WIM Image to ESD Image**, or **Convert Windows Store ESD Image to WIM Image**. Browse for the source, choose a **new** destination file, then press **Convert image**. Every installation edition is exported in source order; Store mode skips media, WinPE and Setup indexes, so installation indexes are renumbered from 1. Check any answer file that refers to image indexes before using a converted Store image.

| Output | Conversion / servicing | Windows installation |
|---|---|---|
| WIM (`max` compression) | Usually quicker to create; larger file; supports mounting and servicing | Less decompression work, more data to read |
| ESD (`recovery` compression) | Slower and CPU intensive; smaller file; export back to WIM before servicing | Fewer bytes to read, more decompression work; can be slower on weak CPUs |

Actual Setup speed depends on the CPU and source / destination storage. **The installed Windows system has the same performance after either conversion**; compression affects distribution and deployment, not the installed files. The log records the actual conversion time and output size.

The source is preserved, existing destinations are refused, and an incomplete export is removed. Allow free space for roughly the uncompressed size of the exported editions. Encrypted Store ESDs must first be decrypted with a legitimate key; this tool does not obtain keys or decrypt them. A Store conversion produces an installation WIM, not bootable setup media. Use matching Windows setup media and the new edition indexes. Conversions create standalone files and do not automatically replace the unpacked ISO's install image.

### Windows language packs

1. Unpack the original ISO on **Source ISO** and tick the target editions on **Editions**.
2. On **Windows updates → Windows language packs**, tick the extra languages you want. The app detects the servicing base and architecture from the selected Windows editions; no update ID, version choice or download URL is needed. The selection is saved between runs.
3. Use **Find and download updates**, **Slipstream** or **Run everything**. Missing language packs are downloaded automatically. **Download selected language packs** fetches just the packs immediately. Languages already present in all selected editions or in a verified queue are reused.
4. Slipstream, then build the ISO. A downloaded matching cumulative update is still required to update the language resources. The ISO build stops if a requested language has not been integrated into the selected editions.

Automatic discovery adapts the build / architecture source table and regional language selection from the supplied `win10_11lp.ps1` v2.13 reference. It queries UUP dump's `get.php` API and selects the **full Windows client display-language pack**, matching the complete culture code (`fr-FR` and `fr-CA` stay distinct). The API metadata is fetched over HTTPS. Package payloads come from allowed Microsoft download hosts using the exact URL supplied by that metadata, including HTTP-only CDN links. The app requires the expected byte count and SHA-1 and verifies both before caching or conversion; DISM checks package signatures during integration. It does not force HTTP-only endpoints to HTTPS, change their hostnames or follow redirects. Genuine HTTPS links keep normal certificate validation and the Windows downloader fallback for curl errors 60 / 77; they are never downgraded to HTTP. If curl is missing, the Windows downloader uses the same supplied URL. The source table covers Windows 10 1809, 1903/1909 and 2004–22H2, and Windows 11 21H2, 22H2/23H2, 24H2/25H2 and 26H1, for the architectures registered by that reference. It does not extend the app's existing support for Windows updates; unregistered builds need a manual matching CAB. Provider availability and package applicability are checked at runtime.

A CAB can be integrated directly. If UUP supplies an ESD, the app applies its package image with DISM, expands compressed component manifests and creates a CAB automatically. `cabarc.exe` and `SxSExpand.exe` are downloaded on demand from an immutable revision of [abbodi1406/BatUtil's ESD2CAB tools](https://github.com/abbodi1406/BatUtil/tree/4c02e02d86d2f01e4ef556bc6a080382bd21cae4/ESD2CAB-CAB2ESD), with pinned SHA-256 checks. The tools are not bundled in this repository. Their attribution is kept in `tools\language-esd2cab\UPSTREAM.txt`. The usual DISM compatibility rules apply when converting an ESD on an older Windows host.

For other sources, use **Advanced: direct CAB download or import**: import a full CAB from Microsoft Language Pack / Languages and Optional Features media, or paste a direct Microsoft HTTPS CAB URL with an optional expected SHA-256. See [Microsoft's language-pack documentation](https://learn.microsoft.com/windows-hardware/manufacture/desktop/add-language-packs-to-windows). Some media require licensed access. Automatic UUP discovery does not require licensed ISO media, and does not bypass provider blocks or Windows licensing.

CAB metadata is checked before queuing. The work folder keeps source payloads under `languages\downloads`, copied CABs and their SHA-256; missing or modified packs are repaired from verified payloads or downloaded again. A download, hash or conversion failure stops the job. DISM checks package signatures and applicability during integration. The servicing stack goes first, language packs next, then the cumulative update (reapplied even if that build is already installed). This works with both sequential and parallel edition servicing.

Add languages to fresh media before servicing. To change integrated languages, unpack the original ISO again. Unticking a language removes its automatic queue entry; it does not uninstall a language from an image already serviced. **Remove selected language pack** also clears that language's automatic selection, so it is not immediately downloaded again. Manual imports are kept when unrelated automatic selections change. **Clean up → Everything** removes cached packs, while saved language preferences remain with the other settings.

This adds Windows display languages to the ticked editions. The base/default language, Windows Setup / WinPE and WinRE keep their original settings. The reference script can also retrieve optional language features, but this integration deliberately selects full display-language packs only; speech, handwriting, OCR, LXP / Store language apps and their dependencies are outside this flow. Windows licensing restrictions such as Home Single Language still apply. Extra packs increase image size and servicing time; normal performance after installation is usually unchanged.

### Display and accessibility

Two buttons in the **top right corner**, next to minimize:

| Button | What it does |
|---|---|
| **Sun / moon** | Switches between the **dark** and the **light** theme at once |
| **Display and accessibility** (the accessibility icon) | Opens a panel with **Theme** (*Dark*, *Light*, or *Like Windows*, which follows the app mode in Windows' color settings), **Text size** (*100 %*, *115 %*, *130 %*, *150 %* — it enlarges the whole window, text and controls together), **Font** (*Segoe UI*, *Verdana*, *Tahoma*, *Arial*; Verdana and Tahoma have wider, more distinct letters) and **Language** |

- **Ctrl + plus**, **Ctrl + minus** and **Ctrl + 0**, or **Ctrl + mouse wheel**, change the text size anywhere in the window. **Esc** closes the panel.
- The choices are saved and used at the next start. The dialogs (driver picker, certificate password) follow them too.
- In the light theme, every text color has at least 4.5:1 contrast on its background (WCAG AA); the tests check it.
- The buttons in the title bar have names for screen readers.

**Language:** *Like Windows* (the default), *English*, *Português*, *Español*, *Français*, *Deutsch* or *Italiano*.
- *Like Windows* uses Windows' display language when the tool has it, English otherwise.
- The language changes at once, without a restart. It covers every page, button, option and help text, the notes under the options, the dialogs, messages and questions, and the column headers of the lists.
- The **Activity log** and the **Install check findings** stay in English. They come from the engine, and an English log is what a bug report or a search needs.
- The choice is saved (`UiLanguage` in the settings file) and kept by *Restore default options*.
- **Adding a language** takes one file, `src/lang/<code>.json`, that maps each English text to its translation (UTF-8). `python3 src/lang/keys.py --missing` lists the texts a language doesn't have yet. The build turns accented letters into `&#xE9;`-style codes, so the `.cmd` stays plain ASCII and readable. Add the code to `LANGUAGES` in `keys.py` and a button in the panel (`src/40_gui_xaml.ps1`, `Get-LanguageList`), and `tests/lang.tests.ps1` checks that every text is translated and every `{0}` placeholder is kept.

The ISO is written to a temporary `.part` file and renamed when oscdimg has finished, so a failed build never deletes an older ISO of the same name. Before oscdimg starts, the tool checks that the output drive has room for the ISO and that the file isn't mounted or open somewhere.

---

## Original ISO check

Before an ISO is unpacked — **Unpack and analyze** on page 1, or **Run everything** — its **SHA-256** is compared with the values Microsoft publishes in the *Verify your download* table of its download pages for Windows 11, Windows 11 Arm64 and Windows 10:

1. first the list built into the tool (`src/iso-hashes.json`: every value those pages have shown since October 2026 — values are added with each release and never removed, so an ISO stays verifiable after Microsoft replaces it);
2. when the value is not there, the three pages on microsoft.com themselves, read at that moment, so a brand-new ISO is found too.

When the SHA-256 is in neither, the ISO is opened (mounted read-only for a few seconds) and the **Microsoft signatures** of its setup and boot files are checked: `setup.exe`, `sources\setup.exe`, `setupprep.exe`, `setuphost.exe`, `bootmgr.efi` and the UEFI boot files (`efi\boot\boot*.efi`, `cdboot.efi`), the ones there are. Each must carry a valid signature of Microsoft Corporation; a missing setup or UEFI boot file counts as a fault too. The Windows image itself (`install.esd` / `install.wim`) isn't signed as a whole, so this part of the check doesn't cover it.

Page 1 explains this above the ISO box and shows the result under it, with the SHA-256 (select it to copy):

| Result | When | Unpack / Run everything |
|---|---|---|
| **Original Microsoft ISO: Windows 11 25H2 - English International** (green), and where the value was found | the SHA-256 is one Microsoft lists | go on |
| **Made with the Media Creation Tool - setup and boot files signed by Microsoft** (blue) | not listed, the Windows image is `install.esd` (what the Media Creation Tool makes; Microsoft's download ISOs have `install.wim`) and every signature is fine | go on — the tool builds the ISO on your PC, so its SHA-256 is never in a list, and that is normal |
| **Not verified** (yellow), with the signatures found and what to do | not listed, otherwise | ask first (once per ISO while the window is open) |
| **Modified: files in this ISO are not signed by Microsoft** (red), with the files | a setup or boot file has no valid Microsoft signature, or is missing | ask first |

For *Not verified* and *Modified*, page 1 and the question say what to do: **download an original Windows 10 or 11 ISO from Microsoft** with the *Download Windows 10 / 11 from Microsoft* button above, and use that one.

The ISO is read once (under a minute for a 6 GB ISO on an SSD, with a progress bar): the result is kept with the file's size and date, so unpacking again or Run everything later don't read it again. **Check the ISO** checks it without unpacking it.

Not every original ISO is on the public pages:

- **Visual Studio subscription / Volume Licensing** downloads (file names like `en-us_windows_10_..._x64_dvd_1a2b3c4d.iso` or `SW_DVD9_...`) are listed only on that portal: compare the SHA-256 shown on page 1 with the one there. The tool recognises those names and says so.
- An ISO made with the **Media Creation Tool** is built on your PC from Microsoft's download, so its SHA-256 is never in a list — it is recognised and its signatures are checked instead (above).
- An **older ISO** that Microsoft replaced before October 2026 may not be in the list either: the pages show only the current ISO.
- Without internet only the built-in list is used, and page 1 says so — check again when online.

No other source is trusted, and the SHA-256 is not sent anywhere: the pages are only read.

## Speed

DISM applies each update with a single process, so servicing **one** image can't use more cores. What the tool does instead is service several images side by side (page 7, *Speed*):

| Option | Default | Effect |
|---|---|---|
| **Editions at the same time** | automatic: 2 on 4+ processor cores, 3 on 8+ | With several editions ticked on page 2, each one is staged into a WIM file of its own and updated in a background job with its own mount folder, scratch folder and logs. Up to 4 run at once (*1* = one after the other, as before). Each needs about **25 GB free** on the work drive; with less space, fewer run at once and the log says why. WinRE is still updated only once, from the first edition, and goes into every edition before it is saved. The new `install.wim` keeps the original edition order and is written while the remaining editions are still being updated. Their logs follow in the Activity panel as each edition finishes. With 3 editions, 2 at once should take about the time of 2 editions instead of 3. |
| **Update boot.wim and WinRE at the same time as install.wim** | on | Neither depends on `install.wim`. `boot.wim` is serviced in a background worker from the start. WinRE is serviced in a second one as soon as the first edition is mounted, and the edition only waits for it just before it is saved. Their logs follow in the Activity panel, and the status line shows all jobs. Saves the whole `boot.wim` time (often 5–8 minutes) and most of the WinRE time. Off: both are updated one after the other, as before. |
| **Let Windows Defender skip the work folder while a job runs** | off | Real-time scanning of every file DISM, robocopy and oscdimg write is often the biggest slowdown (20–40%). The work folder is excluded only for the job and removed again at the end — and at the next start if the program was closed during a job. An exclusion you set yourself is left alone. |
| **Leave boot.wim index 1 as it is** | off | Index 1 is Windows PE for WDS servers; USB / DVD setup boots index 2. Microsoft updates both, hence off. |

Always on:
- **Updates the image already has are skipped.** Microsoft's refreshed ISOs (*"updated Oct 2025"*) already contain the cumulative update, and DISM unpacks the whole update — 3–4 minutes per image — only to report *"already in the correct state"*. The tool reads the build an update brings from the XML inside the `.msu` and the build of every image (editions, WinRE, both `boot.wim` indexes) from the WIM, and skips the update for an image that is already at that build. With such an ISO that was 6 passes and about 23 minutes of DISM work.
- `boot.wim` gets the cumulative update in **one** pass when that pass installs it. Microsoft's way for WinPE adds it twice, because the first pass can stop with `0x8007007E` after the servicing stack. The second pass now runs only then.
- Storage / network drivers go into WinRE and `boot.wim` with **one** DISM call instead of one per driver.
- Servicing uses a scratch folder inside the work folder (`temp\scratch`) instead of `%TEMP%`.
- WinRE is updated once and copied into every edition. If its update fails, it is not tried again for the next edition.
- *Find and download updates*: the lookup for a standalone servicing stack update walks back up to 36 months of the catalog, one search per month, and usually finds nothing. It runs in the background while the other updates are found and downloaded.

The biggest factor is still the number of editions: each one adds a full `install.wim` update, even when several run at once (they share the processor and the disk). Tick only the editions you need on page 2.

**Time per step:** the slipstream log ends with a table of how long each step took — staging, mount, servicing stack, cumulative update, .NET, waiting for WinRE, saving and exporting for every edition, and the WinRE, `boot.wim` and media folder steps. Use it to see where the time goes on your PC. Parts that run at the same time add up to more than the total.

Putting the work folder on an NVMe drive (*Options*) helps too.

---

## Modded drivers (NVIDIA / NVCleanstall)

Editing a driver's INF (for example, adding the hardware ID of a GPU that NVIDIA doesn't officially support) breaks its catalog signature. 64-bit Windows then refuses to install it.

On page **5**:

1. Pick the folder NVCleanstall extracted. Every subfolder is scanned.
2. Press **Sign and add to the ISO**. The tool then:
   - copies the package into the work folder (your original is not touched)
   - extracts only the tools it needs (`makecat` or `Inf2Cat`, and `signtool`) from Microsoft's NuGet packages (Windows SDK build tools / Windows Driver Kit) — nothing is installed
   - creates a **self-signed code-signing certificate** the first time (you choose the password for its backup `DriverSigning.pfx`)
   - builds a new catalog **only for the INF files that need one** with the [engine you pick](#signing-engines) (MakeCat by default), then signs it and verifies it with `signtool`. That covers an edited INF and a catalog signed with a certificate Windows doesn't trust (NVCleanstall signs its packages with its own). The other INF files keep NVIDIA's / Microsoft's catalog.
   - signs all new catalogs together
   - shows what the engine is doing, for how long and (Inf2Cat) about how long is left in the status line, and logs which engine signed each folder and how long it took
3. When the ISO is built, the package goes to `$OEM$\$1\Drivers\NVIDIA` together with the public `DriverSigning.cer`, and `SetupComplete-drivers.cmd` is generated. During Windows setup that script:
   - trusts the certificate (`Trusted Root` + `Trusted Publishers`)
   - runs `pnputil /add-driver ... /subdirs /install`
   - optionally deletes the driver copy from `C:\Drivers` (turn this off if a script of yours still needs the files, for example `C:\Drivers\NVIDIA\setup.exe`; the Install check spots that)
   - runs only once, even when it is also started from the answer file's `specialize` pass (see Install check)

If your `$OEM$` already has a `SetupComplete.cmd`, a `call "%~dp0SetupComplete-drivers.cmd"` line is added to the copy that goes into the ISO. Your own file is not changed.

### Signing engines

Page 5 has the four catalog engines of [NVIDIA Modded Drivers Signer](https://github.com/j0p3s/nvidia-modded-drivers-signer) 2.3.0. Pick one with the buttons next to **Engine**; the choice is saved (`SignEngine` in the settings file).

| Engine | How it builds the catalog | Needs |
|---|---|---|
| **MakeCat** (default) | `makecat.exe` from the Windows SDK and a generated `.cdf`. **One catalog per driver folder** (`<folder>_w10u.cat`, e.g. `display.driver_w10u.cat`) with the SHA-256 hash of the INF files that need a new signature and of **every file of the folder**, also the ones an INF copies as a whole directory (`ngx-builtins`, `NvCamera`). Each file is hashed once: about 20 s for NVIDIA's 3 GB `Display.Driver` instead of minutes. Windows accepted it in the signer's engine test (`pnputil`, read from `setupapi.dev.log`). | `makecat.exe`: an installed Windows Kit, or extracted from `Microsoft.Windows.SDK.BuildTools` / `Microsoft.Windows.WDK.x64` |
| **libwdi-style** (experimental) | The same folder catalog, built with Windows' own CryptCAT API (`wintrust.dll`) from a small C# class compiled when needed: SHA-1 member hashes, PE files with `SPC_PE_IMAGE_DATA`, the rest with `SPC_LINK`, `HWID1` and `OS` attributes. It follows the approach of the [libwdi](https://github.com/pbatard/libwdi) project (`pki.c`); no libwdi code is included. | Nothing to download |
| **generate-cat-file (WSL)** (experimental) | The same folder catalog, built by [LINBIT/generate-cat-file](https://github.com/LINBIT/generate-cat-file) inside WSL. Its source is downloaded from GitHub at a pinned commit, checked with SHA-256, and built in `~/.w10u-gencat` in your WSL distribution. | WSL with a Linux distribution that has `gcc`, `make`, `bash` and `sha1sum` (`sudo apt install build-essential`) |
| **Inf2Cat** | Microsoft's standard tool. It parses every INF and checks it against every file of the package: the proven way, but slow on big packages ([below](#why-signing-nvidia-with-inf2cat-takes-so-long-and-what-makes-it-faster)). | `Inf2Cat.exe` from `Microsoft.Windows.WDK.x64` (about 110 MB) |

What MakeCat, libwdi-style and generate-cat-file have in common:
- They don't parse the INF. Every new catalog is checked afterwards with `signtool verify /pa /c` against each INF that points at it. A failure is reported, with the hint to sign again with Inf2Cat.
- **Inf2Cat is the fallback.** A folder the engine can't do (`makecat.exe` not found or downloadable, no WSL, the catalog not built) is catalogued by Inf2Cat in the same run, and the log says so.
- A file stored compressed (`ngx-builtins\nvngx_dlssd.dl_`, while the INF names `nvngx_dlssd.dll`) is expanded with Windows' `expand.exe` into a temporary folder and hashed under the name the INF uses, because Windows checks the expanded file. The compressed file is hashed too.
- Only the INF files that need a new signature point at the folder catalog; only their `CatalogFile=` line changes in the work copy. The others keep NVIDIA's / Microsoft's catalog. With *new catalogs only for the INF files that need one* off, every INF of the folder points at it.
- The log lists what went into each catalog. It also counts the files left out: names MakeCat or generate-cat-file can't take (spaces, other special characters), and files an INF copies that are not in the folder. No catalog can hold the hash of a missing file, so Windows will refuse that driver.
- The list of packages on page 5 shows which engine signed each one.

### Why signing NVIDIA with Inf2Cat takes so long, and what makes it faster

NVIDIA's `Display.Driver` folder has one INF file per laptop and desktop maker (about 40), all pointing at the same ~1 GB of files. `Inf2Cat` checks every INF it is given against the whole package, so cataloguing a full NVIDIA folder can take **up to an hour**. The status line keeps counting while it works; `engine.log` gets a "still running" line every 5 minutes. **MakeCat** (the default engine) hashes every file once instead and takes seconds; the options below matter mostly for Inf2Cat.

The speed-ups come from [NVIDIA Modded Drivers Signer](https://github.com/j0p3s/nvidia-modded-drivers-signer) 1.1–1.5 (page 5):

| Option | Default | Effect |
|---|---|---|
| **Faster: new catalogs only for the INF files that need one** | on | Usually NVCleanstall edits one or a few INF files. `Inf2Cat` gets a copy of the folder with only those INF files, so it checks a few INF files instead of 40. The driver files in that copy are hard links (no time, no extra space; copied on drives without hard links). The other INF files keep their NVIDIA / Microsoft catalog and signature, and every INF stays in the package, so the driver still installs on any hardware. NVIDIA's INF files share one catalog (`nv_dispi.cat`): an edited INF then gets a catalog file of its own (`nv_dispi_w10u.cat`, only its `CatalogFile=` line changes in the work copy), so the shared catalog stays valid for the others. If `Inf2Cat` fails on the copy, the whole folder is catalogued as before. Off: every INF in a folder that needs signing gets a new catalog. |
| **Catalog runs at the same time** | processor cores, up to 8 | One `Inf2Cat` uses one core. Folders (and the INF files within a folder that need a new catalog) are catalogued side by side, 1–8 at a time. MakeCat does up to 4 folders at once (it is limited by the disk, not the processor). |
| **Only keep the INF files for this PC's hardware** | off | Removes the INF files for other hardware from the work copy (details below). Use it when every INF needs a new catalog and the ISO is for this PC. |

Always on: all new catalogs are signed together (up to 16 per `signtool` call), and the time estimate learns how fast `Inf2Cat` is on this PC (`tools\inf2cat-speed.json`).

**Faster: only keep the INF files for this PC's hardware** (page 5, off by default) reads the hardware IDs of this PC and, in folders with several INF files, keeps only the ones that list a device of this PC — for example the INF you added your GPU's ID to with NVCleanstall. The others are removed from the work copy (the original folder is not touched), so signing takes minutes.
- INF files without device IDs, and INF files that a kept one includes (`Include=`), stay.
- A folder where no INF matches this PC is kept whole.
- Use it only when the ISO is for **this PC**: the driver then installs only on matching hardware.
- NVIDIA's own `setup.exe` may refuse to run from a trimmed copy; `pnputil` installs the driver anyway. The Install check warns when a script of yours runs that `setup.exe`.

The kernel driver files keep NVIDIA's own signature. Only the catalog is yours, so **Secure Boot can stay on**.

> ⚠️ **Keep `signing\DriverSigning.pfx` private and backed up.** Anyone with it can sign drivers that your PCs will trust. Only the public `.cer` goes into the ISO. It is excluded by [`.gitignore`](.gitignore) — never upload it.

> ℹ️ The NVIDIA Control Panel in DCH drivers is a separate Store app and is not installed this way.

---

## Install check

The **Install check** page (it also runs automatically before every build) compares your answer file, `$OEM$` folder and drivers with the ISO that is being built.

**Answer file (`autounattend.xml`)**
- wrong `processorArchitecture` (Setup silently ignores those components) → **fix**
- edition index that changed because only some editions were kept → **fix**
- edition name or generic product key that isn't in the ISO
- setup / display language that isn't in the ISO → **fix**
- invalid computer name (more than 15 characters, `_`, only digits) → **fix** (`*`)
- time zone that doesn't exist → **fix** (this PC's)
- reserved or invalid account names, account equal to the computer name, hidden account screen with no account
- duplicate or missing `<Order>` numbers → **fix**
- `Extend` + `Size` on the same partition → **fix**, `InstallTo` + `InstallToAvailablePartition` → **fix**
- disk wipe warning, GPT/UEFI vs MBR/legacy boot hint, EFI partition size
- commands that use files missing from `$OEM$` or fixed drive letters (`D:\`)
- scripts the answer file writes itself (`<Extensions><File path="...">`, as made by the autounattend generator) count as existing, and their PowerShell is checked too

**`$OEM$` folder**
- folders that Windows Setup ignores (anything other than `$$` and `$1`)
- `autounattend.xml` inside `$1` (never read by Setup) → **fix**: use it as the answer file
- `unattend.xml` in `$$\Panther`, `SetupComplete.cmd` in the wrong place
- scripts saved as UTF-16 / with a BOM / with LF line endings
- `pause`, `set /p`, `choice` or restarts in scripts that run hidden during setup (one finding per script, with line numbers). A script called with parameters (`call "%~dp0Tool.cmd" /switch`) is treated as running unattended, so its menus are only noted
- files a script uses that won't exist — Windows' own folders (`System32`, `Sysnative`, `Panther`, `Temp`, `Program Files`, ...) and paths built from variables are not reported
- driver folders whose INF was edited, is unsigned or is signed with an untrusted certificate (Windows will refuse them)
- driver folders that nothing installs → **fix**: install them with `pnputil`

**Drivers and setup scripts**
- slipstreamed drivers that are not validly signed (for example, a modded NVIDIA driver exported from this PC) → **fix**: remove them
- signed packages made with a different certificate or missing from the work folder
- packages signed with *only the INF files for this PC* (noted), and a script that runs their `setup.exe` (warning)
- something that uses a file inside a signed package while the driver copy is deleted after installation → **fix**: keep the copy
- **SetupComplete.cmd is skipped by Windows on Home/Pro installs activated with an OEM key** (PCs sold with Windows keep the key in the firmware; the tool checks this PC too) → **fix**: the driver script also runs from the `specialize` pass of the answer file, and runs only once

Fixes only change the copies that go into the ISO. You can **save the fixed answer file** over your own, or **undo** the answer file fixes.

---

## Supported Windows versions

Pick **Windows 10** or **Windows 11** on page 1. That choice sets the download link and the hints. When you unpack an ISO, it switches to the Windows that ISO really is.

| Windows | Versions with automatic updates | Notes |
|---|---|---|
| **Windows 10** | 1607 / LTSB 2016, 1809 / LTSC 2019, 2004–22H2, LTSC 2021 (x64, x86, ARM64) | 2004–21H2 get the 22H2 enablement package. ESU limit, see below. |
| **Windows 11** | 21H2, 22H2 / 23H2, 24H2 / LTSC 2024, 25H2 (x64, ARM64) | 22H2 gets the 23H2 enablement package. 21H2 is out of servicing and gets its last updates (2024-10). |

Any other image can still get drivers, signed packages, an answer file and `$OEM$`.

**Windows 10 and ESU:** Microsoft blocks offline integration of the Windows 10 **ESU** updates (November 2025 and later). For 2004–22H2 and LTSC 2021 the default limit is **2025-10** (KB5066791, build 19045.6456). PCs enrolled in ESU get the newer updates from Windows Update after setup. The month can be changed on page 3.

**Windows 11:**
- The newest updates in the catalog are used. The cumulative update includes the servicing stack, so the standalone servicing stack lookup is skipped. .NET 4.8.1 is built in.
- From 24H2 on, a cumulative update's catalog entry also holds the *checkpoint* update it builds on. Both are downloaded, and the checkpoint goes in first.
- **On a Windows 10 PC**, the slipstream needs a newer DISM, because Windows supports servicing an image only with a DISM of the same or a newer Windows. The tool then offers to install the **Windows ADK Deployment Tools** from Microsoft, signature-checked, and uses their DISM for that image. This PC's own DISM is not changed. On a Windows 11 PC, its own DISM is used.
- The tool doesn't change Windows 11's hardware requirements (TPM 2.0, Secure Boot, supported CPU). Setup checks them as usual.

---

## Privacy: what stays on your PC

The app uses Microsoft services for updates, signing tools and the [ISO check](#original-iso-check). When you choose UUP downloads or automatic language packs, it sends the selected build / language source, architecture, language and edition to `api.uupdump.net` / `uupdump.net`; the downloaded UUP dump package retrieves Windows payloads from Microsoft and its own tools from the upstream locations it specifies. The optional generate-cat-file engine downloads source from GitHub. The app does not upload your drivers, answer files, signing keys or ISO contents and has no telemetry.

What is private — **never share or upload it:**

| What | Why |
|---|---|
| `signing\DriverSigning.pfx` | Your signing key. Anyone with it can make drivers your PCs trust. |
| The ISO / USB stick you build | It contains your `autounattend.xml` — account password and Wi‑Fi key in plain text — and your `$OEM$` folder. The Install check reminds you. |
| The work folder (`C:\W10U`) | Copies of the above, your drivers and the logs (they show your paths and user name). |

The repository's [`.gitignore`](.gitignore) excludes all of that, so a fork or pull request can't pick it up by accident. Before posting a log in an issue, look through it for names and paths you'd rather not show.

---

## Files the tool creates

| Path | Contents |
|------|----------|
| `tools\` (next to the .cmd) | On-demand language ESD conversion tools in `language-esd2cab\`, plus downloaded `oscdimg`, `makecat`, `Inf2Cat`, `signtool` (and the generate-cat-file source in `tools\gencat\src`, only with that engine) — safe to delete |
| `~/.w10u-gencat` in your WSL distribution | generate-cat-file built there, only with that engine — remove it with `rm -rf ~/.w10u-gencat` |
| `signing\` (next to the .cmd) | `DriverSigning.pfx` (**private**) + `DriverSigning.cer` |
| `Windows-ISO-Updater.settings.json` | Your options (the same file for every version; `Win10-ISO-Updater.settings.json` from 3.3 and older is read once) |
| `C:\W10U\` (work folder) | Unpacked media, updates, language packs, drivers, UUP downloads / converter tools, signed copies, logs, `state.json` (also the check of the last ISO), output ISO — all removed by *Clean up → Everything* |
| `C:\W10U\downloads\uup\` | UUP dump package, Microsoft payloads and intermediate conversion files for each build / language / edition |
| `C:\W10U\output\*.iso.uup.json` | Download provenance: UUP update ID, build, architecture, language, edition and ISO SHA-256 |

Logs: `C:\W10U\logs\engine.log` and `dism.log` (`dism-boot.log` for boot.wim when it runs in the background). During install, the driver script writes `C:\Windows\Temp\SetupComplete-drivers.log`.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Language-pack download stops with `SEC_E_WRONG_PRINCIPAL` on 4.7.0 | Update to 4.7.1: earlier versions forced Microsoft HTTP-only payload links to HTTPS. Automatic downloads now preserve the metadata URL and verify size / SHA-1. For an actual HTTPS source, certificate verification stays enabled; check the clock, trusted roots and proxy / antivirus inspection if both clients still fail. Manual CAB links remain HTTPS-only |
| UUP dump API / package download fails | Check the Activity error and service availability with **Open UUP dump**. Retry later or select another build. The app does not work around service blocks |
| UUP files download but no ISO is produced | Check the converter log, use a short work path such as `C:\W10U`, allow 35 GB free and choose a build with languages and editions available. A bare ESD / WIM needs complete setup media to become a bootable ISO |
| Page 1 says **Not verified** for an ISO from Microsoft | Without internet, press **Check the ISO** again when online (a new ISO is only on microsoft.com). A Visual Studio subscription / Volume Licensing ISO: compare the SHA-256 with the one on that portal. An older ISO Microsoft no longer offers may be missing from the list. Otherwise download the ISO again from Microsoft (button on page 1) |
| Page 1 says **Modified** | A setup or boot file in the ISO has no valid Microsoft signature: the ISO was changed after Microsoft made it. Download an original ISO from Microsoft (button on page 1) |
| "Mount folder is not empty" | *Options and clean up* → **Clean up now** |
| Start completely fresh | *Options and clean up* → tick **Everything** → **Clean up now** (settings and the signing certificate are kept) |
| Cumulative update fails with an ESU-related error | Set the month on page 3 back to `2025-10` |
| Drivers didn't install after setup | Read `C:\Windows\Temp\SetupComplete-drivers.log`, and run the **Install check** (OEM-key fallback) |
| `Inf2Cat` "Signability test failed" | Delete `inf2cat.exe.manifest` next to `Inf2Cat.exe` and sign again |
| Windows 11 slipstream fails on a Windows 10 PC | Answer **Yes** when the tool offers the Windows ADK Deployment Tools (this PC's DISM is too old for Windows 11), or install them yourself and run the slipstream again |
| Slipstream: "The editions are updated one after the other: ... GB free" | Each edition updated at the same time needs about 25 GB free on the work drive. Free some space or move the work folder (*Options*) — or keep it one after the other |
| *Re-sign drivers* runs for a very long time on `Display.Driver` | With Inf2Cat that is normal when every INF of a full NVIDIA package needs a new catalog (up to an hour) — the log says how many INF files get one and how long it should take. Check that `Inf2Cat.exe` uses CPU in Task Manager → Details. Faster: choose the **MakeCat** engine (seconds), or keep *New catalogs only for the INF files that need one* on, raise *Catalog runs at the same time*, or turn on *Only keep the INF files for this PC's hardware* |
| Signing: "MakeCat could not build the catalog - Inf2Cat builds it instead" (or libwdi-style / generate-cat-file) | Inf2Cat signed that folder in the same run, nothing to do. The engine's last lines are in the log above; please open an issue with `logs\engine.log` |
| Signing: "Verification failed" with MakeCat, libwdi-style or generate-cat-file | `signtool` found an INF that doesn't match the new catalog. Choose **Inf2Cat** on page 5 and sign again — the other engines don't parse the INF |
| Signing: "generate-cat-file is not available: WSL is not available ..." | Inf2Cat signed instead. For that engine, run `wsl --install` as administrator, then `sudo apt install build-essential` in the Linux distribution — or pick another engine |
| Signing: "Inf2Cat failed on the isolated INF file(s) - the whole folder is catalogued instead" | Inf2Cat rejected the copy with only the edited INF files; the tool then signs the whole folder, as before. Nothing to do, but please open an issue with `logs\engine.log` |
| "Could not start: The property 'ItemsSource' cannot be found" / "SignTool Error: ... terminated in a root" / check list shows `System.Object[]` | Bugs of v2.0.0 – v2.0.3. Make sure the copy you start is the newest: the first console line shows the version |
| A line starting with `Interface error:` in the Activity log | Something in the window failed but the program kept running — please open an issue with that line and `C:\W10U\logs\engine.log` |
| The full Windows SDK / WDK got installed (v2.0.0) | Not needed any more — uninstall *Windows Software Development Kit* and *Windows Driver Kit* under Settings → Apps if you like |
| Build ISO: "The path is not of a legal form" (v2.0.6 and older) | The *Output ISO* box had a name without a folder — update, or clear the box |
| ISO won't boot with Secure Boot on (Boot2023 option) | The firmware doesn't trust *Windows UEFI CA 2023* yet — turn the option off or update the firmware's Secure Boot DB |
| install.wim larger than 4 GB for a FAT32 USB | Use Rufus, or turn on *Split install.wim* on page 7 |
| Build ISO: "Not enough free space for the ISO" | Free space on that drive, or put a folder on another drive in *Output ISO* (page 7) |
| Build ISO: "... is in use - it is probably mounted in Explorer" | Eject the ISO's drive in Explorer (or close the virtual machine using it), or choose another name |

---

## Building from source

The `.cmd` is assembled from the files in [`src/`](src):

```
python src/build.py
```

`src/engine_v1.ps1` is the original engine (catalog, DISM servicing, ISO build). `build.py` takes the parts it needs from it and adds the GUI, signing and install check parts. The output is ASCII with CRLF line endings, which `cmd.exe` requires.

| File | Part |
|------|------|
| `00_header.cmd` | batch launcher: elevation, starts the PowerShell part of the same file |
| `10_engine_head.ps1` | constants, log sink (every `Write-Host` goes to the Activity panel), Yes/No questions from the worker |
| `30_engine_tools.ps1` | console tools with live output and progress, several Inf2Cat / MakeCat runs at the same time, oscdimg / Inf2Cat / signtool download |
| `35_engine_service.ps1` | slipstream: WinRE, install.wim (several editions at the same time, each in a background runspace), boot.wim (optionally in a background runspace), media update, time per step |
| `36_engine_build.ps1` | ISO build: free space and "in use" checks, oscdimg into a `.part` file, SHA-256 |
| `37_engine_download.ps1` | finds and downloads the updates (servicing stack lookup in a background job) |
| `29_engine_isocheck.ps1`, `iso-hashes.json`, `isohashes.py` | the original ISO check: SHA-256 of the ISO, Microsoft's tables (the built-in list, built into `Get-KnownIsoHashes`, and the pages on microsoft.com); `python3 src/isohashes.py` adds what the pages list now (run it before a release), `--archive` also reads the Internet Archive's copies of those pages |
| `38_engine_windows.ps1` | Windows 10 / 11 detection, catalog title patterns, update order (24H2 checkpoints), the DISM for the image (ADK on a Windows 10 PC), Analyze |
| `31_engine_sign.ps1` | certificate, catalogs, re-signing (isolated copies with only the INF files that need a new catalog), `$OEM$` assembly, `SetupComplete-drivers.cmd` |
| `39_engine_catalogs.ps1` | the signing engines: MakeCat (`.cdf`), libwdi-style (CryptCAT from C#), generate-cat-file (WSL); one catalog per folder with every file of it, compressed files expanded, Inf2Cat as fallback |
| `33_engine_check.ps1`, `34_engine_check2.ps1` | install check and its fixes |
| `32_engine_jobs.ps1` | driver scan / import, answer file, run everything, job entry point for the background worker |
| `40_gui_xaml.ps1`, `45_gui_dialogs.ps1` | window, pages and dialogs (WPF XAML) |
| `27_engine_uup.ps1` | UUP dump metadata, download-and-convert packages, bootable ISO creation, validation and provenance |
| `26_engine_language_download.ps1` | ISO-matched automatic language-pack sources, payload verification / caching, ESD-to-CAB conversion and ISO build requirements |
| `28_engine_images.ps1` | standalone WIM / ESD conversion, full language-pack CAB metadata, direct Microsoft downloads and the integration queue |
| `48_gui_lang.ps1`, `lang/*.json`, `lang/keys.py` | interface languages: `T 'English text'` returns the text in the language in use; the tables come from `lang/<code>.json` (built into `Get-LangData`); `keys.py` lists every text and what a language still misses |
| `50_gui.ps1`, `55_gui_main.ps1` | window logic, background worker, events |

### Tests

```
pwsh tests/run-tests.ps1
```

Eighteen suites run the PowerShell part on Linux / macOS with PowerShell 7: catalog parsing (Windows 10 and Windows 11 titles, the 24H2 checkpoint order, the DISM choice), signing with stand-ins for `signtool` / `Inf2Cat` (an NVCleanstall-style untrusted catalog, live Inf2Cat status from a worker runspace, keeping only this PC's INF files, isolated copies with only the edited INF files, an own catalog for an INF whose catalog is shared (NVIDIA's `nv_dispi.cat`) with its encoding kept, several Inf2Cat runs at the same time, the fallback to the whole folder, batched signing, the time estimate), the signing engines with stand-ins for `makecat`, `expand` and WSL (one catalog per folder with every file in it, compressed files expanded, the `.cdf`, the CryptCAT source compiled, the fallback to Inf2Cat, the engine buttons), `$OEM$` assembly, every install check finding and fix, an answer file made by the autounattend generator (`tests/fixtures`, personal data removed), the page refresh with Windows PowerShell 5.1's JSON behaviour simulated (and the taskbar progress), the dark / light theme (XAML conversion, a light color for every color, text contrast) with the text size and font settings, the interface languages (every text translated in every language, placeholders and formats kept, the language in use, switching), a whole slipstream against a stand-in `dism` (boot.wim and WinRE in the background vs. sequential, several editions at the same time — how many at once, the edition order of the new `install.wim`, WinRE in every edition, a failing edition, no background worker — updates the image already has, `boot.wim` in one pass, older driver versions, a failed WinRE update, the driver set, the Defender option, the time per step), the ISO build against a stand-in `oscdimg` (failed build, ISO in use, free space), the download step with a stand-in catalog (the servicing stack lookup running while the other updates download), and the original ISO check (Microsoft's table markup, the built-in list, the SHA-256 against `Get-FileHash`, microsoft.com online and offline, the result kept and not read again, subscription file names, the signatures of the setup and boot files with a stand-in for `Get-AuthenticodeSignature`, mounting the ISO, Media Creation Tool and modified ISOs, page 1 and the question before unpacking). The image suite also covers conversion compression, source preservation, Store index filtering, failed export cleanup, language CAB metadata and hashes, download failures and SSU → language → LCU ordering. The UUP suite covers API data shapes, selection validation, ZIP paths, converter settings, download failures, ISO validation, complete setup-folder conversion and preservation of existing media. The automatic-language suite checks source / region matching, expected hashes, caching, pinned tools, ESD-to-CAB failures, settings and build requirements. Live UUP downloads, native conversion, DISM, WPF and real driver installs still need a Windows test run.

---

## Changelog

The full list of changes is in **[CHANGELOG.md](CHANGELOG.md)**; every release on the [Releases](https://github.com/j0p3s/Windows-ISO-Updater/releases) page carries its own part of it.

| Version | Date | Highlights |
|---|---|---|
| **4.8.4** | 2026-12-06 | Updater only downloads from GitHub servers; clearer update errors; pre-release safe version compare; steadier ISO check |
| **4.8.3** | 2026-12-03 | Fixes the in-program updater ("checksum file is not valid") |
| **4.8.2** | 2026-12-03 | Documentation only (handoff notes) |
| **4.8.1** | 2026-12-03 | Cleanup fixes: temporary signing certificate trust, failed-job mounts, update folders |
| **4.8.0** | 2026-12-03 | Update checker and one-click verified updater (can be turned off in Options) |
| **4.7.5** | 2026-12-03 | Security hardening of the tool downloads (stricter Microsoft signer check, safer ADK installer location, download timeouts) |
| **4.7.4** | 2026-11-14 | "Buy me a coffee" is now a text button; the window starts maximized |
| 4.7.3 | 2026-11-13 | Buy Me a Coffee button in the title bar |
| 4.7.2 | 2026-11-10 | License changed from MIT to GPL-3.0-or-later; no changes to how the app works |
| 4.7.1 | 2026-11-02 | Fix automatic language downloads from Microsoft HTTP-only CDN links; preserve signed URLs and enforce size / SHA-1 before use |
| 4.7.0 (pre-release) | 2026-11-02 | Testing build: verified Windows HTTPS fallback for language-pack certificate errors, full native error logs and clearer download failure guidance |
| 4.6.0 | 2026-11-02 | Automatic ISO-matched language-pack downloads, regional language selection, ESD-to-CAB conversion, verified caching and integration before updates |
| 4.5.0 | 2026-11-01 | In-app Windows 10 / 11 downloads through UUP dump with automatic ISO creation; ESD / WIM conversions; Windows language packs |
| 4.4.0 | 2026-10-31 | ISO check: an ISO made with the Media Creation Tool is recognised, and the Microsoft signatures of an ISO's setup and boot files are checked when its SHA-256 isn't listed |
| 4.3.1 | 2026-10-31 | Fix: 4.2.0 and 4.3.0 didn't open on Windows (*"Argument types do not match"*) |
| 4.3.0 | 2026-10-31 | Page 1 checks that the ISO is an original from Microsoft (SHA-256 against Microsoft's published values) and says what to do when it isn't |
| 4.2.0 | 2026-10-30 | The interface in Portuguese, Spanish, French, German and Italian (top right, *Language*), switched at once |
| 4.1.0 | 2026-10-30 | Faster slipstream: updates an image already has are skipped (refreshed ISOs), `boot.wim` gets the update in one pass, several editions at the same time; older driver versions unticked; time of every step at the end of the log |
| 4.0.0 | 2026-10-30 | Choice of signing engine on page 5: **MakeCat** (default, seconds instead of minutes for NVIDIA), libwdi-style, generate-cat-file (WSL), Inf2Cat — from NVIDIA Modded Drivers Signer 2.3.0 |
| 3.6.0 | 2026-10-30 | The same changes, published for a few minutes before they were numbered 4.0.0 |
| 3.5.1 | 2026-10-30 | Fix: 3.5.0 didn't open on Windows (*"'#FF0B0E14' is not a valid value for property 'Background'"*) |
| 3.5.0 | 2026-10-29 | Dark / light theme, text size and font (top right corner), keyboard zoom, screen-reader names |
| 3.4.0 | 2026-10-28 | Renamed to **Windows ISO Updater**; the file carries its version: `Windows-ISO-updater-GUI_vX.X.X.cmd`; code-review fixes |
| 3.3.0 | 2026-10-28 | Windows 11 support and a Windows 10 / 11 switch on page 1 |
| 3.2.0 | 2026-10-28 | Faster NVIDIA signing: new catalogs only for the INF files that need one |
| 3.1.0 | 2026-10-28 | Faster driver signing (speed-ups from NVIDIA Modded Drivers Signer 1.1–1.4) |
| 3.0.0 | 2026-10-27 | Faster slipstream and downloads, PC kept awake, taskbar progress, safer ISO build |
| 2.1.x | 2026-10-25 | boot.wim updated in parallel, Defender option, *Clean up → Everything*, readable text |
| 2.0.x | 2026-10-24 | Single file with a graphical interface, signed NVIDIA mods, `$OEM$`, Install check with fixes, live Inf2Cat status |
| 1.x | — | Console menu: unpack, updates, drivers, answer file, ISO build |

---

## Contributing

Bug reports and ideas are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md). Security problems: [SECURITY.md](SECURITY.md). By sending a pull request you agree that your contribution is published under this project's license, the [GNU GPL v3 or later](LICENSE).

---

## Related

- [autounattended-generator](https://github.com/j0p3s/autounattended-generator) — make the `autounattend.xml`
- [Update-SecureBootCert](https://github.com/j0p3s/Update-SecureBootCert) — Secure Boot certificate updater
- [Build-exe_from_bat_cmd_or_ps1](https://github.com/j0p3s/Build-exe_from_bat_cmd_or_ps1) — turn this .cmd into an .exe

---

## Legal notice

This notice is not legal advice. If you plan to use the tool in a business, or to hand ISOs or drivers made with it to anyone else, check the license terms below (or ask a lawyer) first.

### Independent project, trademarks

Windows ISO Updater is an independent, unofficial project. It is **not made, endorsed, sponsored or supported by Microsoft, NVIDIA or TechPowerUp** (the maker of NVCleanstall), and none of them is responsible for it.

Microsoft, Windows, Windows PE, DISM, Microsoft Defender (Windows Defender) and Windows Update are trademarks of the Microsoft group of companies. NVIDIA is a trademark or registered trademark of NVIDIA Corporation in the U.S. and other countries. NVCleanstall is a product of TechPowerUp. Other product and company names are trademarks of their respective owners. They are used here only to say which products the tool works with.

### Windows is not included — you need your own license

- The tool contains **no Windows files, no product keys and no activation workaround**, and it doesn't change licensing or activation. Use your own Windows 10 / 11 ISO (for example from Microsoft's download pages for [Windows 10](https://www.microsoft.com/software-download/windows10ISO) and [Windows 11](https://www.microsoft.com/software-download/windows11)), or let the app download Microsoft UUP files through UUP dump and create an ISO locally.
- Every PC you install Windows on with the ISO needs a **valid Windows license**. Installing from an updated ISO doesn't change that.
- **ESU:** the tool doesn't integrate Windows 10 Extended Security Updates (November 2025 and later) and doesn't get around ESU enrolment. Enrolled PCs get those updates from Windows Update.

### Microsoft updates and tools

- Updates come from the Microsoft Update Catalog. `oscdimg.exe` comes from the Microsoft symbol server. If that fails, the tool installs the Windows ADK *Deployment Tools* from Microsoft. It also offers those tools when a Windows 11 image is serviced on a Windows 10 PC, to use their DISM. `signtool`, `makecat` and `Inf2Cat` come from Microsoft's NuGet packages (`Microsoft.Windows.SDK.BuildTools`, `Microsoft.Windows.WDK.x64`).
- The tool downloads them **straight from Microsoft to your PC** when a step needs them (or uses copies already on the PC). **This repository does not contain or redistribute any of them.**
- They stay Microsoft's software under Microsoft's license terms: the Windows license terms for updates, the Windows ADK terms for `oscdimg` and the ADK's DISM, and the Windows SDK / Windows Driver Kit terms for `signtool`, `makecat` and `Inf2Cat`. You are responsible for following them.
- The SDK and WDK packages are meant for developing and testing software. Check that your use is allowed under their terms.

### Other tools

- **Language ESD2CAB support tools** (only when a selected language pack arrives as ESD): `cabarc.exe` and `SxSExpand.exe` from the pinned upstream ESD2CAB revision are downloaded on demand and SHA-256 checked; they retain their own terms and attribution, and are not bundled. The app uses DISM to apply the ESD and its own conversion workflow based on the supplied reference.
- **UUP dump / UUP converter** (when you choose in-app Windows downloads or automatic language packs): the app obtains the download-and-convert package from [UUP dump](https://uupdump.net/) and runs it locally. Its upstream downloader, aria2, extraction / image tools and UUP converter retain their own licenses and notices; they are downloaded on demand and are not included in this repository. UUP dump is an independent community project, not a Microsoft service.
- **generate-cat-file** (signing engine, only if you choose it): the source code of [LINBIT/generate-cat-file](https://github.com/LINBIT/generate-cat-file) (GPL-2.0) is downloaded from GitHub at a pinned commit and compiled on your own PC inside WSL. It is not included in or redistributed by this repository and keeps its own license.
- **libwdi-style** (signing engine): this project's own implementation of the catalog-building approach of the LGPL-licensed [libwdi](https://github.com/pbatard/libwdi) project. It contains no libwdi code.
- The signing engines come from [NVIDIA Modded Drivers Signer](https://github.com/j0p3s/nvidia-modded-drivers-signer), a project by the same author.

### The ISO you build: for your own use

- The ISO contains Microsoft's software and any drivers you added. **Uploading, selling or otherwise passing it on** can break Microsoft's license terms, the drivers' licenses and copyright law. Build it for PCs you are licensed to install it on.
- It also contains your answer file, which usually holds a password and a Wi‑Fi key (see [Privacy](#privacy-what-stays-on-your-pc)). That is one more reason not to share it.

### Drivers and NVIDIA / NVCleanstall packages

- Drivers you slipstream or re-sign belong to their vendors and are covered by their licenses, for example the NVIDIA software license agreement. Editing a driver's INF file, re-signing it, or giving a modified package to someone else may not be allowed under that license. **Check before you do it**, above all before sharing a modified package.
- The tool doesn't change any driver binary (`.sys`, `.dll`). In its own work copy of the package, it does three things:
  - writes new catalog files;
  - signs them with your certificate;
  - changes the `CatalogFile=` line of an INF that gets a new catalog of its own, or the folder's new catalog (MakeCat and the other folder engines).

  Your original folder is not touched.
- Re-signed packages carry **your self-signed certificate, not a signature from Microsoft (WHQL) or the vendor**.
  - The vendor is not responsible for a modified driver and may not support it.
  - Every PC set up from the ISO trusts your certificate (Trusted Root and Trusted Publishers). Keep `DriverSigning.pfx` private ([SECURITY.md](SECURITY.md)).
- The tool doesn't turn off driver signature enforcement or Secure Boot.

### No warranty

The software is provided **"as is", without warranty of any kind**, under the [GNU General Public License v3](LICENSE). The authors are not liable for any damage or loss from using it, including:

- lost data (an answer file can wipe disks);
- PCs that don't boot or install;
- driver problems;
- use that breaks a license.

Read the Install check findings before booting an ISO on a PC with data you care about. Back up first, and try a new ISO in a virtual machine or on a spare PC.

### Privacy

The app has no telemetry and does not upload your drivers, answer files, signing keys or ISO contents. Network requests include Microsoft download / update services, optional UUP dump metadata and download packages, and GitHub source downloads for generate-cat-file. UUP requests include the build, architecture, language and edition you select; upstream tools use their own download services and privacy policies. The app also provides links that open Microsoft, UUP dump and the answer-file generator in your browser. Details: [Privacy](#privacy-what-stays-on-your-pc).

## License

This project's own code and documentation are under the [GNU General Public License, version 3 or later](LICENSE) (GPL-3.0-or-later). You may use, copy, modify and share it; if you distribute a modified version, you must make its source available under the same license. Versions up to and including 4.7.1 were released under the MIT license and stay available under it. The license doesn't cover Windows, Microsoft's updates and tools, or the drivers the tool works with. Those keep their own license terms (see above).

The signing speed-ups come from [NVIDIA Modded Drivers Signer](https://github.com/j0p3s/nvidia-modded-drivers-signer), by the same author (MIT license, which is compatible with the GPL).


[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-ffdd00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/j0p3s)
