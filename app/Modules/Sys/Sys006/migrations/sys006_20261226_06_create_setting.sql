-- Tham số cấu hình sửa trong ứng dụng. Giá trị mặc định khai báo trong code của module; bảng chỉ lưu phần đã đổi.
-- Thứ tự lấy: theo công ty → toàn hệ thống → mặc định. Mật khẩu kết nối nằm ở .env, không lưu ở đây.
CREATE TABLE sys006_setting (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  company_id  BIGINT UNSIGNED NULL COMMENT 'NULL = toàn hệ thống',
  module_code CHAR(6)      NOT NULL,
  setting_key VARCHAR(100) NOT NULL,
  value       TEXT         NOT NULL,
  updated_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  updated_by  BIGINT UNSIGNED NULL,
  company_key BIGINT UNSIGNED GENERATED ALWAYS AS (IFNULL(company_id, 0)) VIRTUAL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_setting (company_key, module_code, setting_key),
  KEY ix_company_id (company_id),
  KEY ix_module_code (module_code),
  CONSTRAINT fk_sys006_setting_company_id  FOREIGN KEY (company_id)  REFERENCES sys002_org (id),
  CONSTRAINT fk_sys006_setting_module_code FOREIGN KEY (module_code) REFERENCES sys001_module (code)
) ENGINE=InnoDB;
