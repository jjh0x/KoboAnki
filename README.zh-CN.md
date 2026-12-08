# KoboAnki 简体中文说明

[English](README.md) · **简体中文**

在 Kobo 的 KOReader 中直接复习 Anki 卡片，通过 Wi-Fi 与 AnkiWeb 双向同步。插件在设备上运行 Anki 排程器，支持 SM-2 和 FSRS。首次同步后，日常复习无需一直连接电脑。

[下载中英文测试版 v0.1.0-zh.1](https://github.com/jjh0x/KoboAnki/releases/tag/v0.1.0-zh.1) · [原作者项目](https://github.com/aangelo861/KoboAnki)

## 安装前

- Kobo 上需要装好 [KOReader](https://github.com/koreader/koreader/wiki/Installation-on-Kobo-devices)。可选装 [NickelMenu](https://pgaskin.net/NickelMenu/)，从 Kobo 主页直接进入牌组列表。
- 准备一个 [AnkiWeb 账号](https://ankiweb.net/)。先在电脑或手机上备份集合并完成同步。Kobo 首次使用时会从云端下载牌组。

## 安装与更新

1. 下载含 `bin/kanki` 的安装包并解压。GitHub 自动生成的 Source code 压缩包不含这个程序。
2. 关闭 Anki 和 KOReader，用 USB 连接 Kobo，在设备上点「连接」。电脑会显示 `KOBOeReader` 磁盘。Mac 访达可按 `⌘ ⇧ .` 显示隐藏文件，Windows 资源管理器可勾选「隐藏的项目」。
3. 将整个 `kanki.koplugin` 目录复制到 `.adds/koreader/plugins/`。更新前先将旧插件目录备份到电脑，再替换该目录。保留 `.adds/kanki/` 和 `.adds/koreader/settings/kanki.lua`。
4. 如需 NickelMenu 入口，把 `NickelMenu/kanki` 复制到 `.adds/nm/`。已有入口可以跳过。
5. 安全弹出设备，再打开 KOReader。Mac 也可以按[英文安装说明](README.md#install-about-5-minutes)使用安装包内的脚本完成复制和弹出。

## 登录与语言选择

- 点屏幕顶部，选择 **☰ → Anki → 登录 AnkiWeb**，输入邮箱和密码，再打开 **Anki → 牌组**。首次同步会先下载卡片，图片和声音文件在后台同步。卡片下载后即可开始复习。
- 在 **Anki → 设置 → 语言** 中选择「跟随 KOReader」、简体中文或 English。英文入口为 **Anki → Settings → Language**。如果从 NickelMenu 进入牌组列表，点左上角菜单即可打开设置。
- 选择语言后菜单自动关闭，重新打开即可查看。语言偏好只影响插件界面，牌组名、卡片内容、KOReader 系统控件和服务器原始消息保持原样。

## 日常复习

| 操作 | 方法 |
| --- | --- |
| 选择牌组 | 点牌组名开始学习。三个数字依次表示未学习、学习中和待复习的卡片数。 |
| 查看答案 | 点卡片或按任意翻页键。 |
| 评分 | 点「重来、困难、良好、简单」。默认下一页为「良好」，上一页为「重来」，可在设置中对调。 |
| 查看图片 | 点图片或顶栏「图片」全屏查看，双指缩放并拖动。图片遮挡题请用顶栏按钮，以免提前显示答案。 |
| 管理卡片 | 使用顶栏撤销，或在菜单中设置旗标、搁置和暂停卡片。 |
| 调整前光 | 左侧上下滑动调亮度，右侧调色温，也可点顶栏的 ☼。 |
| 计时与统计 | 在设置中配置学习计时、番茄钟和休眠屏幕。选择「今日统计」查看学习情况。 |
| 同步 | 默认在打开牌组列表和结束复习时同步，也可点「同步」手动执行。 |

## 数据与回退

- **完整同步只允许从 AnkiWeb 下载**。如果出现冲突，先确认云端数据完整。下载会覆盖本机尚未上传的更改。
- 集合、媒体、日志和含同步密钥的 `auth.json` 位于 `.adds/kanki/`。请勿公开此目录。通过 USB 连接电脑前先退出插件。
- 部分联发科机型退出时默认重启设备，以避开返回 Kobo 主页时可能发生的固件故障。可在设置中调整。
- 回退时用备份替换插件目录。卸载时移除插件目录和 `.adds/nm/kanki` 即可保留学习数据。

## 开发与许可

Lua 界面由 `koplugin/kanki.koplugin/` 提供，Rust 后端在本机运行。实现细节见 [DESIGN.md](DESIGN.md)，编译步骤见[英文说明](README.md#building-from-source)，测试见[开发指南](koplugin/devtools/README.md)。

插件代码采用 [MIT](LICENSE)。包含 Anki 核心的可执行程序按 [AGPL v3](LICENSE-AGPL-3.0.txt) 分发。简体中文复用了 Anki 的部分官方译文，来源与 BSD 3-Clause 声明见[译文说明](koplugin/kanki.koplugin/ANKI-TRANSLATIONS.txt)。KoboAnki 是独立项目，与 Ankitects、Kobo 和 KOReader 无隶属关系。
