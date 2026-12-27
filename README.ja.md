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
  <a href="./README.md">简体中文</a> · <a href="./README.zh-Hant.md">繁體中文</a> · <a href="./README.en.md">English</a> · <strong>日本語</strong>
</p>

tudo-copy-ssh は Swift と SwiftUI で開発した macOS 用 SSH クライアントです。コマンドと出力が対になって表示されます。**⌘⇧C** で直前のコマンドと出力をまとめてコピーし、チケットやメモ、AI チャットに貼り付けられます。

**[DMG をダウンロード · v1.0.0](https://github.com/xiaotudo666/tudo-copy-ssh/releases/download/v1.0.0/tudo-copy-ssh-macos.dmg)** · [リリースノート](https://github.com/xiaotudo666/tudo-copy-ssh/releases/tag/v1.0.0) · [X · @xiaotudo666](https://x.com/xiaotudo666)

## どんなときに使う？

サーバーのディスクがいっぱいになったとき、まず `df -h` で空き容量を調べ、次にログディレクトリへ移動してファイルのサイズを確認します。tudo-copy-ssh は、実行したコマンドとその出力をセットで表示します。気になる結果だけをチケットに貼り付けたり、調査の流れをまとめて同僚や AI アシスタントに共有したりできます。

接続には macOS 標準の OpenSSH を使います。接続中は同じシェルを使うため、ディレクトリを移動すると次のコマンドも移動先で実行されます。コピーしたテキストは Mac のクリップボードに入ります。

## インストールと初回接続

1. 上の DMG をダウンロードして開き、`tudo-copy-ssh.app` を「アプリケーション」にドラッグします。配布版は macOS 14 以降の Apple シリコン搭載 Mac 用です。v1.0.0 は Apple の公証を受けていないため、初回起動時に macOS が実行をブロックすることがあります。
2. **SSH → Add Server** をクリックします。以下は `ssh -p 2222 demo@server.example.com` で接続する場合の例です。実際の接続先に合わせて入力してください。

   | 項目 | 入力例 | 説明 |
   | --- | --- | --- |
   | Name | テスト用サーバー | サイドバーに表示する名前 |
   | Host / IP | `server.example.com` | ホスト名または IP アドレス |
   | Port | `2222` | SSH のポート番号。初期値は `22` |
   | Username | `demo` | リモート側のユーザー名 |

3. **SSH Private Key → Choose…** で秘密鍵ファイル（例：`id_ed25519`）を選びます。パスフレーズ付きの鍵は、先に SSH エージェントでロックを解除してください。**Password** を選ぶと、パスワードは Mac に平文で保存されます。
4. **Save** をクリックし、左側でサーバーを選んで **Connect** をクリックします。緑色の **Connected** が表示されたら、下部にコマンドを入力し、上向きの矢印を押して送信します。設定は **… → Edit** から変更できます。

## 使用例：ディスクの空き容量を調べる

Linux サーバーで次のコマンドを 1 行ずつ実行します。結果が返ってきたら次の行を送信してください。

```sh
df -h /
cd /var/log
pwd
ls -lh | head -n 10
```

最初のコマンドでルートファイルシステムの空き容量を確認します。移動後に `pwd` を実行すると `/var/log` と表示されます。最後のコマンドでディレクトリ内の最初の数件を確認できます。

| コピーする範囲 | 操作 |
| --- | --- |
| コマンドや出力の一部 | 文字列を選択して **⌘C** |
| 直前のコマンドと出力 | **⌘⇧C** |
| 過去のコマンドと出力の組み合わせ | 該当箇所の下にある **Copy Both** をクリック |
| 選択中のサーバーの履歴全体（以前の接続分も含む） | 上部の **Copy Conversation** をクリック |

`pwd` の直後に **⌘⇧C** を押すと、次のように貼り付けられます。

```text
$ pwd

/var/log
```

## ディレクトリの閲覧とトラブル対処

- **ファイルの一覧を見る。** 接続後に **SFTP** を開きます。左側は Mac のデスクトップから始まります。右側の更新ボタンを押すとリモートの作業ディレクトリが表示されます。移動するには **SSH** で `cd` を実行し、戻って一覧を更新します。v1.0.0 では SSH 経由で `pwd; ls -la` を実行して一覧を取得します。閲覧専用で、アップロードとダウンロードには未対応です。
- **接続できない場合。** Mac の「ターミナル」で接続先を置き換えて `ssh -p 2222 demo@server.example.com` を試します。鍵認証の場合は `-i` と秘密鍵のパスを追加します。表示されたメッセージをもとに設定を確認し、再度 **Connect** をクリックします。
- **入力待ちのまま止まった場合。** `vim` や `top` などの対話型プログラムにはターミナルを使ってください。操作が続けられなくなったら **Disconnect** を押して再接続します。

## ソースからビルドする

開発言語は **Swift**、画面は **SwiftUI**、クリップボードとファイル選択には **AppKit** を使っています。Xcode プロジェクトは Swift 5 言語モードで、対象は macOS 14 以降です。ビルドスクリプトは `xcodebuild` で Release 版を作成し、`swiftc` でコンパイルしたデータモデルの JSON 読み書きテストを実行してから、`hdiutil` で DMG を作成します。

Xcode をインストールし、ターミナルで以下を実行します。

```sh
git clone https://github.com/xiaotudo666/tudo-copy-ssh.git
cd tudo-copy-ssh
./build.sh
open dist/tudo-copy-ssh.app
```

毎回 `build/` と `dist/` が再作成されます。アプリの出力先は `dist/tudo-copy-ssh.app` です。ディスクイメージサービスが利用可能な場合は `dist/tudo-copy-ssh-macos.dmg` も生成されます。Xcode で開発する場合は [TudouSSHChat.xcodeproj](TudouSSHChat.xcodeproj) を開きます。

## ローカルデータ

保存先は `~/Library/Application Support/tudo-copy-ssh/` です。

| ファイル | 内容 |
| --- | --- |
| `servers.json` | サーバー名、アドレス、ポート、ユーザー名、認証方式、秘密鍵のパス |
| `conversation.json` | サーバーごとのコマンドと出力 |
| `passwords.json` | **平文で保存されるログインパスワード** |

履歴を共有する前に、パスワードやトークンなどの機密情報が含まれていないか確認してください。
