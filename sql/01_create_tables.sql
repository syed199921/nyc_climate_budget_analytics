-- ============================================================================
-- NYC Climate Budgeting: create the database and the nine tables (ERD version 3)
-- NBS-7170A, Assignment 3. Run in phpMyAdmin (XAMPP): SQL tab, paste, Go.
-- Works on MySQL 8 and on MariaDB (the database XAMPP installs).
-- Running it again rebuilds the tables from scratch (it drops them first).
-- ============================================================================

CREATE DATABASE IF NOT EXISTS nyc_climate_budget
    CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE nyc_climate_budget;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS fiscal_year_amount, plan_item, budget_line_title, project_description,
                     asset_category, rating, budget_line, project, plan;
SET FOREIGN_KEY_CHECKS = 1;

-- Lookup and parent tables -----------------------------------------------------

CREATE TABLE plan (
    plan_id           INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    plan_name         VARCHAR(60)   NOT NULL,          -- e.g. Fiscal Year 2025 Executive Budget
    published_date    DATE          NOT NULL,
    first_fiscal_year SMALLINT      NOT NULL,
    last_fiscal_year  SMALLINT      NOT NULL,
    PRIMARY KEY (plan_id),
    UNIQUE KEY uq_plan_name (plan_name),
    CHECK (last_fiscal_year >= first_fiscal_year)
) ENGINE = InnoDB;

CREATE TABLE asset_category (
    asset_category_id INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    category_name     VARCHAR(50)   NOT NULL,          -- includes the label "Not recorded"
    PRIMARY KEY (asset_category_id),
    UNIQUE KEY uq_category_name (category_name)
) ENGINE = InnoDB;

CREATE TABLE rating (
    rating_id    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    rating_label VARCHAR(50)   NOT NULL,               -- the nine labels in the data
    rating_group ENUM('Aligned', 'Not aligned', 'Pending', 'Other') NOT NULL,
    PRIMARY KEY (rating_id),
    UNIQUE KEY uq_rating_label (rating_label)
) ENGINE = InnoDB;

-- The codes are case sensitive (utf8mb4_bin) so that two codes are never merged by mistake
CREATE TABLE budget_line (
    budget_line_id VARCHAR(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,   -- the code; includes "Not recorded"
    PRIMARY KEY (budget_line_id)
) ENGINE = InnoDB;

CREATE TABLE project (
    project_id VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,       -- the project code
    PRIMARY KEY (project_id)
) ENGINE = InnoDB;

-- History tables: one row per wording and plan ---------------------------------
-- The wording is case sensitive (utf8mb4_bin): some wordings differ only by capital letters,
-- and a case-insensitive unique key would reject the second one.

CREATE TABLE budget_line_title (
    budget_line_title_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    budget_line_id       VARCHAR(10)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    plan_id              INT UNSIGNED NOT NULL,
    title                VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (budget_line_title_id),
    UNIQUE KEY uq_title (budget_line_id, plan_id, title),
    CONSTRAINT fk_title_budget_line FOREIGN KEY (budget_line_id) REFERENCES budget_line (budget_line_id),
    CONSTRAINT fk_title_plan        FOREIGN KEY (plan_id)        REFERENCES plan (plan_id)
) ENGINE = InnoDB;

CREATE TABLE project_description (
    project_description_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_id             VARCHAR(50)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    plan_id                INT UNSIGNED NOT NULL,
    description            VARCHAR(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (project_description_id),
    UNIQUE KEY uq_description (project_id, plan_id, description),
    CONSTRAINT fk_description_project FOREIGN KEY (project_id) REFERENCES project (project_id),
    CONSTRAINT fk_description_plan    FOREIGN KEY (plan_id)    REFERENCES plan (plan_id)
) ENGINE = InnoDB;

-- Link table: a project funded by a budget line in a plan ---------------------------

CREATE TABLE plan_item (
    plan_item_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_id        VARCHAR(50)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    budget_line_id    VARCHAR(10)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    plan_id           INT UNSIGNED NOT NULL,
    asset_category_id INT UNSIGNED NOT NULL,
    rating_id         INT UNSIGNED NOT NULL,
    PRIMARY KEY (plan_item_id),
    UNIQUE KEY uq_plan_item (project_id, budget_line_id, plan_id),
    CONSTRAINT fk_item_project    FOREIGN KEY (project_id)        REFERENCES project (project_id),
    CONSTRAINT fk_item_line       FOREIGN KEY (budget_line_id)    REFERENCES budget_line (budget_line_id),
    CONSTRAINT fk_item_plan       FOREIGN KEY (plan_id)           REFERENCES plan (plan_id),
    CONSTRAINT fk_item_category   FOREIGN KEY (asset_category_id) REFERENCES asset_category (asset_category_id),
    CONSTRAINT fk_item_rating     FOREIGN KEY (rating_id)         REFERENCES rating (rating_id)
) ENGINE = InnoDB;

-- Amounts: one row per plan item and fiscal year ---------------------------------

CREATE TABLE fiscal_year_amount (
    plan_item_id     INT UNSIGNED NOT NULL,
    fiscal_year      SMALLINT     NOT NULL,
    amount_thousands INT          NOT NULL,            -- thousands of dollars; negative amounts are kept
    PRIMARY KEY (plan_item_id, fiscal_year),
    CONSTRAINT fk_amount_item FOREIGN KEY (plan_item_id) REFERENCES plan_item (plan_item_id)
) ENGINE = InnoDB;

-- Check after running: this should list nine tables
SHOW TABLES;
