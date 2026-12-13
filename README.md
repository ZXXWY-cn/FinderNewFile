# FinderNewFile

在 Mac 桌面或访达文件夹的空白处点右键，直接新建 Word、PowerPoint、Excel、TXT、CSV、Python 或 HTML 文件。

![FinderNewFile 右键菜单示意图](docs/menu.svg)

*上图为菜单示意图。实际图标由 macOS 和本机已安装的应用提供。*

## 快速开始

需要 Mac 和 Xcode 命令行工具，构建目标为 macOS 13 及以上。无需安装 Python、Homebrew 或 Office 即可构建。若没有开发工具，先运行 `xcode-select --install`，等待安装完成。

下载并解压仓库，打开终端，进入包含本文件的目录，运行以下命令。

```bash
bash scripts/install.sh
```

脚本编译并测试代码，把应用安装到 `~/Applications/FinderNewFile.app`，注册并请求启用访达扩展。使用自己的账户运行，无需 sudo。

1. 在本地可写文件夹的空白处点右键。
2. 选择「新建 Excel 工作簿」或其他格式。访达会选中新文件。
3. 按回车键重命名。再次新建同类文件时，名称会自动附加 `2`、`3` 等编号，已有文件不会被覆盖。

若没有显示菜单，打开 `~/Applications/FinderNewFile.app`，点「管理扩展」，在系统设置中启用 FinderNewFile，然后重新打开访达窗口。不同版本的 macOS 可能需要手动确认扩展或目标文件夹的访问权限。建议先在本地文件夹测试，云盘目录可能由其他扩展管理。

## 文件模板

| 右键菜单 | 扩展名 | 初始内容 |
| --- | --- | --- |
| 新建 Word 文档 | `.docx` | 空白文档 |
| 新建 PowerPoint 演示文稿 | `.pptx` | 一张宽屏标题幻灯片 |
| 新建 Excel 工作簿 | `.xlsx` | 一个空白工作表 |
| 新建 TXT 文本 | `.txt` | 空文件 |
| 新建 CSV 表格 | `.csv` | 空文件，无预设列名 |
| 新建 Python 脚本 | `.py` | 空文件，创建时不会执行 |
| 新建 HTML 网页 | `.html` | UTF-8 网页骨架，正文为空 |

### WPS Office 自动检测

如果本机已安装 Mac 版 WPS Office（自动检测 `com.kingsoft.wpsoffice.mac`、`com.kingsoft.wpsoffice.mac.global` 和 `com.kingsoft.wpsoffice`），右键菜单会在原有 7 项下方额外显示一组 WPS 选项；未安装 WPS 时只显示上方 7 项：

| 右键菜单（仅安装 WPS 时显示） | 扩展名 | 初始内容 |
| --- | --- | --- |
| 新建 WPS 文字文档 | `.docx` | 空白文档（复用 `Blank.docx`） |
| 新建 WPS 演示文稿 | `.pptx` | 一张宽屏标题幻灯片（复用 `Blank.pptx`） |
| 新建 WPS 表格 | `.xlsx` | 一个空白工作表（复用 `Blank.xlsx`） |

Office 模板分别由 python-docx、python-pptx 和 openpyxl 生成，已随项目提供。只需把同名文件替换到 [Templates](Templates) 即可改变默认内容。使用自定义 Office 模板时，请先检查文档属性、批注和隐藏内容。

## 只构建和测试

```bash
bash scripts/build.sh
```

构建输出为 `build/FinderNewFile.app`。此命令不会安装应用或更改访达扩展开关。它会运行 [Smoke.m](Tests/Smoke.m) 并验证本地签名。GitHub Actions 也会执行此流程。自动测试不覆盖右键交互，安装后请按上方步骤手动验证。

## 更新和卸载

```bash
bash scripts/uninstall.sh
```

卸载脚本检查应用标识，注销扩展并把本 Demo 移到废纸篓。它不会移除已新建的文档。更新时先卸载，再运行安装脚本。若另有提供相同菜单的扩展，可以在系统设置里只启用其中一个，避免菜单重复。

## 代码与权限

- [Menu.m](Sources/Menu.m) 使用 Finder Sync 添加空白处菜单，按应用标识请求图标，找不到时使用文件类型图标。
- [Common.m](Sources/Common.m) 定义菜单顺序、文件类型和创建规则。要加新类型，在 `FileTypes` 添加一行，并提供对应的 `Templates/Blank.扩展名`。
- [Host.m](Sources/Host.m) 接收请求，通过本地模板创建文档并让访达选中它。扩展使用 App Sandbox，宿主应用不在沙盒中，写入受当前账户和 macOS 文件夹权限限制。
- 两者通过自定义 URL 通信，URL 包含目标目录和扩展名。构建脚本为每次构建生成独立的 URL scheme 和请求标识，用于匹配宿主和扩展。这些值可从本机应用读取，不能充当强身份认证。只接受预设模板类型，文件名由宿主生成。
- 本项目使用本机临时签名，面向源码构建和本地演示。构建产物未经 Developer ID 签名或 Apple 公证。请分享源码，避免提交 `build/`。

开发与交接说明见 [AGENTS.md](AGENTS.md)。

## 免责声明

- 本项目仅供学习、研究与个人本地使用，按「现状（AS IS）」提供，不附带任何明示或暗示的适用性或无故障保证。
- 编译、安装、启用访达扩展及使用本项目所产生的风险均由使用者自行承担。作者不对因使用或修改本项目导致的任何数据丢失、系统异常、兼容性问题或直接/间接损失承担责任。
- 本项目采用本机临时签名，未经 Apple 公证，请仅从可信源码自行构建并在个人设备上使用。
- 文中及菜单中涉及的 macOS、Microsoft Word / PowerPoint / Excel、WPS Office 等名称与图标均归各自权利人所有，本项目与 Apple、Microsoft 及金山办公（WPS）无任何官方关联或背书。

## 开源协议

本项目基于 [MIT License](LICENSE) 开源。
