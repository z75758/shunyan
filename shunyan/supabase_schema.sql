-- 瞬言 (ShunYan) 数据库初始化脚本
-- 在 Supabase SQL Editor 中全部执行
-- https://supabase.com/dashboard/project/mbleosbkslrooztywidk/sql/new

-- =============================================
-- 1. 用户表（自定义认证）
-- =============================================
CREATE TABLE IF NOT EXISTS users (
  uid UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  account TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE,
  username TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  password_salt TEXT NOT NULL,
  avatar_url TEXT,
  bio TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  last_seen TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- 2. 账号计数器（用于分配8位账号）
-- =============================================
CREATE TABLE IF NOT EXISTS account_counter (
  id INT PRIMARY KEY DEFAULT 1,
  next_value INT NOT NULL DEFAULT 0
);

INSERT INTO account_counter (id, next_value)
VALUES (1, 0)
ON CONFLICT (id) DO NOTHING;

-- RPC：原子分配下一个账号
CREATE OR REPLACE FUNCTION next_account()
RETURNS json
LANGUAGE plpgsql
AS $$
DECLARE
  next_val INT;
  account_str TEXT;
BEGIN
  UPDATE account_counter SET next_value = next_value + 1 WHERE id = 1
  RETURNING next_value INTO next_val;

  IF next_val > 99999999 THEN
    RAISE EXCEPTION 'Account limit reached';
  END IF;

  account_str := LPAD(next_val::TEXT, 8, '0');
  RETURN json_build_object('account', account_str);
END;
$$;

-- =============================================
-- 3. 聊天分组
-- =============================================
CREATE TABLE IF NOT EXISTS groups (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  color_index INT NOT NULL,
  member_ids TEXT[] NOT NULL DEFAULT '{}',
  created_by TEXT REFERENCES users(uid),
  last_message TEXT,
  last_message_time TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS group_members (
  group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
  user_id TEXT REFERENCES users(uid),
  role TEXT DEFAULT 'member',
  joined_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (group_id, user_id)
);

-- =============================================
-- 4. 联系人 & 好友请求
-- =============================================
CREATE TABLE IF NOT EXISTS contacts (
  user_id TEXT REFERENCES users(uid),
  contact_id TEXT REFERENCES users(uid),
  alias TEXT,
  added_at TIMESTAMPTZ DEFAULT NOW(),
  status TEXT DEFAULT 'accepted',
  PRIMARY KEY (user_id, contact_id)
);

CREATE TABLE IF NOT EXISTS friend_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  from_uid TEXT REFERENCES users(uid),
  to_uid TEXT REFERENCES users(uid),
  status TEXT DEFAULT 'pending',
  message TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- 5. 状态/朋友圈
-- =============================================
CREATE TABLE IF NOT EXISTS status_posts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  author_id TEXT REFERENCES users(uid),
  text TEXT,
  image_urls TEXT[] DEFAULT '{}',
  liked_by TEXT[] DEFAULT '{}',
  comment_count INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS status_comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id UUID REFERENCES status_posts(id) ON DELETE CASCADE,
  author_id TEXT REFERENCES users(uid),
  text TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- 6. 消息 & 会话
-- =============================================
CREATE TABLE IF NOT EXISTS messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id TEXT NOT NULL,
  sender_id TEXT REFERENCES users(uid),
  text TEXT,
  image_url TEXT,
  type TEXT DEFAULT 'text',
  timestamp BIGINT NOT NULL,
  status TEXT DEFAULT 'sent'
);

CREATE TABLE IF NOT EXISTS conversations (
  user_id TEXT REFERENCES users(uid),
  conversation_id TEXT NOT NULL,
  group_id TEXT,
  group_name TEXT,
  other_user_name TEXT,
  other_user_avatar TEXT,
  participant_ids TEXT[] NOT NULL DEFAULT '{}',
  last_message TEXT,
  last_message_time BIGINT,
  unread_count INT DEFAULT 0,
  type TEXT NOT NULL,
  PRIMARY KEY (user_id, conversation_id)
);

-- =============================================
-- 7. 实时订阅
-- =============================================
ALTER PUBLICATION supabase_realtime ADD TABLE messages;
ALTER PUBLICATION supabase_realtime ADD TABLE conversations;
ALTER PUBLICATION supabase_realtime ADD TABLE friend_requests;
ALTER PUBLICATION supabase_realtime ADD TABLE groups;
ALTER PUBLICATION supabase_realtime ADD TABLE contacts;

-- =============================================
-- 8. 索引
-- =============================================
CREATE INDEX IF NOT EXISTS idx_users_account ON users(account);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_groups_member_ids ON groups USING GIN (member_ids);
CREATE INDEX IF NOT EXISTS idx_contacts_user ON contacts(user_id);
CREATE INDEX IF NOT EXISTS idx_friend_requests_to_uid ON friend_requests(to_uid, status);
CREATE INDEX IF NOT EXISTS idx_messages_conversation ON messages(conversation_id, timestamp);
CREATE INDEX IF NOT EXISTS idx_conversations_user ON conversations(user_id);
