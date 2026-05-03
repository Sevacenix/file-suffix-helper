# 文件后缀助手

[English README](README.md)

文件后缀助手是一个原生 macOS 小工具，用于批量更改或添加文件名后缀。它适合处理“这些文件后缀错了”或“这一批文件没有后缀”的小场景：把文件拖进窗口，选择常见后缀或手动输入后缀，确认预览后再执行改名。

![文件后缀助手截图](docs/assets/file-suffix-helper-zh.png)

## 它能做什么

- 修改已有后缀，例如把 `photo.jpeg` 改成 `photo.png`。
- 给没有后缀的文件添加后缀，例如把 `README` 改成 `README.txt`。
- 按最后一个点判断后缀，所以选择 `zip` 时，`archive.tar.gz` 会变成 `archive.tar.zip`。
- 改名前显示预览表格。
- 遇到目标文件已存在时跳过，不覆盖已有文件。
- 只处理你明确拖入 App 的文件。

## 功能亮点

- **原生 macOS App**：AppKit 窗口、拖放输入，不依赖 Finder 自动化。
- **常见后缀快捷选择**：JPG、JPEG、PNG、WEBP、GIF、HEIC、TIFF、BMP、PDF、TXT、MD、DOCX、XLSX、PPTX、CSV、ZIP、RAR、7Z、TAR、GZ、MP3、WAV、MP4、MOV、M4A。
- **自定义后缀输入**：支持输入 `jpg` 或 `.jpg`，内部会统一转换为小写。
- **安全改名流程**：先预览，再执行。
- **冲突安全**：目标文件已存在时跳过，永不覆盖。
- **中英文双版本**：同一份源码构建中文和英文 App 包。
- **专用图标**：内置 macOS 可用的 `.icns` App 图标。

## 下载

请从 GitHub **Releases** 页面下载最新版。

发布附件：

- `File-Suffix-Helper-en.zip`：英文界面。
- `File-Suffix-Helper-zh-CN.zip`：中文界面。

当前 App 没有签名和公证。如果 macOS 拦截下载后的 App，请右键点击 App，然后选择 **打开**。

## 使用方法

1. 打开 App。
2. 把文件拖入拖放区域。
3. 选择一个预设后缀，或在目标后缀输入框里输入自定义后缀。
4. 检查预览表格。
5. 点击 **执行改名**。

文件会在原位置改名。文件夹、包文件、符号链接和不支持的项目会被跳过。

## 从源码构建

构建中英文两个版本：

```sh
chmod +x scripts/build_app.sh
scripts/build_app.sh
```

单独构建某个版本：

```sh
scripts/build_app.sh en
scripts/build_app.sh zh
```

生成的 App：

- `.build/File Suffix Helper.app`
- `.build/文件后缀助手.app`

生成的发布压缩包：

- `dist/File-Suffix-Helper-en.zip`
- `dist/File-Suffix-Helper-zh-CN.zip`

## 测试

```sh
chmod +x scripts/run_tests.sh
scripts/run_tests.sh
```

当前测试覆盖后缀规范化、替换规则、冲突处理、不支持目录、真实临时文件改名等场景。

## 环境要求

- macOS 13 或更高版本。
- Apple Command Line Tools，包含 `swiftc`、`sips` 和 `iconutil`。
- 当前手工构建脚本不需要完整 Xcode。

## 项目结构

```text
Sources/SuffixPolishingCore/       核心改名逻辑和预设后缀
Sources/SuffixPolishingStudio/     原生 macOS AppKit 界面
Tests/SuffixPolishingCoreTests/    轻量命令行测试 runner
Resources/                         图标源文件和生成的 .icns
scripts/                           构建和测试脚本
docs/                              发布指南和截图
```

## GitHub 发布

上传和发布步骤见：[docs/GITHUB_PUBLISH.zh-CN.md](docs/GITHUB_PUBLISH.zh-CN.md)。

## 许可证

MIT License。见 [LICENSE](LICENSE)。
