# 安城市立桜井中学校 生徒会 ホームページ

早稲田大学公式サイト風のデザインの生徒会サイトです。**Cloudflare Workers** の上で動き、次の機能があります。

| 機能 | 仕組み | 保存先 |
|---|---|---|
| サイト本体（お知らせ・役員・企画など） | 静的ファイル（`public/`） | — |
| 意見箱・編集モード・隠し機能 | ブラウザ内（旧版と同じ） | localStorage |
| **オープンチャット（人同士・複数人で共有）** | `worker/index.js` の API | D1 データベース |
| **学習サポート AI** | Workers AI を Worker から呼ぶ | D1（回数カウンタのみ） |

```
ブラウザ ──/api/*──▶ Cloudflare Worker ──▶ D1 (チャット・アカウント)
                           └──────────────▶ Workers AI (学習AI)
```

## ファイル構成

```
.
├─ public/               サイトの見た目（この中身がそのまま公開される）
│  ├─ index.html
│  └─ assets/            写真
├─ worker/index.js       サーバー側処理（API）
├─ schema.sql            データベースのテーブル定義
├─ wrangler.jsonc        Cloudflare の設定（モデル名・上限など）
└─ package.json
```

---

## 公開までの手順（初回のみ）

> 必要なもの：Cloudflare アカウント（無料）、パソコン、Node.js（LTS）

### 0. Node.js をインストール
<https://nodejs.org/ja> から LTS 版を入れて、ターミナル（Windows は PowerShell）で `node -v` が表示されるか確認。

### 1. 依存パッケージを入れる
```bash
npm install
```

### 2. Cloudflare にログイン
```bash
npx wrangler login
```
ブラウザが開くので「Allow」をクリック。ターミナルに `Successfully logged in.` と出れば OK。

### 3. データベース（D1）を作る
```bash
npx wrangler d1 create seitokai
```
次のような結果が出ます。
```
✅ Successfully created DB 'seitokai'
[[d1_databases]]
binding = "DB"
database_name = "seitokai"
database_id = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
```
この `database_id` の値を **`wrangler.jsonc`** の `"database_id": "0000..."` の行に貼る。

### 4. テーブルを作る
```bash
npm run db:init
```

### 5. デプロイ（公開）
```bash
npm run deploy
```
初回は「workers.dev のサブドメインを登録するか？」と聞かれたら **y**。
終わると URL が表示されます。
```
https://sakurai-seitokai.あなたのアカウント名.workers.dev
```
これがサイトの URL です。開いて `/api/health` にアクセスして `{"ok":true,...}` と出れば成功。

---

## パソコンがない人へ：iPad だけで公開する方法（GitHub 連携）

ターミナルが使えなくても、**GitHub にファイルを置いて Cloudflare につなげる**だけで公開できます。以後の更新も「GitHub でファイルを直すだけ」で済みます。

### 1. GitHub にファイルを置く
1. <https://github.com> でアカウントを作り、「**New repository**」→ Repository name を `sakurai-seitokai` →「**Create repository**」
2. 「ファイル」アプリで `sakurai-seitokai.zip` を解凍しておく
3. GitHub のリポジトリページで「**Add file → Upload files**」→「choose your files」→「ファイル」アプリで解凍したフォルダを開き、**`schema.sql` `wrangler.jsonc` `package.json` `package-lock.json` `README.md`** を選んで「**Commit changes**」
4. `public` フォルダを作る：「**Add file → Create new file**」でファイル名に `public/.gitkeep` と入力 →「Commit changes」
5. 出来た `public` フォルダを開き、「Add file → Upload files」で **`index.html`** をアップロード
6. 同じ要領で `public/assets/.gitkeep` でフォルダを作り、`public/assets` を開いて **5 枚の .jpg** をアップロード
7. `worker/.gitkeep` でフォルダを作り、`worker` を開いて **`worker/index.js`** をアップロード

### 2. データベース（D1）を作る
1. Cloudflare ダッシュボード →「**Storage & Databases**」→「**D1 SQL**」→「**Create database**」→ 名前 `seitokai` → 作成
2. 表示された「**Database ID**」をコピー
3. GitHub で `wrangler.jsonc` を開き ✎ マーク → `"database_id": "0000…"` の `0000…` を、コピーした ID に置き換えて「Commit changes」
   ※ これをしないと初回の公開が「D1 が見つからない」エラーで失敗します

### 3. テーブルを作る
1. D1 の `seitokai` を開き「**Console**」タブ
2. `schema.sql` の中身をすべて貼り付けて「**Execute**」（まとめて実行できなければ、1 文ずつ区切って実行）

