INSERT INTO sys009_rule (code, name, pattern, reset_period) VALUES
  ('mdm002.product', 'Mã sản phẩm', 'SP{SEQ:6}', 'none');

-- Dữ liệu mẫu mdm002 đã dùng SP000001 đến SP000008 ở mỗi công ty.
INSERT INTO sys009_counter (rule_id, org_id, period, last_no)
SELECT r.id, c.id, '', 8 FROM sys009_rule r JOIN sys002_org c ON c.type = 'company' WHERE r.code = 'mdm002.product';
