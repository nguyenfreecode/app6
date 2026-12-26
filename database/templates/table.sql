-- MẪU bảng nghiệp vụ chính. Thay xxx000 và entity.
CREATE TABLE xxx000_entity (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  company_id  BIGINT UNSIGNED NOT NULL COMMENT 'Công ty sở hữu',
  org_id      BIGINT UNSIGNED NOT NULL COMMENT 'Đơn vị sở hữu, ở bất kỳ cấp nào trong công ty đó',
  code        VARCHAR(50)  NOT NULL,
  name        VARCHAR(255) NOT NULL,
  is_active   TINYINT(1)   NOT NULL DEFAULT 1,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  updated_at  DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by  BIGINT UNSIGNED NULL,
  deleted_at  DATETIME NULL,
  deleted_by  BIGINT UNSIGNED NULL,
  is_live     TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,
  row_version INT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uk_code (company_id, code, is_live),
  KEY ix_org_id (org_id),
  CONSTRAINT fk_xxx000_entity_company_id FOREIGN KEY (company_id) REFERENCES sys002_org (id),
  CONSTRAINT fk_xxx000_entity_org_id     FOREIGN KEY (org_id)     REFERENCES sys002_org (id)
) ENGINE=InnoDB;
