-- Hai công ty mẫu, đủ bốn cấp, để thử phạm vi dữ liệu.
INSERT INTO sys002_org (type, code, name, sort_order) VALUES
  ('company', 'CTA', 'Công ty Mẫu A', 1),
  ('company', 'CTB', 'Công ty Mẫu B', 2);

INSERT INTO sys002_org (parent_id, type, code, name, sort_order)
SELECT c.id, 'branch', x.code, x.name, x.sort_order
FROM sys002_org c
JOIN (SELECT 'HN' code, 'Chi nhánh Hà Nội' name, 1 sort_order
      UNION ALL SELECT 'HCM', 'Chi nhánh TP. Hồ Chí Minh', 2) x
WHERE c.type = 'company';

INSERT INTO sys002_org (parent_id, type, code, name, sort_order)
SELECT b.id, 'department', x.code, x.name, x.sort_order
FROM sys002_org b
JOIN (SELECT 'NS' code, 'Bộ phận Nhân sự' name, 1 sort_order
      UNION ALL SELECT 'KD', 'Bộ phận Kinh doanh', 2) x
WHERE b.type = 'branch';

INSERT INTO sys002_org (parent_id, type, code, name, sort_order)
SELECT d.id, 'group', x.code, x.name, x.sort_order
FROM sys002_org d
JOIN (SELECT 'N1' code, 'Nhóm 1' name, 1 sort_order
      UNION ALL SELECT 'N2', 'Nhóm 2', 2) x
WHERE d.type = 'department';

UPDATE sys002_org SET path = CONCAT('/', id, '/') WHERE type = 'company';
UPDATE sys002_org c JOIN sys002_org p ON p.id = c.parent_id SET c.path = CONCAT(p.path, c.id, '/') WHERE c.type = 'branch';
UPDATE sys002_org c JOIN sys002_org p ON p.id = c.parent_id SET c.path = CONCAT(p.path, c.id, '/') WHERE c.type = 'department';
UPDATE sys002_org c JOIN sys002_org p ON p.id = c.parent_id SET c.path = CONCAT(p.path, c.id, '/') WHERE c.type = 'group';
