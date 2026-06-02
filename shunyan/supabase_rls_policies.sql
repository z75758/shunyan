-- 为所有表开启 RLS 并添加公开访问策略
-- 在 Supabase SQL Editor 执行

-- 允许所有操作（使用自定义认证，不走 Supabase Auth）
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON users FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE account_counter ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON account_counter FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE groups ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON groups FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE group_members ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON group_members FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON contacts FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE friend_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON friend_requests FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE status_posts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON status_posts FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE status_comments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON status_comments FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON messages FOR ALL USING (true) WITH CHECK (true);

ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable all for anon" ON conversations FOR ALL USING (true) WITH CHECK (true);
