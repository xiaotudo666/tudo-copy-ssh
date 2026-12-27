<h1 align="center">tudo-copy-ssh</h1>

<p align="center">
  <a href="https://github.com/xiaotudo666/tudo-copy-ssh/releases/latest"><img alt="Version" src="https://img.shields.io/github/v/release/xiaotudo666/tudo-copy-ssh?label=Version&amp;color=1677c8"></a>
  <a href="https://github.com/xiaotudo666/tudo-copy-ssh/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/xiaotudo666/tudo-copy-ssh?style=flat&amp;label=Stars&amp;logo=github&amp;color=238636"></a>
  <a href="https://github.com/xiaotudo666/tudo-copy-ssh/blob/main/TudouSSHChat.xcodeproj/project.pbxproj"><img alt="Swift" src="https://img.shields.io/badge/Swift-5-orange?logo=swift&amp;logoColor=white"></a>
  <a href="https://github.com/xiaotudo666/tudo-copy-ssh/blob/main/TudouSSHChat/ContentView.swift"><img alt="SwiftUI" src="https://img.shields.io/badge/UI-SwiftUI-087cca"></a>
  <a href="https://github.com/xiaotudo666/tudo-copy-ssh/releases/tag/v1.0.0"><img alt="macOS" src="https://img.shields.io/badge/macOS-14%2B-525964?logo=apple&amp;logoColor=white"></a>
  <a href="https://github.com/xiaotudo666/tudo-copy-ssh/releases/download/v1.0.0/tudo-copy-ssh-macos.dmg"><img alt="Apple Silicon" src="https://img.shields.io/badge/Apple%20Silicon-arm64-8057b3"></a>
</p>

<p align="center">
  <strong>简体中文</strong> · <a href="./README.zh-Hant.md">繁體中文</a> · <a href="./README.en.md">English</a> · <a href="./README.ja.md">日本語</a>
</p>

tudo-copy-ssh 是一款用 Swift 和 SwiftUI 开发的 macOS SSH 客户端。它把每条命令和对应的输出整理成对话，按 **⌘⇧C** 即可复制最近一组，方便粘贴到工单、笔记或 AI 对话里。

