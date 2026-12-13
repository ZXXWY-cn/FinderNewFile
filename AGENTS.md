# FinderNewFile 开发交接

这是一个独立的 macOS Objective-C 项目。项目根目录是本文件所在目录，源码、模板和脚本均在这里。无需访问原作者的工作区或已安装应用。

## 修改入口

- 菜单类型、标题、顺序、应用图标标识、条件显示（`requiresApp`）、重名处理都在 `Sources/Common.m`。类型表同时驱动扩展与宿主，请求键（`key`）必须唯一，并且只使用小写字母和数字。`applicationID` 支持逗号分隔的多个 Bundle ID。
- 菜单展示和右键目标目录在 `Sources/Menu.m`。保留空白处一级菜单。调整 Finder Sync 行为时同步检查 `Config/Menu.plist` 的入口类。
- 宿主应用入口、提示与文件选中逻辑在 `Sources/Host.m`。模板在 `Templates/`。三个零字节文件是有效模板，不能清理掉。
- 保留独占创建和类型白名单。不要接受 URL 自定义文件名或执行脚本。构建标识由脚本临时生成，不能把本地标识、私人路径或签名证书提交进仓库。

## 验证

1. 修改后在项目根目录执行 `bash scripts/build.sh`。测试创建全部模板、特殊字符路径、非法请求、缺失模板和重名时的原文件保护。
2. 修改模板数量或菜单时，同时检查 `Tests/Smoke.m`、`README.md`、`docs/menu.svg`。Office 模板可用 `unzip -tq Templates/Blank.docx` 等命令检查结构，再用相应软件验证能否打开。
3. 只为检查代码时不需要安装。需要实机验收时，按 README 安装，在空白处右键检查图标、扩展名和自动编号。安装会更改当前用户的访达扩展设置。
4. Demo 的应用标识是 `local.findernewfile.demo`。不要覆盖、禁用或卸载其他版本和其他访达扩展。发布只包含源码与模板，不包含 `build/`、个人设置或测试文档。
