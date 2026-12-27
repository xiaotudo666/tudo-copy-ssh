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
  <a href="./README.md">简体中文</a> · <a href="./README.zh-Hant.md">繁體中文</a> · <strong>English</strong> · <a href="./README.ja.md">日本語</a>
</p>

A native macOS SSH client that pairs each command with its output. Press **⌘⇧C** to copy the latest exchange, then paste it into a bug report, your notes or an AI chat.

**[Download DMG · v1.0.0](https://github.com/xiaotudo666/tudo-copy-ssh/releases/download/v1.0.0/tudo-copy-ssh-macos.dmg)** · [Release notes](https://github.com/xiaotudo666/tudo-copy-ssh/releases/tag/v1.0.0) · [X · @xiaotudo666](https://x.com/xiaotudo666)

## What does it do?

When you investigate a full disk, you might check free space, change directories and list log files. tudo-copy-ssh keeps each command beside its output. You can copy a single result for a ticket or share the steps you took with a teammate or AI assistant.

The app runs the OpenSSH client bundled with macOS. Commands share a shell while you stay connected, so a directory change carries over to the next command. Copying sends text to the macOS clipboard. You choose where to paste it.

## Install and connect

1. Download the [v1.0.0 DMG](https://github.com/xiaotudo666/tudo-copy-ssh/releases/download/v1.0.0/tudo-copy-ssh-macos.dmg), open it and drag `tudo-copy-ssh.app` into Applications. The download requires an Apple silicon Mac running macOS 14 or later. Apple has not notarized this build, so macOS may block the first launch.
2. Open **SSH → Add Server**. For a connection like `ssh -p 2222 demo@server.example.com`, enter the following fields using your own connection details.

   | Field | Example | What to enter |
   | --- | --- | --- |
   | Name | Test server | A label for the sidebar |
   | Host / IP | `server.example.com` | Hostname or IP address |
   | Port | `2222` | Your SSH port, which defaults to `22` |
   | Username | `demo` | Your account on the remote machine |

3. Select **SSH Private Key → Choose…** and pick the private key file, such as `id_ed25519`. Unlock passphrase-protected keys in your SSH agent first. If you select **Password**, the app saves the password locally in plain text.
4. Click **Save**, select the server in the sidebar and click **Connect**. Wait for the green **Connected** indicator. Enter a command at the bottom and click the up arrow to send it. Use **… → Edit** to change the connection details.

## Try it on a Linux server

Run these commands one at a time, waiting for each to finish.

```sh
df -h /
cd /var/log
pwd
ls -lh | head -n 10
```

The first command checks space on the root filesystem. After you change directories, `pwd` should print `/var/log`. The final command lists the first few entries there.

| What to copy | How |
| --- | --- |
| A few lines of a command or its output | Select the text and press **⌘C** |
| The latest command and output | Press **⌘⇧C** |
| An earlier command and output | Click **Copy Both** below that pair |
| All saved exchanges for the selected server, including earlier sessions | Click **Copy Conversation** at the top |

Pressing **⌘⇧C** right after `pwd` puts the following text on the clipboard.

```text
$ pwd

/var/log
```

## Directory browsing and troubleshooting

- **View files.** Open **SFTP** after connecting. The left pane starts at your Mac’s Desktop. Click refresh on the right to list the remote working directory. To change it, run `cd` in **SSH**, then return and refresh. In v1.0.0 the panel runs `pwd; ls -la` over SSH. It supports browsing only. Uploads and downloads are unavailable.
- **Connection failed?** Try `ssh -p 2222 demo@server.example.com` in Terminal with your own details. For key authentication, add `-i` followed by your key path. Check the message, edit the profile and click **Connect** again.
- **Waiting for input?** Use Terminal for full-screen interactive programs such as `vim` and `top`. If a command blocks the session, click **Disconnect** and reconnect.

## Build from source

The app uses **Swift**, **SwiftUI** for the interface and **AppKit** for the clipboard and file picker. The Xcode project uses Swift 5 language mode and targets macOS 14. The build script calls `xcodebuild` for the Release build, runs a Swift model serialization check compiled with `swiftc`, then packages the app with `hdiutil`.

Install Xcode on your Mac and run the following in Terminal.

```sh
git clone https://github.com/xiaotudo666/tudo-copy-ssh.git
cd tudo-copy-ssh
./build.sh
open dist/tudo-copy-ssh.app
```

Each build recreates `build/` and `dist/`. The app lands in `dist/tudo-copy-ssh.app`. When disk image services are available, the script also creates `dist/tudo-copy-ssh-macos.dmg`. For development, open [TudouSSHChat.xcodeproj](TudouSSHChat.xcodeproj) in Xcode.

## Local data

The app stores its files in `~/Library/Application Support/tudo-copy-ssh/`.

| File | Contents |
| --- | --- |
| `servers.json` | Server profiles, including usernames and private key paths |
| `conversation.json` | Commands and output grouped by server |
| `passwords.json` | **Saved passwords in plain text** |

Check the full history for passwords, tokens and other sensitive details before sharing it.
