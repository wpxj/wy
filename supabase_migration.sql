-- =====================================================
-- 黄精健康 App 数据库迁移脚本
-- 运行此脚本以修复 profiles 表结构
-- =====================================================

-- 1. 创建 profiles 表（如果不存在）
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  uid INTEGER DEFAULT 0,                    -- 用户自定义UID
  nickname TEXT,
  age INTEGER DEFAULT 25,
  gender TEXT DEFAULT '男',
  height NUMERIC DEFAULT 170,
  weight NUMERIC DEFAULT 65,
  phone TEXT,
  avatar TEXT,                              -- 头像URL
  is_profile_completed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. 添加缺少的列（如果表已存在但缺少这些列）
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS uid INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS avatar TEXT;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS phone TEXT;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS is_profile_completed BOOLEAN DEFAULT FALSE;
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- 3. 启用 RLS (行级安全)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- 4. 删除旧的策略（如果存在）
DROP POLICY IF EXISTS "用户只能查看自己的资料" ON profiles;
DROP POLICY IF EXISTS "用户只能更新自己的资料" ON profiles;
DROP POLICY IF EXISTS "用户只能插入自己的资料" ON profiles;

-- 5. 创建访问策略（用户只能访问自己的资料）
CREATE POLICY "用户只能查看自己的资料" ON profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "用户只能更新自己的资料" ON profiles
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "用户只能插入自己的资料" ON profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- 6. 创建自动更新 updated_at 的函数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 7. 删除旧触发器并创建新的
DROP TRIGGER IF EXISTS update_profiles_updated_at ON profiles;
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- 8. 创建 Storage bucket（用于头像上传）
-- 注意：此操作可能需要 Supabase 管理员权限

-- =====================================================
-- 以下是 Supabase Storage 配置（需要在 Dashboard 或 CLI 中执行）
-- =====================================================
-- 
-- 方法1: 使用 Supabase CLI
-- supabase storage createbucket avatars --public
--
-- 方法2: 在 Supabase Dashboard 中:
-- 1. 进入 Storage 页面
-- 2. 点击 "New bucket"
-- 3. 输入名称: avatars
-- 4. 勾选 "Public bucket"
-- 5. 点击 "Create bucket"
--
-- 9. 创建 Storage 访问策略
-- INSERT INTO storage.buckets (id, name, public) 
-- VALUES ('avatars', 'avatars', true)
-- ON CONFLICT (id) DO NOTHING;

-- DROP POLICY IF EXISTS "允许上传头像" ON storage.objects;
-- CREATE POLICY "允许上传头像" ON storage.objects
--   FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

-- DROP POLICY IF EXISTS "允许读取头像" ON storage.objects;
-- CREATE POLICY "允许读取头像" ON storage.objects
--   FOR SELECT USING (bucket_id = 'avatars');

-- DROP POLICY IF EXISTS "允许更新头像" ON storage.objects;
-- CREATE POLICY "允许更新头像" ON storage.objects
--   FOR UPDATE USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

-- DROP POLICY IF EXISTS "允许删除头像" ON storage.objects;
-- CREATE POLICY "允许删除头像" ON storage.objects
--   FOR DELETE USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

-- =====================================================
-- 验证查询
-- =====================================================
-- 查看 profiles 表结构
-- SELECT column_name, data_type, column_default 
-- FROM information_schema.columns 
-- WHERE table_name = 'profiles' 
-- ORDER BY ordinal_position;

-- 查看 Storage buckets
-- SELECT * FROM storage.buckets WHERE name = 'avatars';

PRINT '数据库迁移完成！';
