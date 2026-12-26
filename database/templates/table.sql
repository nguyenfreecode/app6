-- MẪU bảng nghiệp vụ chính. Thay xxx000 và entity. Cần sys002_org đã tồn tại.
CREATE TABLE xxx000_entity (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  company_id    BIGINT UNSIGNED NOT NULL,
  branch_id     BIGINT UNSIGNED NULL,
  department_id BIGINT UNSIGNED NULL,
  group_id      BIGINT UNSIGNED NULL,

  code          VARCHAR(50)  NOT NULL,
  name          VARCHAR(255) NOT NULL,
  is_active     TINYINT(1)   NOT NULL DEFAULT 1,

  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by    BIGINT UNSIGNED NULL,
  updated_at    DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  updated_by    BIGINT UNSIGNED NULL,
  deleted_at    DATETIME NULL,
  deleted_by    BIGINT UNSIGNED NULL,
  is_live       TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,

  PRIMARY KEY (id),
  UNIQUE KEY uk_code (company_id, code, is_live),
  KEY ix_branch_id (branch_id),
  KEY ix_department_id (department_id),
  KEY ix_group_id (group_id),
  CONSTRAINT fk_xxx000_entity_company_id    FOREIGN KEY (company_id)    REFERENCES sys002_org (id),
  CONSTRAINT fk_xxx000_entity_branch_id     FOREIGN KEY (branch_id)     REFERENCES sys002_org (id),
  CONSTRAINT fk_xxx000_entity_department_id FOREIGN KEY (department_id) REFERENCES sys002_org (id),
  CONSTRAINT fk_xxx000_entity_group_id      FOREIGN KEY (group_id)      REFERENCES sys002_org (id)
) ENGINE=InnoDB;
