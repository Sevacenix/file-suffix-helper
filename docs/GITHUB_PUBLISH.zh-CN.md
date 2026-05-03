# GitHub 发布指南

当前目录还不是 git 仓库。准备发布时，请在项目根目录执行下面步骤。

## 1. 选择仓库名称

推荐名称：

- `file-suffix-helper`
- `macos-file-suffix-helper`
- `suffix-polishing-studio`

先在 GitHub 上创建一个空仓库。如果你想把本地项目原样推上去，创建仓库时不要勾选 GitHub 自动生成 README、License 或 `.gitignore`。

## 2. 构建发布产物

```sh
scripts/run_tests.sh
scripts/build_app.sh
```

预期产物：

```text
dist/File-Suffix-Helper-en.zip
dist/File-Suffix-Helper-zh-CN.zip
```

## 3. 初始化本地 Git 仓库

```sh
git init
git add .
git commit -m "Initial release"
git branch -M main
```

## 4. 关联你的 GitHub 仓库

替换 `YOUR_USER` 和 `YOUR_REPO`：

```sh
git remote add origin git@github.com:YOUR_USER/YOUR_REPO.git
git push -u origin main
```

如果你更习惯 HTTPS：

```sh
git remote add origin https://github.com/YOUR_USER/YOUR_REPO.git
git push -u origin main
```

## 5. 创建 Release

```sh
git tag v1.0.0
git push origin v1.0.0
```

然后在 GitHub 网页上：

1. 打开你的仓库。
2. 进入 **Releases**。
3. 点击 **Draft a new release**。
4. 选择 tag `v1.0.0`。
5. 上传：
   - `dist/File-Suffix-Helper-en.zip`
   - `dist/File-Suffix-Helper-zh-CN.zip`
6. Release 标题建议使用 `File Suffix Helper v1.0.0`。

建议 Release notes：

```md
Initial release.

- Native macOS drag-and-drop app for batch changing or adding file extensions.
- English and Chinese editions.
- Quick presets for images, documents, archives, and media.
- Safe conflict handling: existing target files are skipped, never overwritten.
- Includes a custom app icon.

Note: the app is unsigned and not notarized. If macOS blocks it, right-click the app and choose Open.
```

## 6. 正式公开前建议

- 项目已经包含 MIT `LICENSE`。
- 如果希望下载体验更顺滑，可以考虑对 App 做代码签名和公证。
- UI 有较大变化后，建议更新 README 截图。
