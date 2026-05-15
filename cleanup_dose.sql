-- 删除触发器
DROP TRIGGER IF EXISTS on_auth_user_created_medicines ON auth.users;
DROP TRIGGER IF EXISTS on_auth_user_created_dose_logs ON auth.users;

-- 删除触发器函数
DROP FUNCTION IF EXISTS handle_new_user_medicines();
DROP FUNCTION IF EXISTS handle_new_user_dose_logs();

-- 删除表
DROP TABLE IF EXISTS hj_dose_logs;
DROP TABLE IF EXISTS hj_medicines;
DROP TABLE IF EXISTS dose_logs;
