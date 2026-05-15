-- =====================================================
-- 黄精健康 App 完整数据库设计
-- 运行此脚本以创建所有必要的表和配置
-- =====================================================

-- 1. 用户资料表（profiles）
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  uid INTEGER DEFAULT 0,
  nickname TEXT,
  age INTEGER DEFAULT 25,
  gender TEXT DEFAULT '男',
  height NUMERIC DEFAULT 170,
  weight NUMERIC DEFAULT 65,
  phone TEXT,
  avatar TEXT,
  is_profile_completed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. 每日健康数据表
CREATE TABLE IF NOT EXISTS daily_health_records (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  record_date DATE NOT NULL,
  steps INTEGER DEFAULT 0,
  steps_goal INTEGER DEFAULT 10000,
  water INTEGER DEFAULT 0,
  water_goal INTEGER DEFAULT 8,
  sleep_hours NUMERIC DEFAULT 0,
  sleep_goal NUMERIC DEFAULT 8,
  heart_rate INTEGER DEFAULT 0,
  calories INTEGER DEFAULT 0,
  calories_goal INTEGER DEFAULT 2000,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, record_date)
);

-- 3. 体重记录表
CREATE TABLE IF NOT EXISTS weight_records (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  record_date DATE NOT NULL,
  weight NUMERIC NOT NULL,
  height NUMERIC,
  body_fat NUMERIC,
  bmi NUMERIC GENERATED ALWAYS AS (
    CASE WHEN height > 0 THEN weight / POWER(height / 100, 2) ELSE NULL END
  ) STORED,
  note TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, record_date)
);

