-- =====================================================
-- 创建 user_invites 表（邀请码功能）
-- 执行方式：在 Supabase Dashboard -> SQL Editor 中执行
-- =====================================================

-- 1. 创建 user_invites 表
CREATE TABLE IF NOT EXISTS user_invites (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  invite_code TEXT UNIQUE NOT NULL,
  used_by UUID[] DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. 启用 RLS
ALTER TABLE user_invites ENABLE ROW LEVEL SECURITY;

-- 3. 创建策略
DROP POLICY IF EXISTS "用户只能管理自己的邀请码" ON user_invites;
CREATE POLICY "用户只能管理自己的邀请码" ON user_invites
  FOR ALL USING (auth.uid() = user_id);

-- 4. 创建更新 updated_at 的触发器
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_user_invites_updated_at ON user_invites;
CREATE TRIGGER update_user_invites_updated_at
  BEFORE UPDATE ON user_invites
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- 5. 为 user_id 创建索引（提高查询性能）
CREATE INDEX IF NOT EXISTS idx_user_invites_user_id ON user_invites(user_id);
CREATE INDEX IF NOT EXISTS idx_user_invites_code ON user_invites(invite_code);

-- 6. 验证
SELECT 'user_invites 表创建成功!' as status;
