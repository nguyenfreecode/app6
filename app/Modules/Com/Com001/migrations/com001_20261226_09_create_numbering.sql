CREATE TABLE com001_rule (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  company_id   BIGINT UNSIGNED NULL COMMENT 'NULL = quy tắc mặc định cho mọi công ty',
  code         VARCHAR(100) NOT NULL COMMENT 'Loại chứng từ: mdm002.product',
  name         VARCHAR(150) NOT NULL,
  pattern      VARCHAR(100) NOT NULL COMMENT 'PO-{ORG}-{YYYY}{MM}-{SEQ:5}',
  reset_period ENUM('none','year','month','day') NOT NULL DEFAULT 'none',
  count_by     ENUM('company','org') NOT NULL DEFAULT 'company' COMMENT 'Đếm riêng theo công ty hay theo đơn vị',
  is_active    TINYINT(1) NOT NULL DEFAULT 1,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  updated_at  DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by  BIGINT UNSIGNED NULL,
  deleted_at  DATETIME NULL,
  deleted_by  BIGINT UNSIGNED NULL,
  is_live     TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,
  row_version INT UNSIGNED NOT NULL DEFAULT 1,
  company_key BIGINT UNSIGNED GENERATED ALWAYS AS (IFNULL(company_id, 0)) VIRTUAL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_code (company_key, code, is_live),
  KEY ix_company_id (company_id),
  CONSTRAINT fk_com001_rule_company_id FOREIGN KEY (company_id) REFERENCES org001_org (id)
) ENGINE=InnoDB;

-- Tăng số trong cùng transaction với chứng từ:
-- INSERT ... VALUES (..., 1) ON DUPLICATE KEY UPDATE last_no = last_no + 1, rồi đọc lại last_no.
CREATE TABLE com001_counter (
  rule_id BIGINT UNSIGNED NOT NULL,
  org_id  BIGINT UNSIGNED NOT NULL COMMENT 'Công ty hoặc đơn vị, theo count_by',
  period  VARCHAR(8) CHARACTER SET ascii NOT NULL DEFAULT '' COMMENT '2026, 202612, 20261226 hoặc rỗng',
  last_no BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (rule_id, org_id, period),
  KEY ix_org_id (org_id),
  CONSTRAINT fk_com001_counter_rule_id FOREIGN KEY (rule_id) REFERENCES com001_rule (id),
  CONSTRAINT fk_com001_counter_org_id  FOREIGN KEY (org_id)  REFERENCES org001_org (id)
) ENGINE=InnoDB;
