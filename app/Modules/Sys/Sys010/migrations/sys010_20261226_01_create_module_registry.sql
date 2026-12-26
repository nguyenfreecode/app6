-- Danh bạ nhóm và module. Dữ liệu được bin/migrate.php đồng bộ từ config/*.csv.
CREATE TABLE sys010_module_group (
  code       CHAR(3)      NOT NULL,
  name       VARCHAR(100) NOT NULL,
  layer      ENUM('core','shared','business','public') NOT NULL DEFAULT 'business',
  sort_order INT          NOT NULL DEFAULT 0,
  PRIMARY KEY (code)
) ENGINE=InnoDB;

CREATE TABLE sys010_module (
  code       CHAR(6)      NOT NULL,
  group_code CHAR(3)      NOT NULL,
  name       VARCHAR(100) NOT NULL,
  version    VARCHAR(20)  NULL,
  status     ENUM('planned','dev','active','retired') NOT NULL DEFAULT 'planned',
  is_enabled TINYINT(1)   NOT NULL DEFAULT 1 COMMENT 'Quản trị viên bật/tắt trong ứng dụng, không bị đồng bộ ghi đè',
  PRIMARY KEY (code),
  KEY ix_group_code (group_code),
  CONSTRAINT fk_sys010_module_group_code FOREIGN KEY (group_code) REFERENCES sys010_module_group (code),
  CONSTRAINT ck_sys010_module_code CHECK (code REGEXP '^[a-z]{3}[0-9]{3}$' AND LEFT(code, 3) = group_code)
) ENGINE=InnoDB;
