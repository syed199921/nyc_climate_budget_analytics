-- Make the database if it is missing (I already created it in phpMyAdmin, so normally nothing happens).
CREATE DATABASE IF NOT EXISTS nyc_climate_budgeting_db
    CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

-- Work inside that database from here on.
USE nyc_climate_budgeting_db;

-- Switch foreign key checks off for a moment, otherwise MySQL refuses to drop a table that another table points to.
SET FOREIGN_KEY_CHECKS = 0;

-- Remove the nine tables if they exist, so running this file again starts from a clean slate.
DROP TABLE IF EXISTS fiscal_year_amount, plan_item, budget_line_title, project_description,
                     asset_category, rating, budget_line, project, plan;

-- Switch foreign key checks back on.
SET FOREIGN_KEY_CHECKS = 1;

-- The three plan editions (FY2025, FY2026, FY2027): name, publication date and the years each one covers, stored once instead of on every row.
CREATE TABLE plan (
    plan_id           INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    plan_name         VARCHAR(60)   NOT NULL,
    published_date    DATE          NOT NULL,
    first_fiscal_year SMALLINT      NOT NULL,
    last_fiscal_year  SMALLINT      NOT NULL,
    PRIMARY KEY (plan_id),
    UNIQUE KEY uq_plan_name (plan_name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The kinds of capital project (Buildings & Facilities, Equipment and so on), plus the label "Not recorded" for rows where the data has no category.
CREATE TABLE asset_category (
    asset_category_id INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    category_name     VARCHAR(50)   NOT NULL,
    PRIMARY KEY (asset_category_id),
    UNIQUE KEY uq_category_name (category_name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The nine greenhouse gas mitigation ratings and the one of four groups each belongs to; the ENUM stops any other group being typed in.
CREATE TABLE rating (
    rating_id    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    rating_label VARCHAR(50)   NOT NULL,
    rating_group ENUM('Aligned', 'Not aligned', 'Pending', 'Other') NOT NULL,
    PRIMARY KEY (rating_id),
    UNIQUE KEY uq_rating_label (rating_label)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The budget lines, keyed by their code (for example "F K109"), plus the label "Not recorded"; utf8mb4_bin compares codes exactly, capitals included.
CREATE TABLE budget_line (
    budget_line_id VARCHAR(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (budget_line_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The capital projects, keyed by their project code (for example "056 PO79BMAHI").
CREATE TABLE project (
    project_id VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (project_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Every title a budget line had in each plan (titles can change between plans); a line without a title has no rows, and utf8mb4_bin lets titles that differ only by capitals coexist.
CREATE TABLE budget_line_title (
    budget_line_title_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    budget_line_id       VARCHAR(10)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    plan_id              INT UNSIGNED NOT NULL,
    title                VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (budget_line_title_id),
    UNIQUE KEY uq_title (budget_line_id, plan_id, title),
    CONSTRAINT fk_title_budget_line FOREIGN KEY (budget_line_id) REFERENCES budget_line (budget_line_id),
    CONSTRAINT fk_title_plan        FOREIGN KEY (plan_id)        REFERENCES plan (plan_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Every description a project had in each plan; a project without a description has no rows, and utf8mb4_bin keeps wordings that differ only by capitals apart.
CREATE TABLE project_description (
    project_description_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_id             VARCHAR(50)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    plan_id                INT UNSIGNED NOT NULL,
    description            VARCHAR(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (project_description_id),
    UNIQUE KEY uq_description (project_id, plan_id, description),
    CONSTRAINT fk_description_project FOREIGN KEY (project_id) REFERENCES project (project_id),
    CONSTRAINT fk_description_plan    FOREIGN KEY (plan_id)    REFERENCES plan (plan_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The link table: one project funded by one budget line in one plan, with its asset category and rating (both can change between plans and between budget lines, never inside one plan item).
CREATE TABLE plan_item (
    plan_item_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_id        VARCHAR(50)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    budget_line_id    VARCHAR(10)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    plan_id           INT UNSIGNED NOT NULL,
    asset_category_id INT UNSIGNED NOT NULL,
    rating_id         INT UNSIGNED NOT NULL,
    PRIMARY KEY (plan_item_id),
    UNIQUE KEY uq_plan_item (project_id, budget_line_id, plan_id),
    CONSTRAINT fk_item_project  FOREIGN KEY (project_id)        REFERENCES project (project_id),
    CONSTRAINT fk_item_line     FOREIGN KEY (budget_line_id)    REFERENCES budget_line (budget_line_id),
    CONSTRAINT fk_item_plan     FOREIGN KEY (plan_id)           REFERENCES plan (plan_id),
    CONSTRAINT fk_item_category FOREIGN KEY (asset_category_id) REFERENCES asset_category (asset_category_id),
    CONSTRAINT fk_item_rating   FOREIGN KEY (rating_id)         REFERENCES rating (rating_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The planned money: one amount (in thousands of dollars, negatives kept) for each plan item in each fiscal year of its plan, mostly zeros.
CREATE TABLE fiscal_year_amount (
    plan_item_id     INT UNSIGNED NOT NULL,
    fiscal_year      SMALLINT     NOT NULL,
    amount_thousands INT          NOT NULL,
    PRIMARY KEY (plan_item_id, fiscal_year),
    CONSTRAINT fk_amount_item FOREIGN KEY (plan_item_id) REFERENCES plan_item (plan_item_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Quick check: this should list nine tables.
SHOW TABLES;
