---
name: claude-multi-account
description: Mac の Claude Desktop を複数アカウントで同時に使えるようにする。アイコン（色とバッジ文字）と名前を変えた別アカウント用の Claude を作り、Dock から開けるようにする。「Claude を2アカウントで使いたい」「別アカウント用の Claude を作って」「Claude Desktop を2つ開きたい」と頼まれたときに使う。
---

# Claude Desktop を複数アカウントで使えるようにする

このフォルダ（SKILL.md がある場所）のスクリプトを使って、利用者の Mac に「別アカウント用の Claude」を作る。
作るのは、Claude 本体のコピーにアイコン・名前・専用のデータフォルダを持たせたアプリ。本体とは別のアカウントでログインでき、同時に開ける。

## 手順

### 1. 前提を確かめる（コマンドで）
- macOS であること（`uname` が Darwin）。違えば「macOS 専用です」と伝えて終わる。
- `/Applications/Claude.app` があること。無ければ Claude Desktop のインストールを頼んで終わる。
- `xcode-select -p` が成功すること。失敗したら、アイコンが本体と同じになることを伝え、色付きのアイコンが欲しければ `xcode-select --install` を利用者に実行してもらう（パスワードが要るため、あなたは実行しない）。入れ終わるのを待ってから続ける。
- `~/.local/share/claude-profiles/*.conf` がすでにあれば、作ったプロファイルがある。同じ名前を作ると設定を引き継いで作り直しになることを踏まえる。

### 2. 利用者に3つ聞く（1回の質問でまとめて。既定値を示す）
- **アプリ名**: Dock や Finder に出る名前。既定「Claude 2」。`Claude` だけや `/` は不可。
- **色**: blue / green / purple / pink / teal / red / orange（orange は本体と同じ色）。既定 blue。
- **バッジの文字**: アイコン右下に出る1〜2文字。既定はアプリ名の最後の単語の頭文字（「Claude 2」なら「2」、「Claude Work」なら「W」）。

プロファイル名（データフォルダ名に使う英数字）は、アプリ名から英数字だけを取って作る（例: 「Claude 2」→ `Account2`、「Claude Work」→ `Work`）。英数字が取れなければ `Account2`。

### 3. 作る
このフォルダで次を実行する（パスはこの SKILL.md のあるフォルダに合わせる）。

```bash
zsh ./install.sh <プロファイル名> --name "<アプリ名>" --color <色> --letter "<文字>"
```

- スクリプトは `~/.local/bin` に `claude-profile`（起動用）と `claude-profile-build`（作成用）を入れ、`~/Applications/<アプリ名>.app` を作る。
- 「起動中です」と出て止まったら、そのプロファイルの Claude を Cmd+Q で終了してもらってからやり直す。
- 「PATH に入っていません」と出たら、`~/.zshrc` に `export PATH="$HOME/.local/bin:$PATH"` を足してよいか利用者に聞き、了承を得てから足す。

### 4. 開いて見せる
- `open -R ~/Applications/"<アプリ名>".app` で Finder に表示し、Dock へドラッグすれば登録できると伝える。
- 利用者が望めば `open ~/Applications/"<アプリ名>".app` で起動する。

### 5. 必ず伝える注意点
1. **初回はログイン画面から**。ログインするときだけ、もう片方の Claude を Cmd+Q で終了しておくと確実（2つ開いているとログインのリンクがどちらに戻るか迷うため）。
2. メールでログインした直後に「Create account」（新規作成）の画面が出たら、進まずに閉じる（同じメールで別アカウントが作られてしまう事故がある）。
3. 初回起動時に「キーチェーン内の "Claude Safe Storage" を使おうとしています」と出る。ログインのパスワードを入れて「常に許可」を押す（作り直すたびに1回出る）。
4. **Claude 本体が更新されたら、次にコピーを起動したときに自動で作り直す**（「作り直しています」と通知が出て、数秒後に新しいバージョンで起動する）。そのあとキーチェーンの確認が1回出る。失敗したときは前のバージョンのまま起動し、ログは `~/Library/Logs/claude-profiles/` に残る。
5. コピーでは Anthropic 専用の権限を外して署名し直しているため、パスキーなど一部の機能が使えないことがある。
6. 終わるときはウインドウを閉じるだけでなく Cmd+Q。2つの Claude に同じ作業フォルダを同時に触らせない。

## 後から使うコマンド
- `claude-profile` … 作ったプロファイルの一覧
- `claude-profile <プロファイル名>` … 起動（起動中なら前に出す）
- `claude-profile-build <プロファイル名> --color green` … 色などを変えて作り直す
- `claude-profile-build --all` … 全部を手動で作り直す（本体の更新時は自動なので普段は不要）
- `zsh ./uninstall.sh [プロファイル名]` … アプリとスクリプトを削除（ログイン情報などのデータは残る）

## してはいけないこと
- `/Applications/Claude.app` 本体を書き換えない（コピーだけを触る）。
- 利用者のログインのパスワードやキーチェーンのダイアログに、代わりに入力しない。
- 同じデータフォルダ（`~/Library/Application Support/Claude-<プロファイル名>`）を使う Claude を2つ同時に起動しない。
