-- Dải IP. Chính sách mật khẩu, khóa tạm, thời hạn phiên nằm ở sys002_setting.
CREATE TABLE iam003_ip_range (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  type       ENUM('lan','proxy','block') NOT NULL COMMENT 'proxy: máy được tin X-Forwarded-For',
  cidr       VARCHAR(43) CHARACTER SET ascii NOT NULL COMMENT '192.168.1.0/24 hoặc IPv6',
  name       VARCHAR(150) NOT NULL,
  is_active  TINYINT(1)   NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by BIGINT UNSIGNED NULL,
  updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by BIGINT UNSIGNED NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_type_cidr (type, cidr)
) ENGINE=InnoDB;

-- Cần có sẵn để không bị khóa ngoài sau khi cài đặt.
INSERT INTO iam003_ip_range (type, cidr, name) VALUES
  ('lan', '127.0.0.0/8',    'Máy chủ'),
  ('lan', '::1/128',        'Máy chủ (IPv6)'),
  ('lan', '10.0.0.0/8',     'Mạng nội bộ'),
  ('lan', '172.16.0.0/12',  'Mạng nội bộ'),
  ('lan', '192.168.0.0/16', 'Mạng nội bộ');
