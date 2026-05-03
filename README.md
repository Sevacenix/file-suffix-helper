# File Suffix Helper

[中文说明](README.zh-CN.md)

File Suffix Helper is a small native macOS utility for batch changing or adding file name extensions. It is built for the everyday “these files have the wrong suffix” moment: drop files into the window, choose a common extension or type your own, review the target names, and rename only when you are ready.

![File Suffix Helper screenshot](docs/assets/file-suffix-helper-en.png)

## What It Does

- Changes existing file extensions, such as `photo.jpeg` to `photo.png`.
- Adds an extension to files without one, such as `README` to `README.txt`.
- Uses the last dot as the extension boundary, so `archive.tar.gz` becomes `archive.tar.zip` when `zip` is selected.
- Shows a preview table before any file is renamed.
- Skips target-name conflicts instead of overwriting files.
- Processes only the files you explicitly drop into the app.

## Highlights

- **Native macOS app**: AppKit window, drag-and-drop input, no Finder automation.
- **Quick presets**: JPG, JPEG, PNG, WEBP, GIF, HEIC, TIFF, BMP, PDF, TXT, MD, DOCX, XLSX, PPTX, CSV, ZIP, RAR, 7Z, TAR, GZ, MP3, WAV, MP4, MOV, and M4A.
- **Custom extension input**: accepts `jpg` or `.jpg` and normalizes to lowercase.
- **Safe rename flow**: preview first, apply second.
- **Conflict-safe behavior**: existing target files are skipped, never overwritten.
- **Bilingual builds**: English and Chinese app bundles are produced from the same source.
- **Custom icon**: includes a macOS-ready `.icns` app icon.

## Download

Download the latest release from the GitHub **Releases** page.

Release assets:

- `File-Suffix-Helper-en.zip` — English interface.
- `File-Suffix-Helper-zh-CN.zip` — Chinese interface.

The app is currently unsigned and not notarized. If macOS blocks it after download, right-click the app and choose **Open**.

## Usage

1. Open the app.
2. Drop files into the drop zone.
3. Choose one of the preset extensions, or type a custom extension in the target field.
4. Check the preview table.
5. Click **Rename**.

Files are renamed in place. Folders, packages, symbolic links, and unsupported entries are skipped.

## Build From Source

Build both language editions:

```sh
chmod +x scripts/build_app.sh
scripts/build_app.sh
```

Build one edition:

```sh
scripts/build_app.sh en
scripts/build_app.sh zh
```

Generated apps:

- `.build/File Suffix Helper.app`
- `.build/文件后缀助手.app`

Generated release archives:

- `dist/File-Suffix-Helper-en.zip`
- `dist/File-Suffix-Helper-zh-CN.zip`

## Test

```sh
chmod +x scripts/run_tests.sh
scripts/run_tests.sh
```

The current test suite covers extension normalization, replacement rules, conflict handling, unsupported directories, and real temporary-file rename operations.

## Requirements

- macOS 13 or later.
- Apple Command Line Tools with `swiftc`, `sips`, and `iconutil`.
- Full Xcode is not required for the current manual build scripts.

## Project Structure

```text
Sources/SuffixPolishingCore/       Core rename logic and presets
Sources/SuffixPolishingStudio/     Native macOS AppKit interface
Tests/SuffixPolishingCoreTests/    Lightweight command-line test runner
Resources/                         App icon source and generated .icns
scripts/                           Build and test scripts
docs/                              Publishing guide and screenshots
```

## GitHub Publishing

See [docs/GITHUB_PUBLISH.en.md](docs/GITHUB_PUBLISH.en.md) for step-by-step publishing and release instructions.

## License

MIT License. See [LICENSE](LICENSE).
