-- Một cây tổ chức: Công ty → Chi nhánh → Bộ phận → Nhóm. Được bỏ qua cấp không dùng tới.
-- Service kiểm tra thứ tự cấp, không cho chuyển đơn vị vào chính cây con của nó, và cập nhật path.
CREATE TABLE org001_org (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_id   BIGINT UNSIGNED NULL,
  type        ENUM('company','branch','department','group') NOT NULL,
  path        VARCHAR(255) CHARACTER SET ascii NOT NULL DEFAULT '' COMMENT 'Id từ gốc: /1/3/8/',
  code        VARCHAR(50)  NOT NULL,
  name        VARCHAR(255) NOT NULL,
  sort_order  INT          NOT NULL DEFAULT 0,
  is_active   TINYINT(1)   NOT NULL DEFAULT 1,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  updated_at  DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by  BIGINT UNSIGNED NULL,
  deleted_at  DATETIME NULL,
  deleted_by  BIGINT UNSIGNED NULL,
  is_live     TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,
  row_version INT UNSIGNED NOT NULL DEFAULT 1,
  parent_key  BIGINT UNSIGNED GENERATED ALWAYS AS (IFNULL(parent_id, 0)) VIRTUAL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_code (parent_key, code, is_live),
  KEY ix_parent_id (parent_id),
  KEY ix_path (path),
  CONSTRAINT fk_org001_org_parent_id FOREIGN KEY (parent_id) REFERENCES org001_org (id),
  CONSTRAINT ck_org001_org_root CHECK ((type = 'company') = (parent_id IS NULL))
) ENGINE=InnoDB;

-- Thông tin riêng của cấp công ty.
CREATE TABLE org001_company (
  org_id     BIGINT UNSIGNED NOT NULL,
  legal_name VARCHAR(255) NOT NULL,
  tax_no     VARCHAR(30)  NULL,
  address    VARCHAR(500) NULL,
  phone      VARCHAR(50)  NULL,
  email      VARCHAR(190) NULL,
  timezone   VARCHAR(50)  NOT NULL DEFAULT 'Asia/Ho_Chi_Minh',
  currency   CHAR(3)      NOT NULL DEFAULT 'VND',
  PRIMARY KEY (org_id),
  CONSTRAINT fk_org001_company_org_id FOREIGN KEY (org_id) REFERENCES org001_org (id)
) ENGINE=InnoDB;

-- Công ty nào được dùng module nào. Module tầng core luôn dùng được, không cần dòng ở đây.
CREATE TABLE org001_company_module (
  company_id  BIGINT UNSIGNED NOT NULL,
  module_code CHAR(6)         NOT NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  PRIMARY KEY (company_id, module_code),
  KEY ix_module_code (module_code),
  CONSTRAINT fk_org001_company_module_company_id  FOREIGN KEY (company_id)  REFERENCES org001_org (id),
  CONSTRAINT fk_org001_company_module_module_code FOREIGN KEY (module_code) REFERENCES sys001_module (code)
) ENGINE=InnoDB;
