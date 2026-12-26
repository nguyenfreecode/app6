CREATE TABLE fil001_file (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  company_id  BIGINT UNSIGNED NOT NULL COMMENT 'Công ty sở hữu',
  org_id      BIGINT UNSIGNED NOT NULL COMMENT 'Đơn vị sở hữu, ở bất kỳ cấp nào trong công ty đó',
  original_name VARCHAR(255) NOT NULL,
  storage_path  VARCHAR(255) CHARACTER SET ascii NOT NULL COMMENT 'Tên ngẫu nhiên, tính từ storage/files/',
  mime_type     VARCHAR(100) NOT NULL COMMENT 'Đọc từ nội dung thật, không tin trình duyệt',
  size_bytes    BIGINT UNSIGNED NOT NULL,
  sha256        CHAR(64) CHARACTER SET ascii NOT NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  updated_at  DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by  BIGINT UNSIGNED NULL,
  deleted_at  DATETIME NULL,
  deleted_by  BIGINT UNSIGNED NULL,
  is_live     TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,
  row_version INT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uk_storage_path (storage_path),
  KEY ix_company_id (company_id),
  KEY ix_org_id (org_id),
  KEY ix_sha256 (sha256),
  CONSTRAINT fk_fil001_file_company_id FOREIGN KEY (company_id) REFERENCES org001_org (id),
  CONSTRAINT fk_fil001_file_org_id     FOREIGN KEY (org_id)     REFERENCES org001_org (id)
) ENGINE=InnoDB;

-- Nối file với bản ghi bất kỳ. Quyền xem file theo quyền xem bản ghi đó.
CREATE TABLE fil001_link (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  file_id     BIGINT UNSIGNED NOT NULL,
  module_code CHAR(6)     NOT NULL,
  entity      VARCHAR(50) NOT NULL,
  record_id   BIGINT UNSIGNED NOT NULL,
  purpose     VARCHAR(30) NOT NULL DEFAULT 'attachment' COMMENT 'attachment, avatar, image...',
  sort_order  INT         NOT NULL DEFAULT 0,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_link (module_code, entity, record_id, purpose, file_id),
  KEY ix_file_id (file_id),
  CONSTRAINT fk_fil001_link_file_id     FOREIGN KEY (file_id)     REFERENCES fil001_file (id),
  CONSTRAINT fk_fil001_link_module_code FOREIGN KEY (module_code) REFERENCES sys001_module (code)
) ENGINE=InnoDB;
