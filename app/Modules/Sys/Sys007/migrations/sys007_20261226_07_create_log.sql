-- Nhật ký không có khóa ngoại để luôn ghi được và giữ nguyên khi dữ liệu gốc thay đổi.
CREATE TABLE sys007_operation_log (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  created_at  DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  request_id  CHAR(32) CHARACTER SET ascii NOT NULL COMMENT 'Nối các dòng nhật ký của cùng một thao tác',
  user_id     BIGINT UNSIGNED NULL,
  company_id  BIGINT UNSIGNED NULL,
  permission_code VARCHAR(100) NOT NULL COMMENT 'mdm002.product.edit',
  record_id   BIGINT UNSIGNED NULL,
  result      ENUM('success','denied','error') NOT NULL DEFAULT 'success',
  message     VARCHAR(500) NULL,
  ip          VARCHAR(45)  NULL,
  PRIMARY KEY (id),
  KEY ix_created_at (created_at),
  KEY ix_user_id_created_at (user_id, created_at),
  KEY ix_company_id_created_at (company_id, created_at),
  KEY ix_request_id (request_id)
) ENGINE=InnoDB;

CREATE TABLE sys007_data_log (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  created_at  DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  request_id  CHAR(32) CHARACTER SET ascii NOT NULL,
  user_id     BIGINT UNSIGNED NULL,
  company_id  BIGINT UNSIGNED NULL,
  table_name  VARCHAR(64) NOT NULL,
  record_id   BIGINT UNSIGNED NOT NULL,
  action      ENUM('insert','update','delete','restore') NOT NULL,
  changes     JSON NOT NULL COMMENT '{"name": ["cũ", "mới"]}. Không ghi mật khẩu, token',
  PRIMARY KEY (id),
  KEY ix_record (table_name, record_id, id),
  KEY ix_created_at (created_at),
  KEY ix_user_id_created_at (user_id, created_at),
  KEY ix_request_id (request_id)
) ENGINE=InnoDB;

CREATE TRIGGER tr_sys007_operation_log_update BEFORE UPDATE ON sys007_operation_log FOR EACH ROW
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được sửa nhật ký';

CREATE TRIGGER tr_sys007_operation_log_delete BEFORE DELETE ON sys007_operation_log FOR EACH ROW
  IF OLD.created_at > NOW() - INTERVAL 90 DAY THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được xóa nhật ký dưới 90 ngày';
  END IF;

CREATE TRIGGER tr_sys007_data_log_update BEFORE UPDATE ON sys007_data_log FOR EACH ROW
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được sửa nhật ký';

CREATE TRIGGER tr_sys007_data_log_delete BEFORE DELETE ON sys007_data_log FOR EACH ROW
  IF OLD.created_at > NOW() - INTERVAL 90 DAY THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được xóa nhật ký dưới 90 ngày';
  END IF;
