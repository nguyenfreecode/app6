CREATE TABLE sys003_user (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  login_name    VARCHAR(50)  NOT NULL COMMENT 'Không dùng lại kể cả khi đã xóa, để log luôn chỉ đúng một người',
  employee_no   VARCHAR(50)  NULL,
  full_name     VARCHAR(150) NOT NULL,
  email         VARCHAR(190) NULL,
  phone         VARCHAR(50)  NULL,
  password_hash VARCHAR(255) NOT NULL,
  lang_code     VARCHAR(10)  NOT NULL DEFAULT 'vi',
  access_mode   ENUM('inherit','lan','online') NOT NULL DEFAULT 'inherit',
  status        ENUM('active','locked','disabled') NOT NULL DEFAULT 'active',
  locked_until  DATETIME NULL COMMENT 'Khóa tạm do nhập sai nhiều lần',
  is_super      TINYINT(1)   NOT NULL DEFAULT 0 COMMENT 'Quản trị toàn hệ thống, bỏ qua kiểm tra quyền và phạm vi',
  must_change_password TINYINT(1) NOT NULL DEFAULT 1,
  password_changed_at  DATETIME NULL,
  last_login_at DATETIME NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  updated_at  DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by  BIGINT UNSIGNED NULL,
  deleted_at  DATETIME NULL,
  deleted_by  BIGINT UNSIGNED NULL,
  is_live     TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,
  row_version INT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uk_login_name (login_name),
  UNIQUE KEY uk_employee_no (employee_no, is_live),
  UNIQUE KEY uk_email (email, is_live)
) ENGINE=InnoDB;

-- Người dùng thuộc đơn vị nào (hồ sơ). Quyền xem dữ liệu nằm ở sys004_user_role.
CREATE TABLE sys003_user_org (
  user_id    BIGINT UNSIGNED NOT NULL,
  org_id     BIGINT UNSIGNED NOT NULL,
  is_primary TINYINT(1)      NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, org_id),
  KEY ix_org_id (org_id),
  CONSTRAINT fk_sys003_user_org_user_id FOREIGN KEY (user_id) REFERENCES sys003_user (id),
  CONSTRAINT fk_sys003_user_org_org_id  FOREIGN KEY (org_id)  REFERENCES sys002_org (id)
) ENGINE=InnoDB;

-- Lưu ở database để quản trị viên xem và đăng xuất từ xa. Chỉ lưu bản băm của token.
CREATE TABLE sys003_session (
  token_hash   CHAR(64) CHARACTER SET ascii NOT NULL,
  user_id      BIGINT UNSIGNED NOT NULL,
  is_remember  TINYINT(1)   NOT NULL DEFAULT 0,
  ip           VARCHAR(45)  NOT NULL,
  user_agent   VARCHAR(255) NULL,
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_seen_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expires_at   DATETIME NOT NULL,
  PRIMARY KEY (token_hash),
  KEY ix_user_id (user_id),
  KEY ix_expires_at (expires_at),
  CONSTRAINT fk_sys003_session_user_id FOREIGN KEY (user_id) REFERENCES sys003_user (id)
) ENGINE=InnoDB;

CREATE TABLE sys003_login_his (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  user_id    BIGINT UNSIGNED NULL COMMENT 'NULL khi tên đăng nhập không tồn tại',
  login_name VARCHAR(50)  NOT NULL,
  result     ENUM('success','wrong_password','unknown_user','wrong_captcha','locked','lan_only') NOT NULL,
  ip         VARCHAR(45)  NOT NULL,
  user_agent VARCHAR(255) NULL,
  PRIMARY KEY (id),
  KEY ix_user_id_created_at (user_id, created_at),
  KEY ix_login_name_created_at (login_name, created_at),
  KEY ix_ip_created_at (ip, created_at)
) ENGINE=InnoDB;

CREATE TABLE sys003_password_reset (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id    BIGINT UNSIGNED NOT NULL,
  token_hash CHAR(64) CHARACTER SET ascii NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expires_at DATETIME NOT NULL,
  used_at    DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_token_hash (token_hash),
  KEY ix_user_id (user_id),
  CONSTRAINT fk_sys003_password_reset_user_id FOREIGN KEY (user_id) REFERENCES sys003_user (id)
) ENGINE=InnoDB;

CREATE TABLE sys003_favorite (
  user_id     BIGINT UNSIGNED NOT NULL,
  module_code CHAR(6) NOT NULL,
  sort_order  INT     NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, module_code),
  KEY ix_module_code (module_code),
  CONSTRAINT fk_sys003_favorite_user_id     FOREIGN KEY (user_id)     REFERENCES sys003_user (id),
  CONSTRAINT fk_sys003_favorite_module_code FOREIGN KEY (module_code) REFERENCES sys001_module (code)
) ENGINE=InnoDB;
