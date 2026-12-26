-- Mật khẩu của mọi tài khoản mẫu: App6@2026. Chỉ dùng khi phát triển.
SET @password = '$2y$10$sM/lKddeBp4u1mxak5Zf7OS7iX1j8B8CqQmtAm0L8Fe0VBK66/48K';
INSERT INTO iam001_user (login_name, employee_no, full_name, password_hash, access_mode, is_super, must_change_password) VALUES
  ('admin',     'E0001', 'Quản trị hệ thống',        @password, 'lan',     1, 0),
  ('manager.a', 'E0002', 'Quản lý Công ty A',        @password, 'inherit', 0, 0),
  ('sales.a',   'E0003', 'Kinh doanh Hà Nội, Cty A', @password, 'inherit', 0, 0),
  ('viewer.b',  'E0004', 'Người xem Công ty B',      @password, 'inherit', 0, 0);

INSERT INTO iam001_user_org (user_id, org_id, is_primary)
SELECT id, (SELECT id FROM org001_org WHERE type = 'company' AND code = IF(login_name = 'viewer.b', 'CTB', 'CTA')), 1
FROM iam001_user WHERE login_name IN ('admin', 'manager.a', 'viewer.b');

INSERT INTO iam001_user_org (user_id, org_id, is_primary)
SELECT u.id, d.id, 1
FROM iam001_user u, org001_org c
JOIN org001_org b ON b.parent_id = c.id AND b.code = 'HN'
JOIN org001_org d ON d.parent_id = b.id AND d.code = 'KD'
WHERE u.login_name = 'sales.a' AND c.code = 'CTA' AND c.type = 'company';
