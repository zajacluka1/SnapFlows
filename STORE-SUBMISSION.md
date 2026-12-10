# SnapFlows — Microsoft Store submission pack

**Listing locale:** English (United States), en-US  
**Release stage:** First public release  
**Current package version:** 1.0.0.0  
**Target architecture:** Windows Desktop, x64

This is the copy-ready guide for Partner Center. Copy individual field values, not the Markdown headings.

## 1. Package identity card

| Partner Center field | Verified value |
|---|---|
| Product name | SnapFlows |
| Store product ID | 9PC9BBB2R0JB |
| Package identity name | PPVL.SnapFlows |
| Publisher subject | CN=EBB6EC99-7BEB-45B7-BC71-9C6EB8521731 |
| Publisher display name | PPV_L |
| Package version | 1.0.0.0 |
| Default language | en-US |
| Device family | Windows.Desktop |
| Architecture | x64 |
| Minimum OS version | 10.0.19041.0 (Windows 10 version 2004) |
| Manifest maximum tested OS | 10.0.26100.0 |

The identity is taken from the repository's Store identity script and package manifest. Cross-check it with the reserved name on Partner Center's Product identity page before you create the submission.

## 2. Properties

### Categories

- Primary category: Photo + video
- Subcategory: None
- Optional secondary category: Productivity
- Product type: App, not game

### Privacy and support

The MSIX Desktop Bridge model requires a privacy policy. Use PRIVACY-POLICY.md and paste the policy text into Partner Center, or host it on a public page and provide that public URL. The GitHub repository is private; its file URL cannot be used as a customer-facing policy link.

A screenshot chosen by the user may show personal or business information. SnapFlows processes that content locally. If Partner Center asks whether the app accesses or processes data that may be personal, answer Yes and explain the local handling. If it asks whether the developer collects or receives screenshots, answer No: the app has no developer-operated upload or storage service.

**Website:** Leave blank unless a public SnapFlows website is available.

**Support contact:** This field is optional for a non-Xbox Windows app but recommended. If available, enter a monitored support email address or public support URL. Do not submit a placeholder. Microsoft does not provide app-specific support to customers.

### Product declarations

| Declaration | Recommended setting | Why |
|---|---|---|
| Purchases outside Microsoft Store commerce | Yes / checked | SnapFlows has no purchases and does not use Microsoft Store commerce; Microsoft instructs apps that do not use Microsoft Commerce to check this declaration. |
| Tested to meet accessibility guidelines | No / unchecked for this release | Automated UI checks are available, but full assistive-technology validation has not been completed. |
| Pen and ink input | No / unchecked | No dedicated Windows Ink interaction is advertised. |
| Generative AI features | No / unchecked | No AI generation feature is present. |
| Game-only declarations | Not applicable | SnapFlows is a productivity-oriented screenshot utility. |

Keep both default-on declarations checked: customers can install to alternate or removable drives, and Windows can include app data in automatic OneDrive backups. These are Partner Center defaults; uncheck them only if you deliberately want to restrict those behaviors.

### System requirements

- Minimum OS: Windows 10 version 2004, build 19041.
- Architecture: x64.
- Additional hardware requirements: none declared; leave blank.
- No special camera, microphone, GPU, DirectX level or external peripheral is required.

The project targets Windows 10 build 19041. The README reports manual testing on Windows 11; all Windows 10 and mixed-DPI configurations have not been comprehensively manually verified.

## 3. Store listing — English (United States)

### Product name

> SnapFlows

### Short description

> Keep screenshots organised in local year/month/day folders, with quick access to recent captures and a built-in editor.

### Description

Required plain-text field. Do not include HTML, Markdown or URLs.

SnapFlows gives screenshots a predictable place to live. Instead of collecting every capture in one long folder, it automatically organises new PNG files into a local year, month and day structure beneath the screenshot folder you choose.