-- 4. 健康目标设置表
CREATE TABLE IF NOT EXISTS health_goals (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
  steps_goal INTEGER DEFAULT 10000,
  water_goal INTEGER DEFAULT 8,
  sleep_goal NUMERIC DEFAULT 8,
  calories_goal INTEGER DEFAULT 2000,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. 体重目标设置表
CREATE TABLE IF NOT EXISTS weight_goals (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
  target_weight NUMERIC NOT NULL,
  start_weight NUMERIC,
  start_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. 好友分组表
CREATE TABLE IF NOT EXISTS friend_groups (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, name)
);

-- 7. 联系人/好友表
CREATE TABLE IF NOT EXISTS contacts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  friend_user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  avatar TEXT,
  signature TEXT,
  group_id UUID REFERENCES friend_groups(id) ON DELETE SET NULL,
  unread_count INTEGER DEFAULT 0,
  last_message TEXT,
  last_message_time TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 8. 群聊表
CREATE TABLE IF NOT EXISTS chat_groups (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  avatar TEXT,
  description TEXT,
  creator_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 9. 群组成员关联表
CREATE TABLE IF NOT EXISTS group_members (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  group_id UUID REFERENCES chat_groups(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  role TEXT DEFAULT 'member',
  joined_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(group_id, user_id)
);

-- 10. 聊天消息表
CREATE TABLE IF NOT EXISTS chat_messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  sender_id UUID REFERENCES auth.users(id) ON DELETE SET NULL NOT NULL,
  receiver_id UUID,
  group_id UUID REFERENCES chat_groups(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  message_type TEXT DEFAULT 'text',
  status TEXT DEFAULT 'sent',
  image_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 11. 朋友圈动态表
CREATE TABLE IF NOT EXISTS moments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  content TEXT NOT NULL,
  images TEXT[],
  like_count INTEGER DEFAULT 0,
  comment_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 12. 朋友圈评论表
CREATE TABLE IF NOT EXISTS moment_comments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  moment_id UUID REFERENCES moments(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 13. 朋友圈点赞表
CREATE TABLE IF NOT EXISTS moment_likes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  moment_id UUID REFERENCES moments(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(moment_id, user_id)
);

-- 14. 用户设置表
CREATE TABLE IF NOT EXISTS user_settings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
  push_enabled BOOLEAN DEFAULT TRUE,
  daily_reminder BOOLEAN DEFAULT TRUE,
  weekly_report BOOLEAN DEFAULT TRUE,
  water_reminder BOOLEAN DEFAULT FALSE,
  water_reminder_interval INTEGER DEFAULT 2,
  exercise_reminder BOOLEAN DEFAULT FALSE,
  exercise_start_time TEXT DEFAULT '08:00',
  exercise_end_time TEXT DEFAULT '22:00',
  dark_mode BOOLEAN DEFAULT FALSE,
  biometric_login BOOLEAN DEFAULT FALSE,
  share_with_family BOOLEAN DEFAULT FALSE,
  allow_deepseek_ai BOOLEAN DEFAULT TRUE,
  allow_doubao_ai BOOLEAN DEFAULT TRUE,
  allow_anonymous_stats BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 15. AI对话历史表
CREATE TABLE IF NOT EXISTS ai_conversations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  ai_type TEXT NOT NULL,
  title TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 16. AI消息表
CREATE TABLE IF NOT EXISTS ai_messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  conversation_id UUID REFERENCES ai_conversations(id) ON DELETE CASCADE NOT NULL,
  role TEXT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- 添加缺失的列（如果表已存在）
-- =====================================================

-- profiles 表额外字段
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS uid INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS avatar TEXT;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS phone TEXT;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS is_profile_completed BOOLEAN DEFAULT FALSE;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- =====================================================
-- 启用 RLS (行级安全)
-- =====================================================

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_health_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE weight_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE health_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE weight_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE friend_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE moments ENABLE ROW LEVEL SECURITY;
ALTER TABLE moment_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE moment_likes ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_messages ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- 创建访问策略
-- =====================================================

-- profiles 策略
DROP POLICY IF EXISTS "users_select_own_profile" ON profiles;
CREATE POLICY "users_select_own_profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

DROP POLICY IF EXISTS "users_update_own_profile" ON profiles;
CREATE POLICY "users_update_own_profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

DROP POLICY IF EXISTS "users_insert_own_profile" ON profiles;
CREATE POLICY "users_insert_own_profile" ON profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- daily_health_records 策略
DROP POLICY IF EXISTS "users_crud_own_health_records" ON daily_health_records;
CREATE POLICY "users_crud_own_health_records" ON daily_health_records
  FOR ALL USING (auth.uid() = user_id);

-- weight_records 策略
DROP POLICY IF EXISTS "users_crud_own_weight_records" ON weight_records;
CREATE POLICY "users_crud_own_weight_records" ON weight_records
  FOR ALL USING (auth.uid() = user_id);

-- health_goals 策略
DROP POLICY IF EXISTS "users_crud_own_health_goals" ON health_goals;
CREATE POLICY "users_crud_own_health_goals" ON health_goals
  FOR ALL USING (auth.uid() = user_id);

-- weight_goals 策略
DROP POLICY IF EXISTS "users_crud_own_weight_goals" ON weight_goals;
CREATE POLICY "users_crud_own_weight_goals" ON weight_goals
  FOR ALL USING (auth.uid() = user_id);

-- friend_groups 策略
DROP POLICY IF EXISTS "users_crud_own_friend_groups" ON friend_groups;
CREATE POLICY "users_crud_own_friend_groups" ON friend_groups
  FOR ALL USING (auth.uid() = user_id);

-- contacts 策略
DROP POLICY IF EXISTS "users_crud_own_contacts" ON contacts;
CREATE POLICY "users_crud_own_contacts" ON contacts
  FOR ALL USING (auth.uid() = user_id);

-- chat_groups 策略（群主和管理员可以更新）
DROP POLICY IF EXISTS "users_view_group_chats" ON chat_groups;
CREATE POLICY "users_view_group_chats" ON chat_groups
  FOR SELECT USING (
    id IN (SELECT group_id FROM group_members WHERE user_id = auth.uid())
  );

DROP POLICY IF EXISTS "users_create_group_chats" ON chat_groups;
CREATE POLICY "users_create_group_chats" ON chat_groups
  FOR INSERT WITH CHECK (auth.uid() = creator_id);

-- group_members 策略
DROP POLICY IF EXISTS "users_crud_own_membership" ON group_members;
CREATE POLICY "users_crud_own_membership" ON group_members
  FOR ALL USING (auth.uid() = user_id);

-- chat_messages 策略
DROP POLICY IF EXISTS "users_crud_own_messages" ON chat_messages;
CREATE POLICY "users_crud_own_messages" ON chat_messages
  FOR SELECT USING (
    sender_id = auth.uid() OR
    receiver_id = auth.uid() OR
    group_id IN (SELECT group_id FROM group_members WHERE user_id = auth.uid())
  );

DROP POLICY IF EXISTS "users_insert_own_messages" ON chat_messages;
CREATE POLICY "users_insert_own_messages" ON chat_messages
  FOR INSERT WITH CHECK (sender_id = auth.uid());

-- moments 策略
DROP POLICY IF EXISTS "users_crud_own_moments" ON moments;
CREATE POLICY "users_crud_own_moments" ON moments
  FOR ALL USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "users_view_all_moments" ON moments;
CREATE POLICY "users_view_all_moments" ON moments
  FOR SELECT USING (true);

-- moment_comments 策略
DROP POLICY IF EXISTS "users_crud_own_comments" ON moment_comments;
CREATE POLICY "users_crud_own_comments" ON moment_comments
  FOR ALL USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "users_view_moment_comments" ON moment_comments;
CREATE POLICY "users_view_moment_comments" ON moment_comments
  FOR SELECT USING (
    moment_id IN (SELECT id FROM moments WHERE user_id = auth.uid())
  );

-- moment_likes 策略
DROP POLICY IF EXISTS "users_crud_own_likes" ON moment_likes;
CREATE POLICY "users_crud_own_likes" ON moment_likes
  FOR ALL USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "users_view_moment_likes" ON moment_likes;
CREATE POLICY "users_view_moment_likes" ON moment_likes
  FOR SELECT USING (true);

-- user_settings 策略
DROP POLICY IF EXISTS "users_crud_own_settings" ON user_settings;
CREATE POLICY "users_crud_own_settings" ON user_settings
  FOR ALL USING (auth.uid() = user_id);

-- ai_conversations 策略
DROP POLICY IF EXISTS "users_crud_own_conversations" ON ai_conversations;
CREATE POLICY "users_crud_own_conversations" ON ai_conversations
  FOR ALL USING (auth.uid() = user_id);

-- ai_messages 策略
DROP POLICY IF EXISTS "users_crud_own_ai_messages" ON ai_messages;
CREATE POLICY "users_crud_own_ai_messages" ON ai_messages
  FOR ALL USING (
    conversation_id IN (SELECT id FROM ai_conversations WHERE user_id = auth.uid())
  );

-- =====================================================
-- 创建自动更新 updated_at 的函数和触发器
-- =====================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 为所有表创建触发器
DROP TRIGGER IF EXISTS update_profiles_updated_at ON profiles;
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_daily_health_records_updated_at ON daily_health_records;
CREATE TRIGGER update_daily_health_records_updated_at
  BEFORE UPDATE ON daily_health_records
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_weight_records_updated_at ON weight_records;
CREATE TRIGGER update_weight_records_updated_at
  BEFORE UPDATE ON weight_records
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_health_goals_updated_at ON health_goals;
CREATE TRIGGER update_health_goals_updated_at
  BEFORE UPDATE ON health_goals
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_weight_goals_updated_at ON weight_goals;
CREATE TRIGGER update_weight_goals_updated_at
  BEFORE UPDATE ON weight_goals
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_contacts_updated_at ON contacts;
CREATE TRIGGER update_contacts_updated_at
  BEFORE UPDATE ON contacts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_chat_groups_updated_at ON chat_groups;
CREATE TRIGGER update_chat_groups_updated_at
  BEFORE UPDATE ON chat_groups
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_moments_updated_at ON moments;
CREATE TRIGGER update_moments_updated_at
  BEFORE UPDATE ON moments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_user_settings_updated_at ON user_settings;
CREATE TRIGGER update_user_settings_updated_at
  BEFORE UPDATE ON user_settings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_ai_conversations_updated_at ON ai_conversations;
CREATE TRIGGER update_ai_conversations_updated_at
  BEFORE UPDATE ON ai_conversations
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- 创建索引以提高查询性能
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_daily_health_records_user_date ON daily_health_records(user_id, record_date);
CREATE INDEX IF NOT EXISTS idx_weight_records_user_date ON weight_records(user_id, record_date);
CREATE INDEX IF NOT EXISTS idx_contacts_user_id ON contacts(user_id);
CREATE INDEX IF NOT EXISTS idx_group_members_group_id ON group_members(group_id);
CREATE INDEX IF NOT EXISTS idx_group_members_user_id ON group_members(user_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_sender_receiver ON chat_messages(sender_id, receiver_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_group ON chat_messages(group_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_created ON chat_messages(created_at);
CREATE INDEX IF NOT EXISTS idx_moments_user_id ON moments(user_id);
CREATE INDEX IF NOT EXISTS idx_moments_created ON moments(created_at);
CREATE INDEX IF NOT EXISTS idx_moment_comments_moment_id ON moment_comments(moment_id);
CREATE INDEX IF NOT EXISTS idx_ai_messages_conversation ON ai_messages(conversation_id);

-- =====================================================
-- 创建辅助函数（用于RPC调用）
-- =====================================================

-- 点赞数增加
CREATE OR REPLACE FUNCTION increment_likes(moment_id UUID)
RETURNS VOID AS $$
BEGIN
  UPDATE moments SET like_count = like_count + 1 WHERE id = moment_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 点赞数减少
CREATE OR REPLACE FUNCTION decrement_likes(moment_id UUID)
RETURNS VOID AS $$
BEGIN
  UPDATE moments SET like_count = GREATEST(like_count - 1, 0) WHERE id = moment_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 评论数增加
CREATE OR REPLACE FUNCTION increment_comments(moment_id UUID)
RETURNS VOID AS $$
BEGIN
  UPDATE moments SET comment_count = comment_count + 1 WHERE id = moment_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 评论数减少
CREATE OR REPLACE FUNCTION decrement_comments(moment_id UUID)
RETURNS VOID AS $$
BEGIN
  UPDATE moments SET comment_count = GREATEST(comment_count - 1, 0) WHERE id = moment_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- Storage Bucket 配置
-- =====================================================

-- 创建 avatars 存储桶
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('avatars', 'avatars', true, 5242880, ARRAY['image/jpeg', 'image/png', 'image/gif', 'image/webp'])
ON CONFLICT (id) DO NOTHING;

-- Storage 访问策略
-- 注意：文件路径格式为 '用户ID/avatar.png'
DROP POLICY IF EXISTS "允许上传头像" ON storage.objects;
CREATE POLICY "允许上传头像" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

DROP POLICY IF EXISTS "允许读取头像" ON storage.objects;
CREATE POLICY "允许读取头像" ON storage.objects
  FOR SELECT USING (bucket_id = 'avatars');

DROP POLICY IF EXISTS "允许更新头像" ON storage.objects;
CREATE POLICY "允许更新头像" ON storage.objects
  FOR UPDATE USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

DROP POLICY IF EXISTS "允许删除头像" ON storage.objects;
CREATE POLICY "允许删除头像" ON storage.objects
  FOR DELETE USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

-- 创建 moments 存储桶（朋友圈图片）
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('moments', 'moments', true, 10485760, ARRAY['image/jpeg', 'image/png', 'image/gif', 'image/webp'])
ON CONFLICT (id) DO NOTHING;

-- Moments Storage 策略
DROP POLICY IF EXISTS "允许上传朋友圈图片" ON storage.objects;
CREATE POLICY "允许上传朋友圈图片" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'moments' AND auth.uid()::text = (storage.foldername(name))[1]);

DROP POLICY IF EXISTS "允许读取朋友圈图片" ON storage.objects;
CREATE POLICY "允许读取朋友圈图片" ON storage.objects
  FOR SELECT USING (bucket_id = 'moments');

DROP POLICY IF EXISTS "允许删除朋友圈图片" ON storage.objects;
CREATE POLICY "允许删除朋友圈图片" ON storage.objects
  FOR DELETE USING (bucket_id = 'moments' AND auth.uid()::text = (storage.foldername(name))[1]);

-- =====================================================
-- 验证查询
-- =====================================================

-- 查看所有表
-- SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';

-- 查看 profiles 表结构
-- SELECT column_name, data_type, column_default FROM information_schema.columns WHERE table_name = 'profiles' ORDER BY ordinal_position;

-- 查看 Storage buckets
-- SELECT * FROM storage.buckets;

-- 数据库迁移完成！
