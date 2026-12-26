-- Danh bạ nhóm, module và quyền. bin/migrate.php đồng bộ từ config/*.csv và module.json.
CREATE TABLE sys001_module_group (
  code       CHAR(3)      NOT NULL,
  name       VARCHAR(100) NOT NULL,
  layer      ENUM('core','shared','business','public') NOT NULL DEFAULT 'business',
  sort_order INT          NOT NULL DEFAULT 0,
  PRIMARY KEY (code)
) ENGINE=InnoDB;

CREATE TABLE sys001_module (
  code       CHAR(6)      NOT NULL,
  group_code CHAR(3)      NOT NULL,
  name       VARCHAR(100) NOT NULL,
  version    VARCHAR(20)  NULL,
  status     ENUM('planned','dev','active','retired') NOT NULL DEFAULT 'planned',
  is_enabled TINYINT(1)   NOT NULL DEFAULT 1 COMMENT 'Bật/tắt trong ứng dụng, đồng bộ không ghi đè',
  PRIMARY KEY (code),
  KEY ix_group_code (group_code),
  CONSTRAINT fk_sys001_module_group_code FOREIGN KEY (group_code) REFERENCES sys001_module_group (code),
  CONSTRAINT ck_sys001_module_code CHECK (code REGEXP '^[a-z]{3}[0-9]{3}$' AND LEFT(code, 3) = group_code)
) ENGINE=InnoDB;

CREATE TABLE sys001_permission (
  code        VARCHAR(100) NOT NULL COMMENT 'mdm002.product.edit',
  module_code CHAR(6)      NOT NULL,
  entity      VARCHAR(50)  NOT NULL,
  action      VARCHAR(30)  NOT NULL,
  is_active   TINYINT(1)   NOT NULL DEFAULT 1 COMMENT '0 khi module không còn khai báo quyền này',
  PRIMARY KEY (code),
  KEY ix_module_code (module_code),
  CONSTRAINT fk_sys001_permission_module_code FOREIGN KEY (module_code) REFERENCES sys001_module (code)
) ENGINE=InnoDB;
