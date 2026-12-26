-- Mỗi công ty: 1 danh mục, và 2 sản phẩm cho mỗi bộ phận. Đủ hơn 10 dòng khi xem toàn hệ thống để thử phân trang.
INSERT INTO mdm002_category (company_id, org_id, code, name)
SELECT id, id, 'CHUNG', 'Hàng hóa chung' FROM sys002_org WHERE type = 'company';

INSERT INTO mdm002_product (company_id, org_id, category_id, unit_id, code, name, created_by)
SELECT c.id, d.id, g.id, u.id,
  CONCAT('SP', LPAD(ROW_NUMBER() OVER (PARTITION BY c.id ORDER BY d.id, n.no), 6, '0')),
  CONCAT('Sản phẩm mẫu ', n.no, ' - ', b.code, '/', d.code),
  (SELECT id FROM sys003_user WHERE login_name = IF(c.code = 'CTA' AND b.code = 'HN' AND d.code = 'KD' AND n.no = 1, 'sales.a', 'admin'))
FROM sys002_org d
JOIN sys002_org b ON b.id = d.parent_id
JOIN sys002_org c ON c.id = b.parent_id
JOIN mdm002_category g ON g.company_id = c.id
JOIN mdm001_unit u ON u.code = 'PCS'
JOIN (SELECT 1 no UNION ALL SELECT 2) n
WHERE d.type = 'department';