Capture an area, a window or the full main screen. Each successful capture is saved in the appropriate date folder, while Recent screenshots keeps the latest work accessible from the home screen. You can change the root folder in Settings without moving files that have already been saved.

When a screenshot needs explanation, open it in the editor. Add text, arrows and boxes, blur a detail, or crop the frame to its useful content. Copy the finished image, save an edited version, or choose a sharing destination. The system-tray workflow and configurable Print Screen shortcut help you capture again without reopening the main window each time.

SnapFlows works with local files on your Windows PC. It does not require an online account, cloud archive or developer-operated storage service. Your screenshots and preferences remain under your control, and you decide whether to share an image with another application.

Use SnapFlows when you want a durable screenshot archive that stays organised by capture date while remaining quick to browse and annotate.

### Product features

Add each as a separate feature. Keep each below 200 characters.

1. Automatically sort captures into local YYYY/MM/DD folders.
2. Choose the root folder used for your screenshot archive.
3. Browse recent captures without opening folders by hand.
4. Capture an area, a window, or the full main display.
5. Annotate screenshots with text, arrows, boxes, blur and crop.
6. Copy or save edited PNG files and share only when you choose.

### What's new in this version

For the initial submission, leave this field blank. On later updates, use it for the user-visible changes in that release.

### Keywords

Use up to seven unique search phrases that describe the actual product:

> screenshot archive, date folders, screenshot organiser, recent captures, PNG screenshot, local image library, screenshot annotations

Do not add pricing, promotional claims or unrelated app names.

### Supplemental fields

| Field | Value |
|---|---|
| Short title | Leave blank; this is not an Xbox listing. |
| Sort title | Leave blank unless you need an alternate spelling for search. |
| Voice title | Leave blank; this is not an Xbox listing. |
| Additional system requirements | Leave blank. |
| Additional license terms | Leave blank; the MIT license and third-party notices are included in the package. |

**Copyright and trademark text:**

> Copyright © 2026 SnipCanvas contributors. SnapFlows source code and original artwork are licensed under the MIT License.

The publisher display name shown in the package identity is PPV_L.

### Desktop screenshots

Upload four genuine PNG screenshots captured from the release build. One desktop screenshot is required and four are recommended. Each must be at least 1366 × 768 pixels and below 50 MB. Up to 10 desktop screenshots are supported.

Suggested order and captions:

1. **SnapFlows recent-capture home screen** — Show recent screenshots and the shortcut into the local archive.
2. **Date-based screenshot folders** — Show the year, month and day structure created below the chosen local folder.
3. **Annotating an archived capture** — Show a recent screenshot opened in the editor with explanatory marks.
4. **Screenshot folder settings** — Show where the archive root is selected and how recent captures are reopened.

Use synthetic sample images and non-personal filenames. Make the date hierarchy readable. Do not imply that screenshots are uploaded or synchronised to a cloud archive. Keep the important interface in the upper two-thirds and avoid promotional overlays.

### Store logo images

Run assets/build-icons.ps1 on Windows before creating the MSIX package. The script generates these package images under Packaging/Images:

- StoreLogo.png
- Square150x150Logo.png
- Square44x44Logo.png

If Partner Center requests optional listing logos, use SnapFlows artwork in the exact dimensions shown in the portal. Do not rename a differently-sized asset.

Trailers and optional promotional artwork can be omitted from the first listing if genuine product footage is not available.

## 4. Submission options

### Publishing behavior

For the first release, recommended: **Don't publish this submission until I select Publish now**. This gives you a manual release gate after certification. Review the certification report and public listing preview, then select Publish now when prepared.

If SnapFlows should become available automatically as soon as certification passes, choose the automatic publishing option instead and verify the Pricing and availability schedule. To set a planned release date, choose Start publishing this submission on and specify a date and time at least 24 hours in the future; certification or publishing delays may make actual availability later.

### Notes for certification

Paste into the Notes for certification field:

Hello certification team,

