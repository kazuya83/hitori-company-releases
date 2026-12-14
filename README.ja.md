[English](README.md) | 日本語

# ひとりカンパニー

<p align="center"><img src="img/icon-384.png" width="160" height="160" alt="ひとりカンパニーのアイコン。前に黄色い人が1人、後ろにミント色の人が3人いる"></p>

ひとりカンパニーは、AI エージェント社員のチームを、あなたのパソコン（Mac・Windows）に置くアプリです。
オフィスの画面で、社員がそれぞれの席で働くようすと、いま何をしているかが見えます。
どんな社員を入れるか迷ったら、人事役の AI に相談すると、今のチームに合う候補（役割・いつも守ること・使うエージェント）を出してくれます。
マネージャー役の AI が仕事を割り振り、あなたは目標を出して、計画を承認し、できたものを確かめます。

<p align="center"><img src="img/office.png" width="800" alt="ひとりカンパニーのオフィスの画面。木の床のオフィスに部署ごとの島があり、AI 社員が名前の札を付けて席に座っている。1人の頭の上の吹き出しに、いましている作業が短く出ている。右下には休憩スペースがある。上には在籍の人数・作業中の人数・未着手のタスクの数と、動いているプロジェクトが並んでいる"></p>
<p align="center"><img src="img/hr.png" width="800" alt="人事・採用の画面。相談する人事役の AI 社員と相談の入力欄の下に、前に相談した文と、AI 社員の候補3人のカードが並んでいる。カードには顔写真・名前・役割・使うエージェント・すすめる理由が出ていて、「いつも守ること」は開いて見る形になっている。3人とも「採用しました」になっている"></p>

最初から入っている顔写真は AI で作った実在しない人物です。

紹介ページ: https://kazuya83.github.io/hitori-company-releases/

## 動かすのに必要なもの