**[下载 DMG · v1.0.0](https://github.com/xiaotudo666/tudo-copy-ssh/releases/download/v1.0.0/tudo-copy-ssh-macos.dmg)** · [发布说明](https://github.com/xiaotudo666/tudo-copy-ssh/releases/tag/v1.0.0) · [X · @xiaotudo666](https://x.com/xiaotudo666)

## 这个工具适合做什么？

假设你在查服务器的磁盘为什么快满了。先运行 `df -h`，再切到日志目录查看文件大小。tudo-copy-ssh 会把每条命令和它的输出配成一组。你可以只复制出问题的那一组，也可以把整个排查过程交给同事或 AI 助手。

应用调用 macOS 自带的 OpenSSH 连接服务器。在同一次连接里，上一条命令切换的目录会保留到下一条。复制操作把文本放到系统剪贴板，由你决定粘贴到哪里。

## 安装与首次连接

1. **安装。** 下载上方的 DMG，打开后把 `tudo-copy-ssh.app` 拖入「应用程序」。现成安装包适用于 Apple 芯片 Mac，系统要求为 macOS 14 或更高版本。v1.0.0 未经 Apple 公证，macOS 可能会阻止首次启动。
2. **切换中文。** 首次启动默认为英文。点右上角 **Settings → Language → 中文 → 完成**。
3. **添加服务器。** 在 **SSH** 页点左侧的 **添加服务器**。如果你平时用 `ssh -p 2222 demo@server.example.com` 登录，可以按下表填写。请把示例替换成自己的服务器信息。

   | 字段 | 示例 | 填写说明 |
   | --- | --- | --- |
   | 名称 | 测试机 | 自己容易辨认的名称 |
   | 主机 / IP | `server.example.com` | 域名或 IP，用户名单独填写 |
   | 端口 | `2222` | 默认值为 `22`，按服务器配置填写 |
   | 用户名 | `demo` | 远程系统的登录用户 |

4. **选择认证方式。** 用 **SSH 私钥** 登录时，点 **选择…** 选取 Mac 上的私钥文件，例如 `id_ed25519`。带口令的私钥需要先在 SSH 代理中解锁。用 **密码** 登录时，填写服务器密码，保存后密码会以明文写入本机。
5. **开始连接。** 点 **保存**，在左侧选中服务器，点右上角的 **连接**。看到绿色的 **已连接** 后，在底部输入命令，点向上箭头发送。需要修改地址或认证信息时，点服务器旁的 **… → 编辑**。

## 试一次：查看磁盘占用

在 Linux 服务器上逐条发送下面的命令，每次等上一条返回后再发送下一条。

```sh
df -h /
cd /var/log
pwd
ls -lh | head -n 10
```

第一条查看根分区的剩余空间。执行 `cd` 后，`pwd` 应显示 `/var/log`，最后一条列出该目录的前几项。即使 `cd` 没有输出，也可以用下一条命令确认工作目录。

| 想复制的内容 | 操作 |
| --- | --- |
| 命令或输出中的几行 | 选中文字，按 **⌘C** |
| 刚执行的命令和输出 | 按 **⌘⇧C** |
| 较早的一条命令和输出 | 点该组下方的 **复制两份** |
| 当前服务器保存的全部记录 | 点顶部的 **复制对话**，其中可能包含上次连接的记录 |

例如，执行 `pwd` 后按 **⌘⇧C**，粘贴出来的内容如下。

```text
$ pwd

/var/log
```

## 浏览目录与常见问题

- **查看远程文件。** 连接后切到 **SFTP**，左侧从 Mac 桌面开始浏览，右侧点刷新按钮查看远程当前目录。要换远程目录，回到 **SSH** 执行 `cd`，再切回来刷新。v1.0.0 通过 SSH 执行 `pwd; ls -la` 获取列表，仅支持查看，暂不支持上传和下载。
- **连接失败。** 在 Mac 的「终端」里用相同的主机、端口和用户名运行 `ssh -p 2222 demo@server.example.com`。私钥登录时加上 `-i` 和私钥路径。根据终端提示核对登录信息，再回到应用点 **连接**。
- **命令一直等待输入。** 这个界面适合执行后会返回结果的命令。遇到 `vim`、`top` 等全屏交互程序时，请使用终端。若当前会话卡住，可以点 **断开** 后重新连接。

## 用什么编译？如何自己构建？

应用用 **Swift** 编写，界面使用 **SwiftUI**，剪贴板和文件选择使用 **AppKit**。工程使用 Swift 5 语言模式，部署目标为 macOS 14。构建脚本调用 Xcode 的 `xcodebuild` 编译 Release 版，再用 `swiftc` 编译并运行数据模型的 JSON 读写自检，最后用 `hdiutil` 制作 DMG。

安装完整的 Xcode 后，在 Mac 的「终端」里运行以下命令。直接安装上方的 DMG 可以跳过编译。

```sh
git clone https://github.com/xiaotudo666/tudo-copy-ssh.git
cd tudo-copy-ssh
./build.sh
open dist/tudo-copy-ssh.app
```

每次构建都会重新创建 `build/` 和 `dist/`。应用输出到 `dist/tudo-copy-ssh.app`。磁盘映像服务可用时，还会生成 `dist/tudo-copy-ssh-macos.dmg`。要在 Xcode 中查看源码，可打开 [TudouSSHChat.xcodeproj](TudouSSHChat.xcodeproj)。

## 本地数据

数据目录为 `~/Library/Application Support/tudo-copy-ssh/`。

| 文件 | 内容 |
| --- | --- |
| `servers.json` | 服务器名称、地址、端口、用户名、认证方式和私钥路径 |
| `conversation.json` | 按服务器保存的命令及输出 |
| `passwords.json` | **明文保存的登录密码** |

分享整段对话前，请检查历史输出中是否包含密码、令牌或其他敏感信息。