### 4. GitHub とつなげて公開
1. ダッシュボード →「**Compute (Workers)**」→「**Workers & Pages**」→「**Create**」→「**Import a repository**」
2. GitHub との連携を許可し、`sakurai-seitokai` を選択
3. 設定を入れる：
   - **Worker name**：`sakurai-seitokai`（`wrangler.jsonc` の `name` と同じ）
   - **Build command**：`npm install`
   - **Deploy command**：`npx wrangler deploy`
4. 「**Save and Deploy**」→ 1〜3 分で `https://sakurai-seitokai.アカウント名.workers.dev` が完成

### 5. 更新するときは
GitHub でファイルを編集して「Commit changes」するだけ。自動で再公開されます。

> エラーに「workers.dev のサブドメイン」と出たら：「Workers & Pages」の画面でサブドメイン名（例 `sakurai-chu`）を登録してから、もう一度「Retry deployment」。

---

## いつもの更新のしかた

| やりたいこと | 操作 |
|---|---|
| 文章や写真を変える | `public/index.html` を編集 → `npm run deploy` |
| サイト上で手軽に文章を変える | 右上の「編集モード」（※ 変更は自分のブラウザにのみ保存されます） |
| AI の機種（モデル）を変える | `wrangler.jsonc` の `"AI_MODEL"` を変えて `npm run deploy` |
| 1 日の AI 利用上限を変える | `wrangler.jsonc` の `"AI_DAILY_LIMIT"`（既定 800 回/日） |

## ローカルで試す（公開前に確認）
```bash
npm run dev
```
→ <http://localhost:8787> 。チャットはローカルのデータベースで動きます。
学習 AI だけは Cloudflare への接続が必要なので、**手順 2 のログインが済んでいること**。

## データの中身を見る
```bash
# 投稿されたメッセージを見る
npx wrangler d1 execute seitokai --remote --command "SELECT id, room, sender, body, created_at FROM messages ORDER BY id DESC LIMIT 50"

# 登録されたアカウントを見る（パスワードはハッシュ化されていて読めません）
npx wrangler d1 execute seitokai --remote --command "SELECT * FROM accounts"

# 特定の投稿を削除する（例：id=12）
npx wrangler d1 execute seitokai --remote --command "DELETE FROM messages WHERE id = 12"
```
Cloudflare のダッシュボード（Storage & Databases → D1 → seitokai）から同じことができます。

---

## よくあるエラー

| 表示 | 原因と対処 |
|---|---|
| `database_id` related error / `Couldn't find a D1 DB` | `wrangler.jsonc` の `database_id` が未変更、または手順 3 の値と違う |
| AI の回答の代わりに「AI の呼び出しに失敗しました」 | `AI_MODEL` のモデル名が古い。Cloudflare ダッシュボードの「Workers AI」→「Models」で日本語対応モデルを探し、名前を貼る |
| 「本日の利用上限に達しました」 | `AI_DAILY_LIMIT` に到達。翌日で復帰（無料枠は 1 日 10,000 neurons でリセット） |
| 「質問の送信が集中しています」 | 1 分間に 10 回超。1 分待つ |
| `You must be logged in` | `npx wrangler login` をやり直す |
| チャットに「サーバーに接続できません」 | `index.html` を直接開いている（file://）。`npm run dev` か デプロイ済み URL で開く |

---

## セキュリティと運用上の注意

- **チャットの入り口（数字コードとパスワード）は画面を隠すだけの仕組み**です。ソースを見れば分かりますし、API は誰でも叩けます。本当に利用者を限定したい場合は、学校の Google / Microsoft アカウントでのログイン（Workers 側で OAuth 検証）への変更が必要です。
- パスワードは SHA-256 でハッシュ化して保存し、ログイン状態は 30 日で期限切れになるランダムトークンで管理します。
- 投稿の監理：投稿内容は D1 に残ります。教員が定期的に確認できる運用にしてください（上記「データの中身を見る」）。
- 生徒に個人情報を入れさせないよう、AI とチャットの両方に注意書きがあります。
- **意見箱と編集モードはまだブラウザ内保存のまま**です。生徒会全体で投稿を見たい場合は、Google フォームに置き換えるか、D1 に保存するよう拡張してください。

## 料金
Workers・D1・Workers AI ともに無料枠内で運用できます（クレジットカード不要）。無料枠を超えると課金ではなく「その日使えなくなる」ので、意図しない請求は発生しません。
