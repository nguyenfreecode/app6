INSERT INTO mdm001_unit (code, name, decimal_places) VALUES
  ('PCS', 'Cái', 0), ('KG', 'Kilôgam', 3), ('M', 'Mét', 2);

INSERT INTO mdm001_unit_lang (unit_id, lang_code, name)
SELECT u.id, x.lang_code, x.name FROM mdm001_unit u JOIN (
  SELECT 'PCS' code, 'en' lang_code, 'Piece' name UNION ALL SELECT 'PCS', 'zh-TW', '個'
  UNION ALL SELECT 'KG', 'en', 'Kilogram' UNION ALL SELECT 'KG', 'zh-TW', '公斤'
  UNION ALL SELECT 'M', 'en', 'Metre' UNION ALL SELECT 'M', 'zh-TW', '公尺') x ON x.code = u.code;
