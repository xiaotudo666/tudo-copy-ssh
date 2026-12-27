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
  <a href="./README.md">简体中文</a> · <strong>繁體中文</strong> · <a href="./README.en.md">English</a> · <a href="./README.ja.md">日本語</a>
</p>

tudo-copy-ssh 是一款使用 Swift 和 SwiftUI 開發的 macOS SSH 用戶端。每個指令都會和對應的輸出一起顯示。按 **⌘⇧C** 即可複製最新一組，貼到問題回報、筆記或 AI 對話中。

**[下載 DMG · v1.0.0](https://github.com/xiaotudo666/tudo-copy-ssh/releases/download/v1.0.0/tudo-copy-ssh-macos.dmg)** · [版本說明](https://github.com/xiaotudo666/tudo-copy-ssh/releases/tag/v1.0.0) · [X · @xiaotudo666](https://x.com/xiaotudo666)

## 這個工具適合做什麼？

假設你在查伺服器的磁碟為什麼快滿了。先執行 `df -h`，再切換到日誌目錄查看檔案大小。tudo-copy-ssh 會將每個指令和對應的輸出放在一起。你可以只複製有問題的那一組，或把整段排查過程分享給同事或 AI 助理。

應用程式透過 macOS 內建的 OpenSSH 連線。同一次連線會沿用相同的 Shell，切換目錄後，下一個指令就會在新目錄執行。複製的文字會放到系統剪貼簿，由你決定貼到哪裡。

## 安裝與首次連線

1. 下載上方的 DMG，打開後將 `tudo-copy-ssh.app` 拖到「應用程式」。安裝包適用於搭載 Apple 晶片、執行 macOS 14 或以上版本的 Mac。v1.0.0 未經 Apple 公證，macOS 可能會阻止首次啟動。
2. 預設介面為英文。在右上角選擇 **Settings → Language → 中文 → 完成** 可切換為簡體中文。以下步驟使用英文介面名稱。
3. 在 **SSH → Add Server** 新增伺服器。以 `ssh -p 2222 demo@server.example.com` 為例，請替換成自己的連線資訊。

   | 欄位 | 範例 | 說明 |
   | --- | --- | --- |
   | Name | 測試機 | 側邊欄顯示的名稱 |
   | Host / IP | `server.example.com` | 主機名稱或 IP 位址 |
   | Port | `2222` | SSH 連接埠，預設為 `22` |
   | Username | `demo` | 遠端主機的登入帳號 |

4. 選擇 **SSH Private Key → Choose…**，指定 Mac 上的私鑰檔案，例如 `id_ed25519`。若私鑰有密碼保護，請先透過 SSH 代理程式解鎖。選用 **Password** 時，密碼會以明文儲存在本機。
5. 按 **Save**，在側邊欄選取伺服器，按 **Connect**。看到綠色的 **Connected** 後，在底部輸入指令，按向上箭頭送出。可透過 **… → Edit** 修改連線資訊。

## 範例：查看磁碟空間

在 Linux 伺服器逐一執行下列指令，每次等上一個指令完成後再送出下一個。

```sh
df -h /
cd /var/log
pwd
ls -lh | head -n 10
```

第一個指令會顯示根檔案系統的可用空間。切換目錄後，`pwd` 應顯示 `/var/log`。最後一個指令會列出該目錄的前幾項。

| 想複製的內容 | 操作 |
| --- | --- |
| 指令或輸出中的幾行 | 選取文字，按 **⌘C** |
| 最新的指令與輸出 | 按 **⌘⇧C** |
| 先前的指令與輸出 | 按該組下方的 **Copy Both** |
| 目前伺服器的全部紀錄，包含先前的連線 | 按頂部的 **Copy Conversation** |

執行 `pwd` 後按 **⌘⇧C**，貼上的內容如下。

```text
$ pwd

/var/log
```

## 瀏覽目錄與常見問題

- **查看遠端檔案。** 連線後切到 **SFTP**，左側從 Mac 桌面開始瀏覽，右側按重新整理即可查看遠端工作目錄。要切換遠端目錄，回到 **SSH** 執行 `cd`，再回來重新整理。v1.0.0 透過 SSH 執行 `pwd; ls -la` 列出檔案，目前僅供瀏覽，尚未支援上傳和下載。
- **連線失敗。** 在 Mac 的「終端機」使用自己的連線資訊執行 `ssh -p 2222 demo@server.example.com`。使用私鑰時請加上 `-i` 和私鑰路徑。依照提示修正設定後按 **Connect**。
- **指令持續等待輸入。** 請在終端機使用 `vim`、`top` 等全螢幕互動程式。若連線卡住，可以按 **Disconnect** 後重新連線。

## 從原始碼建置

應用程式以 **Swift** 撰寫，使用 **SwiftUI** 建立介面，以 **AppKit** 處理剪貼簿與檔案選擇。Xcode 專案採用 Swift 5 語言模式，最低部署版本為 macOS 14。建置腳本用 `xcodebuild` 編譯 Release 版，再以 `swiftc` 編譯並執行資料模型的 JSON 讀寫測試，最後透過 `hdiutil` 製作 DMG。

安裝完整的 Xcode 後，在「終端機」執行以下指令。

```sh
git clone https://github.com/xiaotudo666/tudo-copy-ssh.git
cd tudo-copy-ssh
./build.sh
open dist/tudo-copy-ssh.app
```

每次建置會重新建立 `build/` 與 `dist/`。應用程式位於 `dist/tudo-copy-ssh.app`。磁碟映像檔服務可用時，也會產生 `dist/tudo-copy-ssh-macos.dmg`。可在 Xcode 開啟 [TudouSSHChat.xcodeproj](TudouSSHChat.xcodeproj) 查看原始碼。

## 本機資料

資料存放於 `~/Library/Application Support/tudo-copy-ssh/`。

| 檔案 | 內容 |
| --- | --- |
| `servers.json` | 伺服器名稱、位址、連接埠、使用者名稱、驗證方式與私鑰路徑 |
| `conversation.json` | 依伺服器儲存的指令與輸出 |
| `passwords.json` | **以明文儲存的登入密碼** |

分享對話前，請檢查紀錄中是否含有密碼、權杖或其他敏感資訊。
