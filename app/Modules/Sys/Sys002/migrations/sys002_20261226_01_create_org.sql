-- Cơ cấu tổ chức trong một bảng cha-con: Công ty → Chi nhánh → Bộ phận → Nhóm.
-- Thứ tự cấp (cha của chi nhánh phải là công ty...) do service kiểm tra.
CREATE TABLE sys002_org (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_id  BIGINT UNSIGNED NULL,
  type       ENUM('company','branch','department','group') NOT NULL,
  path       VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'Đường dẫn id từ gốc, ví dụ /1/3/8/. Lọc cả nhánh bằng path LIKE',
  code       VARCHAR(50)  NOT NULL,
  name       VARCHAR(255) NOT NULL,
  sort_order INT          NOT NULL DEFAULT 0,
  is_active  TINYINT(1)   NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by BIGINT UNSIGNED NULL,
  updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by BIGINT UNSIGNED NULL,
  deleted_at DATETIME NULL,
  deleted_by BIGINT UNSIGNED NULL,
  is_live    TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,
  parent_key BIGINT UNSIGNED GENERATED ALWAYS AS (IFNULL(parent_id, 0)) VIRTUAL COMMENT 'Để mã công ty cũng không được trùng',
  PRIMARY KEY (id),
  UNIQUE KEY uk_code (parent_key, code, is_live),
  KEY ix_parent_id (parent_id),
  KEY ix_path (path),
  CONSTRAINT fk_sys002_org_parent_id FOREIGN KEY (parent_id) REFERENCES sys002_org (id),
  CONSTRAINT ck_sys002_org_root CHECK ((type = 'company') = (parent_id IS NULL))
) ENGINE=InnoDB;
