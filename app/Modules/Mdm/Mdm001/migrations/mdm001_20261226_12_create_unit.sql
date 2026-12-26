-- Đơn vị tính dùng chung mọi công ty nên không có cột phạm vi.
CREATE TABLE mdm001_unit (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code          VARCHAR(20)  NOT NULL,
  name          VARCHAR(100) NOT NULL,
  decimal_places TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Số lẻ cho phép khi nhập số lượng',
  is_active     TINYINT(1)   NOT NULL DEFAULT 1,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  updated_at  DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by  BIGINT UNSIGNED NULL,
  deleted_at  DATETIME NULL,
  deleted_by  BIGINT UNSIGNED NULL,
  is_live     TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,
  row_version INT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uk_code (code, is_live)
) ENGINE=InnoDB;

CREATE TABLE mdm001_unit_lang (
  unit_id   BIGINT UNSIGNED NOT NULL,
  lang_code VARCHAR(10)  NOT NULL,
  name      VARCHAR(100) NOT NULL,
  PRIMARY KEY (unit_id, lang_code),
  KEY ix_lang_code (lang_code),
  CONSTRAINT fk_mdm001_unit_lang_unit_id   FOREIGN KEY (unit_id)   REFERENCES mdm001_unit (id),
  CONSTRAINT fk_mdm001_unit_lang_lang_code FOREIGN KEY (lang_code) REFERENCES sys003_lang (code)
) ENGINE=InnoDB;
