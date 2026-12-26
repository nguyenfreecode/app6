-- Vai trò = được LÀM GÌ. Gán vai trò (sys004_user_role) = làm Ở ĐÂU.
CREATE TABLE sys004_role (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  company_id  BIGINT UNSIGNED NULL COMMENT 'NULL = vai trò dùng chung mọi công ty',
  code        VARCHAR(50)  NOT NULL,
  name        VARCHAR(150) NOT NULL,
  description VARCHAR(500) NULL,
  access_mode ENUM('lan','online') NOT NULL DEFAULT 'lan',
  is_active   TINYINT(1)   NOT NULL DEFAULT 1,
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
  CONSTRAINT fk_sys004_role_company_id FOREIGN KEY (company_id) REFERENCES sys002_org (id)
) ENGINE=InnoDB;

CREATE TABLE sys004_role_permission (
  role_id         BIGINT UNSIGNED NOT NULL,
  permission_code VARCHAR(100)    NOT NULL,
  PRIMARY KEY (role_id, permission_code),
  KEY ix_permission_code (permission_code),
  CONSTRAINT fk_sys004_role_permission_role_id         FOREIGN KEY (role_id)         REFERENCES sys004_role (id),
  CONSTRAINT fk_sys004_role_permission_permission_code FOREIGN KEY (permission_code) REFERENCES sys001_permission (code)
) ENGINE=InnoDB;

CREATE TABLE sys004_user_role (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id    BIGINT UNSIGNED NOT NULL,
  role_id    BIGINT UNSIGNED NOT NULL,
  org_id     BIGINT UNSIGNED NOT NULL COMMENT 'Đơn vị áp dụng, ở bất kỳ cấp nào',
  data_scope ENUM('own','unit','tree') NOT NULL DEFAULT 'tree' COMMENT 'own: chỉ bản ghi mình tạo trong đơn vị và cấp dưới; unit: đúng đơn vị; tree: đơn vị và cấp dưới',
  valid_from DATE NULL,
  valid_to   DATE NULL COMMENT 'Tính cả ngày này',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by BIGINT UNSIGNED NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_user_role_org (user_id, role_id, org_id),
  KEY ix_role_id (role_id),
  KEY ix_org_id (org_id),
  CONSTRAINT fk_sys004_user_role_user_id FOREIGN KEY (user_id) REFERENCES sys003_user (id),
  CONSTRAINT fk_sys004_user_role_role_id FOREIGN KEY (role_id) REFERENCES sys004_role (id),
  CONSTRAINT fk_sys004_user_role_org_id  FOREIGN KEY (org_id)  REFERENCES sys002_org (id)
) ENGINE=InnoDB;
