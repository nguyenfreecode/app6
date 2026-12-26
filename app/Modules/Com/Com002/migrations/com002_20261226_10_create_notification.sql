-- Nội dung lưu một lần, người nhận lưu riêng. Tiêu đề là khóa ngôn ngữ để mỗi người đọc theo ngôn ngữ của mình.
CREATE TABLE com002_notification (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  module_code CHAR(6)      NOT NULL,
  level       ENUM('info','success','warning','danger') NOT NULL DEFAULT 'info',
  title_key   VARCHAR(150) NOT NULL,
  params      JSON         NULL,
  url         VARCHAR(255) NULL COMMENT 'Đường dẫn trong ứng dụng, bắt đầu bằng /',
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by  BIGINT UNSIGNED NULL,
  PRIMARY KEY (id),
  KEY ix_created_at (created_at),
  KEY ix_module_code (module_code),
  CONSTRAINT fk_com002_notification_module_code FOREIGN KEY (module_code) REFERENCES sys001_module (code)
) ENGINE=InnoDB;

CREATE TABLE com002_notification_user (
  user_id         BIGINT UNSIGNED NOT NULL,
  notification_id BIGINT UNSIGNED NOT NULL,
  read_at         DATETIME NULL,
  PRIMARY KEY (user_id, notification_id),
  KEY ix_notification_id (notification_id),
  KEY ix_user_id_read_at (user_id, read_at),
  CONSTRAINT fk_com002_notification_user_user_id         FOREIGN KEY (user_id)         REFERENCES iam001_user (id),
  CONSTRAINT fk_com002_notification_user_notification_id FOREIGN KEY (notification_id) REFERENCES com002_notification (id)
) ENGINE=InnoDB;