- macOS が動く Mac（Apple シリコン・Intel のどちらも、それぞれ用の .dmg があります）、または Windows 10・11（64 ビット）のパソコン（v0.1.1 から。セットアップの .exe があります）
- **使う AI エージェント**: Claude Code（最初の設定）・Codex CLI・Gemini CLI・Cursor CLI から、社員ごとに選べます。Claude Code 以外は、設定の「エージェント」で使うにすると選べます。どれもこのアプリには入っていないので、ご自身で入れてください。AI の利用料は別で、お使いの AI サービスの API キーなどで使った分だけかかります。このアプリからの請求はありません。
- **git**（Windows では [Git for Windows](https://gitforwindows.org/)。Claude Code も使います）
- **GitHub CLI（gh）**（`gh auth login` でサインインしておいてください）

> Claude Code は Anthropic、Codex CLI は OpenAI、Gemini CLI は Google、Cursor CLI は Anysphere（Cursor）の製品です。ひとりカンパニーは個人が作ったアプリで、この4社のどれとも関係ありません。

## インストール

今の版（v0.1.1）では、作業フォルダの名前は `~/AgentOffice`、実行ファイルの名前は `agent-office` のままです（次の版で直します）。

### Mac: おすすめはターミナルから入れる（install.sh）

```bash
curl -fsSL https://raw.githubusercontent.com/kazuya83/hitori-company-releases/main/install.sh | bash
```

お使いの Mac（Apple シリコンか Intel か）に合う最新の版をダウンロードして、「アプリケーション」フォルダに入れます。
このアプリは Apple の署名・公証を受けていないため、install.sh はダウンロードしたときに付く印（`com.apple.quarantine`）を外してから入れます。

- 新しい版に入れ直すときは、同じコマンドをもう一度実行します。アプリが開いていたら、いったん終了してから入れ直し、もう一度開きます。
- 版を指定して入れるとき:

  ```bash
  curl -fsSL https://raw.githubusercontent.com/kazuya83/hitori-company-releases/main/install.sh | bash -s -- --version 0.1.1
  ```

### Mac: .dmg をダウンロードして手で入れる

1. [Releases](https://github.com/kazuya83/hitori-company-releases/releases/latest) から、お使いの Mac に合う .dmg をダウンロードします。
   - Apple シリコン（M1 以降）: `hitori-company-<版>-mac-arm64.dmg`
   - Intel: `hitori-company-<版>-mac-x64.dmg`
2. .dmg を開き、中のアプリを「アプリケーション」フォルダに入れます。

ダウンロードした .dmg が正しいかは、同じ Release にある `SHA256SUMS.txt` で確かめられます（.dmg と同じフォルダに置いて、ターミナルで実行します）。

```bash
cd ~/Downloads
shasum -a 256 -c SHA256SUMS.txt --ignore-missing
```

ダウンロードした .dmg の行に `OK` と出れば正しいファイルです。

#### はじめて開くとき（.dmg から入れた場合）

このアプリは、個人が無料で配っているもので、Apple の署名・公証を受けていません。そのため、はじめて開くときに macOS の警告が出て、アプリが開かずに止まります。開くかどうかは、ご自身で判断してください。

macOS 15 以降では、次の手順で開けます。

1. アプリを開こうとします（警告が出て止まります）。
2. アップルメニュー ＞「システム設定」＞「プライバシーとセキュリティ」を開き、下の「セキュリティ」の所にある **「このまま開く」** を押します（このボタンは、開こうとしてから約1時間だけ表示されます）。
3. ログインパスワードを入れて「OK」を押します。
4. もう一度出る確認で「開く」を押します。

1回開けば、次からはふつうに開けます。
macOS 15 以降では、右クリック（Control-クリック）の「開く」では開けません。

macOS 14 では、Finder でアプリを右クリック（Control-クリック）して「開く」を選び、もう一度出る確認で「開く」を押します。1回開けば、次からはふつうに開けます。

Apple の説明:
- [開発元が不明な Mac アプリを開く](https://support.apple.com/ja-jp/guide/mac-help/mh40616/mac)
- [Mac でアプリを安全に開く](https://support.apple.com/ja-jp/102445)
- [開発元が不明な Mac アプリを開く（macOS 14）](https://support.apple.com/ja-jp/guide/mac-help/mh40616/14.0/mac/14.0)

### Windows: セットアップの .exe で入れる

1. [Releases](https://github.com/kazuya83/hitori-company-releases/releases/latest) から `hitori-company-<版>-windows-x64-setup.exe` をダウンロードします。
2. ダウンロードした .exe を開きます。「Windows によって PC が保護されました」と出たら、**「詳細情報」**を押してから**「実行」**を押します（個人が無料で配っているもので、署名を受けていないために出ます。実行するかは、ご自身で判断してください）。
3. セットアップの案内に沿って進めます。入れ終わると、スタートメニューから「ひとりカンパニー」を開けます。

ダウンロードした .exe が正しいかは、同じ Release にある `SHA256SUMS.txt` の値と、PowerShell で `Get-FileHash .\hitori-company-<版>-windows-x64-setup.exe` を実行して出る値が同じかで確かめられます。
install.sh は Mac 用で、Windows では使いません。

## アンインストール

### Mac

```bash
curl -fsSL https://raw.githubusercontent.com/kazuya83/hitori-company-releases/main/install.sh | bash -s -- --uninstall
```

「アプリケーション」フォルダからアプリを消します。手で消すときは、アプリをゴミ箱に入れてください。

アプリのデータ（AI 社員・部署などの設定）は消しません。いらなくなったら、次のフォルダをご自身で消してください。

```
~/Library/Application Support/io.github.kazuya83.hitoricompany
```

### Windows

「設定」＞「アプリ」＞「インストールされているアプリ」で「ひとりカンパニー」の「…」から「アンインストール」を選びます。

アプリのデータは消しません。いらなくなったら、`%APPDATA%\io.github.kazuya83.hitoricompany` をご自身で消してください。

## 料金

無料です。購入や月額料金はありません。すべての機能を使えます。
（AI の利用料は別です。「動かすのに必要なもの」をご覧ください。）

## ソースコードについて

ソースコードは [https://github.com/kazuya83/hitori-company](https://github.com/kazuya83/hitori-company) にあります。ライセンスは、見るのは自由だが、改変・再配布はできない独自のライセンスです（ソースのリポジトリの LICENSE をご覧ください）。このリポジトリは、アプリと install.sh を配るための場所で、このリポジトリの LICENSE は配っているアプリと install.sh の条件です。

## 問い合わせ先

不具合の報告やご意見は、作者の X（[https://x.com/himatsukuri_kob](https://x.com/himatsukuri_kob)）へお寄せください。
