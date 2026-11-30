# claude-multi-account

Mac の Claude Desktop を **複数のアカウントで同時に** 使えるようにするパッケージです。
アイコンの色・右下のバッジ文字・名前を変えた「別アカウント用の Claude」を作り、Dock から開けるようにします。

- 非公式のツールです。Anthropic とは関係ありません。
- macOS 専用です。Claude Desktop（`/Applications/Claude.app`）が入っている必要があります。
- 参考にした記事: https://note.com/renkon40/n/na92403f2db80

## いちばん簡単な使い方（Claude にやってもらう）

1. このリポジトリを手元に置きます（GitHub の「Code」→「Download ZIP」で入手して展開するか、次のコマンドを使います）。
   ```bash
   git clone https://github.com/ini-ei/claude-multi-account.git
   ```
2. Claude Desktop の **Code** タブ（または ターミナルの Claude Code）で、このフォルダを開きます。
3. 次のように頼みます。

   > SKILL.md の手順で、別アカウント用の Claude を作って

アプリ名・色・バッジの文字を聞かれるので答えると、あとは自動で作ってくれます。

Claude Code のスキルとして入れておく場合は、このフォルダを `~/.claude/skills/claude-multi-account/` に置きます。以後は「別アカウント用の Claude を作って」だけで呼び出せます。

## 自分でやる場合

```bash
cd claude-multi-account
zsh ./install.sh Account2 --name "Claude 2" --color blue --letter 2
```

- 色: `blue` / `green` / `purple` / `pink` / `teal` / `red` / `orange`（orange は本体と同じ色）
- `~/Applications/Claude 2.app` ができます。Finder から Dock にドラッグしてください。
- アイコンの色付けには Xcode Command Line Tools が要ります（無い場合は `xcode-select --install`）。無くても作れますが、アイコンは本体と同じになります。

3つ目以降も作れます。

```bash
claude-profile-build Work --name "Claude Work" --color green --letter W
```

## 後から使うコマンド

| コマンド | すること |
|---|---|
| `claude-profile` | 作ったプロファイルの一覧 |
| `claude-profile Account2` | 起動（起動中なら前に出す） |
| `claude-profile-build Account2 --color pink` | 色などを変えて作り直す |
| `claude-profile-build --all` | 全部を手動で作り直す（本体の更新時は自動なので、普段は不要） |
| `zsh ./uninstall.sh` | アプリとスクリプトを削除（ログイン情報などのデータは残る） |

## しくみ

- `/Applications/Claude.app` を `~/Applications/<アプリ名>.app` にコピーします（本体には触りません）。
- コピーのアイコンを差し替え、別のアプリとして扱われるよう識別子を変えます。
- 起動時に必ず専用のデータフォルダ（`~/Library/Application Support/Claude-<プロファイル名>`）を使う入口を挟みます。そのため、ログイン情報は本体と完全に別になります。
- 改変したので、署名を自分の Mac 用に付け直します（Anthropic 専用の権限は外します）。
- 起動のたびに本体のバージョンを確かめ、新しくなっていればコピーを作り直してから起動します。本体が更新の途中で署名を確認できないときは、作り直しを次の起動に回します。

## 注意点

1. **ログインするときだけ、もう片方の Claude を Cmd+Q で終了しておく。** 2つ開いていると、ログインのリンクがどちらに戻るか迷うためです。
2. メールでログインした直後に「Create account」の画面が出たら、進まずに閉じてください。同じメールアドレスで別のアカウントができてしまうことがあります。
3. 初回起動時に、キーチェーンの確認（"Claude Safe Storage"）が出ます。Mac のログインパスワードを入れて「常に許可」を押してください。作り直すたびに1回出ます。
4. **Claude 本体が更新されたら、次に起動したときに自動で作り直します。** 「作り直しています」と通知が出て、数秒後に新しいバージョンで起動します。そのあと、キーチェーンの確認が1回出ます。作り直しに失敗したときは、前のバージョンのまま起動します（ログ: `~/Library/Logs/claude-profiles/`）。
5. コピーでは一部の機能（パスキーなど）が使えないことがあります。
6. 終わるときは Cmd+Q で終了します。2つの Claude に同じ作業フォルダを同時に触らせないでください。
7. 規約: Anthropic の利用規約では、アカウントの共有が禁止されています。自分のアカウントを使い分ける目的で使ってください。

## ライセンス

MIT（[LICENSE](LICENSE)）。Claude および Claude Desktop は Anthropic の製品です。このリポジトリには Claude のアプリやアイコンは含まれておらず、各自の Mac に入っている Claude Desktop から、手元でコピーとアイコンを作ります。
