INSERT INTO sys004_role (code, name, access_mode) VALUES
  ('MANAGER', 'Quản lý',   'online'),
  ('STAFF',   'Nhân viên', 'lan'),
  ('VIEWER',  'Chỉ xem',   'lan');

INSERT INTO sys004_role_permission (role_id, permission_code)
SELECT r.id, p.code FROM sys004_role r JOIN sys001_permission p
WHERE p.is_active = 1 AND p.module_code LIKE 'mdm%'
  AND (r.code = 'MANAGER'
    OR (r.code = 'STAFF'  AND p.action IN ('view', 'create', 'edit'))
    OR (r.code = 'VIEWER' AND p.action = 'view'));

-- Quản lý và người xem: toàn công ty. Nhân viên: chỉ bản ghi mình tạo, trong đơn vị chính.
INSERT INTO sys004_user_role (user_id, role_id, org_id, data_scope)
SELECT u.id, r.id, uo.org_id, IF(r.code = 'STAFF', 'own', 'tree')
FROM sys003_user u
JOIN sys003_user_org uo ON uo.user_id = u.id AND uo.is_primary = 1
JOIN sys004_role r ON r.code = CASE u.login_name
  WHEN 'manager.a' THEN 'MANAGER' WHEN 'sales.a' THEN 'STAFF' WHEN 'viewer.b' THEN 'VIEWER' END;
