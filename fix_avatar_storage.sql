-- =====================================================
-- 修复头像 Storage RLS 策略
-- 执行方式：在 Supabase Dashboard -> SQL Editor 中执行
-- =====================================================

-- 1. 删除旧的 avatars 存储策略
DROP POLICY IF EXISTS "允许上传头像" ON storage.objects;
DROP POLICY IF EXISTS "允许读取头像" ON storage.objects;
DROP POLICY IF EXISTS "允许更新头像" ON storage.objects;
DROP POLICY IF EXISTS "允许删除头像" ON storage.objects;

-- 2. 创建新的访问策略（基于文件夹名匹配用户ID）
-- 文件路径格式：用户UUID/avatar.png

-- 允许上传头像（用户只能上传到自己的文件夹）
CREATE POLICY "允许上传头像" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'avatars' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- 允许读取头像（所有人可读）
CREATE POLICY "允许读取头像" ON storage.objects
  FOR SELECT USING (bucket_id = 'avatars');

-- 允许更新头像（用户只能更新自己的文件）
CREATE POLICY "允许更新头像" ON storage.objects
  FOR UPDATE USING (
    bucket_id = 'avatars' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- 允许删除头像（用户只能删除自己的文件）
CREATE POLICY "允许删除头像" ON storage.objects
  FOR DELETE USING (
    bucket_id = 'avatars' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- 3. 验证策略创建成功
SELECT schemaname, policyname, cmd, qual FROM pg_policies WHERE tablename = 'objects' AND policyname LIKE '%头像%';
