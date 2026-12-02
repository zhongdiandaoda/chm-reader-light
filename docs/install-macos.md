# macOS Install Guide

Use this guide when installing a release build from GitHub. Local development and source builds are covered in the main [README](../README.md).

## Choose the Right Download

Download the latest release from [GitHub Releases](https://github.com/zhongdiandaoda/chm-reader-light/releases):

- Apple Silicon Macs: [CHMReaderLight-mac-arm64.dmg](https://github.com/zhongdiandaoda/chm-reader-light/releases/latest/download/CHMReaderLight-mac-arm64.dmg) (recommended drag-to-install disk image).
- ZIP alternative: [CHMReaderLight-mac-arm64.zip](https://github.com/zhongdiandaoda/chm-reader-light/releases/latest/download/CHMReaderLight-mac-arm64.zip).

If GitHub Releases does not have a public build yet, use the source-run path in the [README](../README.md).

If you are not sure which Mac you have, choose **Apple menu > About This Mac** and check the chip or processor line.

Homebrew is not a supported install path yet.

## Verify the Download

Each release DMG and zip is published with a matching checksum. Download the pair for your architecture into the same folder:

- DMG checksum: [CHMReaderLight-mac-arm64.dmg.sha256](https://github.com/zhongdiandaoda/chm-reader-light/releases/latest/download/CHMReaderLight-mac-arm64.dmg.sha256)
- ZIP checksum: [CHMReaderLight-mac-arm64.zip.sha256](https://github.com/zhongdiandaoda/chm-reader-light/releases/latest/download/CHMReaderLight-mac-arm64.zip.sha256)

Then run the matching command:

```bash
shasum -a 256 -c CHMReaderLight-mac-arm64.dmg.sha256
# For the ZIP download:
shasum -a 256 -c CHMReaderLight-mac-arm64.zip.sha256
```

An `OK` result means your download matches the checksum published with the release.

For an optional provenance check, use GitHub artifact attestation after installing the GitHub CLI:

```bash
gh attestation verify CHMReaderLight-mac-arm64.dmg --repo zhongdiandaoda/chm-reader-light
# For the ZIP download:
gh attestation verify CHMReaderLight-mac-arm64.zip --repo zhongdiandaoda/chm-reader-light
```

This confirms the download was produced by this repository's GitHub Actions release workflow.

## First Launch

Open the DMG and drag **CHMReaderLight.app** onto the **Applications** shortcut. Wait for copying to finish, eject the CHMReaderLight disk image, then open the app from Applications.

For the ZIP alternative, unzip the download and move `CHMReaderLight.app` into `/Applications` or another folder you control.

Current release builds are not Apple-notarized yet. If macOS blocks the first launch, open **System Settings > Privacy & Security**, review the blocked app message, and allow CHMReaderLight to open. See [Signing and Notarization](./signing-notarization.md) for the current macOS trust status.

The app reads local `.chm` files only after you add or open them. It does not upload documents, copy source CHM files into the library, or require an account.

## Update or Remove

To update, download a newer release. Replace the existing `CHMReaderLight.app`.

To remove the app, delete `CHMReaderLight.app`. Library metadata and extracted-book cache live in the app data folder; choose **Help > Reveal App Data Folder** before removing the app if you want to inspect or delete local state.

For launch, cache, encoding, or missing-source issues, start with [Troubleshooting](./troubleshooting.md). For local data boundaries, see [Privacy and Local Data](./privacy.md).

## After a Successful Install

- [Star the repository](https://github.com/zhongdiandaoda/chm-reader-light) or use **Help > Star on GitHub** if CHMReaderLight solves your offline CHM workflow.
- [watch releases](https://github.com/zhongdiandaoda/chm-reader-light/releases) if you want to know when a newer packaged build is available.
- Use **Help > Copy Share Text** to send a ready-made summary with release, star, feedback, and showcase links when recommending the app to another macOS CHM user.
- Use the [release-feedback Discussion](https://github.com/zhongdiandaoda/chm-reader-light/discussions/new?category=release-feedback) when download, checksum, notarization, screenshot, demo, or support details would make the release easier to trust, star, watch, or share.

## Local Test Builds

Run `npm run install:local:mac` (or `npm run install:mac`) to build and install **CHMReaderLight Local** with a purple laboratory-flask icon. Use `npm run package:local:mac` to build without installing.

The local app installs to `/Applications/CHMReaderLight Local.app`, uses the bundle identifier `com.liuqi.chmreader.local`, and stores its library and settings in `~/Library/Application Support/CHMReaderLight Local`. It can run alongside the release app. After local installation, the build copy and any previous local version are saved as ZIP archives so macOS Apps lists only the installed copy. Release packaging and download artifacts continue to use CHMReaderLight and the coral book icon.
