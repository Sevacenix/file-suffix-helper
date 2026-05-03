# GitHub Publishing Guide

This folder is not currently a git repository. Use the steps below from the project root when you are ready to publish.

## 1. Pick a Repository Name

Recommended names:

- `file-suffix-helper`
- `macos-file-suffix-helper`
- `suffix-polishing-studio`

Create an empty GitHub repository first. Do not add a README, license, or `.gitignore` on GitHub if you want to push this local project as-is.

## 2. Build Release Artifacts

```sh
scripts/run_tests.sh
scripts/build_app.sh
```

Expected artifacts:

```text
dist/File-Suffix-Helper-en.zip
dist/File-Suffix-Helper-zh-CN.zip
```

## 3. Initialize Git Locally

```sh
git init
git add .
git commit -m "Initial release"
git branch -M main
```

## 4. Connect Your GitHub Repo

Replace `YOUR_USER` and `YOUR_REPO`:

```sh
git remote add origin git@github.com:YOUR_USER/YOUR_REPO.git
git push -u origin main
```

If you prefer HTTPS:

```sh
git remote add origin https://github.com/YOUR_USER/YOUR_REPO.git
git push -u origin main
```

## 5. Create a Release

```sh
git tag v1.0.0
git push origin v1.0.0
```

On GitHub:

1. Open your repository.
2. Go to **Releases**.
3. Choose **Draft a new release**.
4. Select tag `v1.0.0`.
5. Upload:
   - `dist/File-Suffix-Helper-en.zip`
   - `dist/File-Suffix-Helper-zh-CN.zip`
6. Use the release title `File Suffix Helper v1.0.0`.

Suggested release notes:

```md
Initial release.

- Native macOS drag-and-drop app for batch changing or adding file extensions.
- English and Chinese editions.
- Quick presets for images, documents, archives, and media.
- Safe conflict handling: existing target files are skipped, never overwritten.
- Includes a custom app icon.

Note: the app is unsigned and not notarized. If macOS blocks it, right-click the app and choose Open.
```

## 6. Before Public Launch

- The project already includes an MIT `LICENSE`.
- Consider code signing and notarization for a smoother install experience.
- Update screenshots after major UI changes.
