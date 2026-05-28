-- Supabase Schema for 瞬言 (ShunYan)
-- Run this in the Supabase SQL Editor

-- Users table
CREATE TABLE IF NOT EXISTS users (
  uid TEXT PRIMARY KEY,
  phone_number TEXT UNIQUE NOT NULL,
  username TEXT NOT NULL,
  avatar_url TEXT,
  bio TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  last_seen TIMESTAMPTZ DEFAULT NOW()
);

-- Groups table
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

-- Group members
CREATE TABLE IF NOT EXISTS group_members (
  group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
  user_id TEXT REFERENCES users(uid),
  role TEXT DEFAULT 'member',
  joined_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (group_id, user_id)
);

-- Contacts
CREATE TABLE IF NOT EXISTS contacts (
  user_id TEXT REFERENCES users(uid),
  contact_id TEXT REFERENCES users(uid),
  alias TEXT,
  added_at TIMESTAMPTZ DEFAULT NOW(),
  status TEXT DEFAULT 'accepted',
  PRIMARY KEY (user_id, contact_id)
);

-- Friend requests
CREATE TABLE IF NOT EXISTS friend_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  from_uid TEXT REFERENCES users(uid),
  to_uid TEXT REFERENCES users(uid),
  status TEXT DEFAULT 'pending',
  message TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Status posts
CREATE TABLE IF NOT EXISTS status_posts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  author_id TEXT REFERENCES users(uid),
  text TEXT,
  image_urls TEXT[] DEFAULT '{}',
  liked_by TEXT[] DEFAULT '{}',
  comment_count INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Status comments
CREATE TABLE IF NOT EXISTS status_comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id UUID REFERENCES status_posts(id) ON DELETE CASCADE,
  author_id TEXT REFERENCES users(uid),
  text TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Messages table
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

-- Conversations table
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

-- Storage buckets (run separately in Supabase Storage UI or via SQL)
-- Create buckets: avatars, status_images, chat_images

-- Enable realtime for messages and conversations
ALTER PUBLICATION supabase_realtime ADD TABLE messages;
ALTER PUBLICATION supabase_realtime ADD TABLE conversations;

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_users_phone ON users(phone_number);
CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_groups_member_ids ON groups USING GIN (member_ids);
CREATE INDEX IF NOT EXISTS idx_contacts_user ON contacts(user_id);
CREATE INDEX IF NOT EXISTS idx_friend_requests_to_uid ON friend_requests(to_uid, status);
CREATE INDEX IF NOT EXISTS idx_status_posts_author ON status_posts(author_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_status_comments_post ON status_comments(post_id, created_at);
CREATE INDEX IF NOT EXISTS idx_messages_conversation ON messages(conversation_id, timestamp);
CREATE INDEX IF NOT EXISTS idx_conversations_user ON conversations(user_id, last_message_time DESC);
