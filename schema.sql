-- ============================================================
--  安城市立桜井中学校 生徒会 — D1 データベース スキーマ
--  適用: npx wrangler d1 execute seitokai --remote --file=./schema.sql
-- ============================================================

-- アカウント（パスワードは SHA-256 でハッシュ化して保存）
CREATE TABLE IF NOT EXISTS accounts (
  username   TEXT PRIMARY KEY,
  pass       TEXT NOT NULL,
  created_at INTEGER NOT NULL
);

-- ログインセッション（ランダムなトークン。30 日で期限切れ）
CREATE TABLE IF NOT EXISTS sessions (
  token      TEXT PRIMARY KEY,
  username   TEXT NOT NULL,
  expires_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_sessions_user ON sessions(username);

-- フレンド（一方向。A が B を追加すると A の一覧に B が出る）
CREATE TABLE IF NOT EXISTS friends (
  owner  TEXT NOT NULL,
  friend TEXT NOT NULL,
  PRIMARY KEY (owner, friend)
);

-- チャットメッセージ
-- room の値: all / g1 / g2 / g3 / secret / dm:A:B（A<B の順で並べた名前）
CREATE TABLE IF NOT EXISTS messages (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  room       TEXT NOT NULL,
  sender     TEXT NOT NULL,
  body       TEXT NOT NULL DEFAULT '',
  image      TEXT,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_messages_room ON messages(room, id);

-- 学習AI の 1 日あたり利用回数（無料枠の枯渇防止用カウンタ）
CREATE TABLE IF NOT EXISTS ai_daily (
  day   TEXT PRIMARY KEY,
  count INTEGER NOT NULL DEFAULT 0
);
