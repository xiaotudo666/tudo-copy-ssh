# tudo-copy-ssh

轻量的 macOS SSH 客户端。每条命令和对应的输出放在一起，方便回看排查过程，也能一键复制给 AI 助手。

A lightweight SSH client for macOS. Each command appears alongside its output, so you can retrace a debugging session or copy a complete exchange into an AI chat.

## 使用方法

1. 添加服务器，填写主机、端口和用户名，选择私钥或密码登录。
2. 连接后连续执行命令。你可以单独复制命令、输出，或复制整段会话。
3. 按 **⌘⇧C** 复制最近一条命令及其输出，粘贴到你选择的工具中。

支持中英文界面、断线重连和本地与远程目录浏览。文件面板目前仅支持浏览。

## 从源码构建

在装有 Xcode 的 macOS 14 或更高版本上，在项目根目录运行以下命令。

```sh
./build.sh
```

脚本会重新生成 `build/` 和 `dist/`，编译应用并运行模型自检。打开 `dist/tudo-copy-ssh.app` 即可使用。支持创建磁盘映像时，脚本还会生成 DMG。

**本地数据**　服务器配置、命令和输出保存在 `~/Library/Application Support/tudo-copy-ssh/`。保存的密码以明文写入该目录下的 `passwords.json`。向他人或 AI 助手分享前，请检查复制内容中是否含有敏感信息。

## Getting started

1. Add a server, enter the host, port and username, then choose a private key or password.
2. Connect and run commands in a persistent shell. Copy a command, its output or the entire conversation.
3. Press **⌘⇧C** to copy the latest command and its output, then paste them into the tool of your choice.

The app supports English and Chinese, reconnection and side-by-side browsing of local and remote directories. The file browser is read-only.

## Build from source

On macOS 14 or later with Xcode installed, run `./build.sh` from the project root. The script recreates `build/` and `dist/`, compiles the app and runs the model self-check. Open `dist/tudo-copy-ssh.app` to get started. The script also creates a DMG when disk image services are available.

**Local data**　Server profiles, commands and output are stored in `~/Library/Application Support/tudo-copy-ssh/`. Saved passwords are written in plain text to `passwords.json` in that folder. Review copied text for sensitive details before sharing it.