Thank you for reviewing SnapFlows. Its main purpose is to keep local screenshots organised by capture date while retaining quick access to recent images. It does not use a cloud archive or require an account.

Suggested test path:

1. Launch SnapFlows and open Settings. Note the Screenshot folder setting and, if desired, choose a temporary local test folder.
2. Return to Home and capture a safe area or the full screen.
3. Open the configured folder in File Explorer. SnapFlows creates a local year/month/day directory below the selected root and writes the PNG into that date folder.
4. Return to the app. The Recent screenshots area should show the new file even though it is in a dated subfolder.
5. Open that recent capture in the editor. Add a text label, Arrow or Box; optionally Crop or Blur; then Save or Copy the result.
6. Use the tray icon or Print Screen shortcut to verify that capture access remains available while the main window is hidden.

The date structure is local file organisation, not a cloud-sync feature. The app does not require a server, credentials or network connection. Please use a temporary folder and synthetic or non-sensitive screen content for testing.

Sharing is optional and user-initiated. The app does not select recipients or send messages automatically.

Package details: x64 Windows Desktop, minimum OS version 10.0.19041.0.

Thank you.

### Restricted capability justification

The current package declares only runFullTrust as a restricted capability. If Partner Center requests a justification, paste:

SnapFlows is a WPF Windows desktop application packaged with MSIX Desktop Bridge. Its manifest launches the application as Windows.FullTrustApplication, and declares runFullTrust to support that full-trust desktop process.

The capability is required for the packaged WPF application and its normal desktop workflow. SnapFlows uses it to show the editor and system-tray menu, register a user-configured global capture shortcut, enumerate visible windows after the user starts Window capture, capture the selected window using Windows Graphics Capture, read and write PNG images to the user's chosen local directory, create the date-based year/month/day archive, and use the Windows clipboard when the user requests Copy or automatic copying is enabled.

The process runs as the signed-in user without an administrator-elevation request. SnapFlows does not install drivers or services, record general keyboard input, or send images to a developer-operated server. Its date folders are ordinary local directories; they do not imply cloud synchronisation or remote backup.

No other restricted capability is declared in the current manifest.

### Submission notification audience

Partner Center notifies the account owner automatically. Add Developer or Manager members who need certification and publishing updates for SnapFlows.

## 5. Final pre-submission checklist

- [ ] Verify the reserved name, Store product ID, package identity and publisher in Partner Center Product identity.
- [ ] Run assets/build-icons.ps1 on Windows so Packaging/Images exists before packaging.
- [ ] Upload the newest successful SnapFlows .msixupload package.
- [ ] Verify the x64 architecture, Windows.Desktop target and package version.
- [ ] Upload four real desktop PNG screenshots with captions.
- [ ] Enter the privacy policy in PRIVACY-POLICY.md directly, or publish it at a public URL.
- [ ] Consider adding a real, monitored support email or public support URL (recommended, but optional for a non-Xbox Windows app).
- [ ] Complete the IARC rating questionnaire truthfully.
- [ ] Preview the listing and verify that the date-folder workflow is represented accurately.
- [ ] Keep publication on hold until you are ready to release.

The GitHub repository is private. Do not provide its file URLs as public customer support, privacy or product website links.

## 6. Product-accuracy notes

The distinctive SnapFlows behavior is its local date-based archive: captures are placed under a YYYY/MM/DD folder below the user's selected root folder. Recent screenshots searches those date folders for convenient access. This is not a cloud backup or synchronisation service. Do not describe it as one.

## 7. Microsoft references

- Create an MSIX app submission: https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/msix/create-app-submission
- Enter MSIX app properties: https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/msix/enter-app-properties
- Product declarations: https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/msix/product-declarations
- Store listing fields and limits: https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/msix/add-and-edit-store-listing-info
- Screenshot specifications: https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/msix/screenshots-and-images
- Submission options and certification notes: https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/msix/manage-submission-options
- Microsoft Store policies: https://learn.microsoft.com/en-us/windows/apps/publish/store-policies
