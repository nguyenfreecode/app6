CREATE TABLE sys005_lang (
  code          VARCHAR(10) NOT NULL COMMENT 'vi, zh-TW, en',
  name          VARCHAR(50) NOT NULL,
  date_format   VARCHAR(20) NOT NULL COMMENT 'Định dạng của PHP date()',
  decimal_mark  CHAR(1)     NOT NULL,
  thousand_mark CHAR(1)     NOT NULL,
  is_default    TINYINT(1)  NOT NULL DEFAULT 0,
  is_active     TINYINT(1)  NOT NULL DEFAULT 1,
  sort_order    INT         NOT NULL DEFAULT 0,
  PRIMARY KEY (code)
) ENGINE=InnoDB;

INSERT INTO sys005_lang (code, name, date_format, decimal_mark, thousand_mark, is_default, sort_order) VALUES
  ('vi',    'Tiếng Việt', 'd/m/Y', ',', '.', 1, 1),
  ('zh-TW', '繁體中文',    'Y/m/d', '.', ',', 0, 2),
  ('en',    'English',    'Y-m-d', '.', ',', 0, 3);

-- Bản dịch gốc nằm trong file Lang/ của module. Bảng này chỉ chứa phần quản trị viên sửa đè.
CREATE TABLE sys005_text (
  lang_code  VARCHAR(10)  NOT NULL,
  text_key   VARCHAR(150) NOT NULL COMMENT 'mdm002.product.name',
  value      TEXT         NOT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  updated_by BIGINT UNSIGNED NULL,
  PRIMARY KEY (lang_code, text_key),
  CONSTRAINT fk_sys005_text_lang_code FOREIGN KEY (lang_code) REFERENCES sys005_lang (code)
) ENGINE=InnoDB;
