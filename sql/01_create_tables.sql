-- ============================================================================
-- NYC Climate Budgeting: build the nine tables of the ERD (version 3)
-- NBS-7170A, Assignment 3
--
-- How to run: in phpMyAdmin open the SQL tab (or the Import tab), run this file, click Go.
-- It works on MySQL 8 and on MariaDB (the database XAMPP installs).
-- You can run it again at any time: it deletes the nine tables first and builds them fresh.
-- ============================================================================


-- Use the database I made in phpMyAdmin. If it is missing for some reason, make it now.
CREATE DATABASE IF NOT EXISTS nyc_climate_budgeting_db
    CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

-- From here on, every statement works inside that database.
USE nyc_climate_budgeting_db;


-- Remove the old tables, if there are any, so a second run starts clean.
-- Foreign key checks are switched off for a moment, otherwise MySQL refuses to drop a table
-- that another table still points to. They are switched back on straight afterwards.
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS fiscal_year_amount, plan_item, budget_line_title, project_description,
                     asset_category, rating, budget_line, project, plan;

SET FOREIGN_KEY_CHECKS = 1;


-- ----------------------------------------------------------------------------
-- Tables that stand on their own (nothing points to another table)
-- ----------------------------------------------------------------------------

-- The three plan editions (FY2025, FY2026 and FY2027 executive budgets).
-- The dates and the first and last fiscal year are kept here once, instead of on every row.
CREATE TABLE plan (
    plan_id           INT UNSIGNED  NOT NULL AUTO_INCREMENT,   -- 1, 2, 3: just a number for each plan
    plan_name         VARCHAR(60)   NOT NULL,                  -- for example "Fiscal Year 2025 Executive Budget"
    published_date    DATE          NOT NULL,                  -- the day the plan was published
    first_fiscal_year SMALLINT      NOT NULL,                  -- first year the plan covers
    last_fiscal_year  SMALLINT      NOT NULL,                  -- last year the plan covers
    PRIMARY KEY (plan_id),
    UNIQUE KEY uq_plan_name (plan_name)                        -- no two plans share a name
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The kinds of capital project (Buildings & Facilities, Equipment, and so on).
-- The label "Not recorded" is also a row here, for the 7,900 rows where the data had no category.
CREATE TABLE asset_category (
    asset_category_id INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    category_name     VARCHAR(50)   NOT NULL,
    PRIMARY KEY (asset_category_id),
    UNIQUE KEY uq_category_name (category_name)                -- each category is listed once
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The nine ratings for greenhouse gas (GHG) mitigation, and the group each one belongs to.
-- The group can only be one of the four I agreed on, so a typing slip cannot create a fifth group.
CREATE TABLE rating (
    rating_id    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    rating_label VARCHAR(50)   NOT NULL,                       -- for example "Aligned Component"
    rating_group ENUM('Aligned', 'Not aligned', 'Pending', 'Other') NOT NULL,
    PRIMARY KEY (rating_id),
    UNIQUE KEY uq_rating_label (rating_label)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The budget lines. The code from the data is the key, for example "F K109".
-- "Not recorded" is also a row, for the 165 data rows that had no budget line.
-- "utf8mb4_bin" means the code is compared exactly, capital letters included.
CREATE TABLE budget_line (
    budget_line_id VARCHAR(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (budget_line_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The capital projects. The project code from the data is the key, for example "056 PO79BMAHI".
CREATE TABLE project (
    project_id VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (project_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;


-- ----------------------------------------------------------------------------
-- History tables: the wording a budget line or project had in each plan
-- ----------------------------------------------------------------------------

-- A budget line can be titled differently from one plan to the next, so titles get their own table,
-- one row per budget line, plan and title. A line with no title simply has no rows here.
-- The title is compared exactly (utf8mb4_bin): two titles that differ only by capital letters
-- must both be allowed, and a case-insensitive comparison would reject the second one.
CREATE TABLE budget_line_title (
    budget_line_title_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    budget_line_id       VARCHAR(10)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,  -- which budget line
    plan_id              INT UNSIGNED NOT NULL,                                          -- which plan used this title
    title                VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (budget_line_title_id),
    UNIQUE KEY uq_title (budget_line_id, plan_id, title),   -- the same title is never stored twice for a line and plan
    CONSTRAINT fk_title_budget_line FOREIGN KEY (budget_line_id) REFERENCES budget_line (budget_line_id),
    CONSTRAINT fk_title_plan        FOREIGN KEY (plan_id)        REFERENCES plan (plan_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- The same idea for project descriptions: one row per project, plan and description.
-- A project with no description has no rows here. One project and plan has two descriptions
-- that differ only by capital letters, which is the other reason for utf8mb4_bin.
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


-- ----------------------------------------------------------------------------
-- The link table: one project, funded by one budget line, in one plan
-- ----------------------------------------------------------------------------

-- A plan item connects a project, a budget line and a plan. This is where the many-to-many
-- relationships of the ERD are settled. It also holds the asset category and the rating,
-- because both can change between plans and between budget lines (my tests showed that they
-- never vary inside one project, budget line and plan).
CREATE TABLE plan_item (
    plan_item_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,    -- a number for each combination, so amounts need one link only
    project_id        VARCHAR(50)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    budget_line_id    VARCHAR(10)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    plan_id           INT UNSIGNED NOT NULL,
    asset_category_id INT UNSIGNED NOT NULL,
    rating_id         INT UNSIGNED NOT NULL,
    PRIMARY KEY (plan_item_id),
    UNIQUE KEY uq_plan_item (project_id, budget_line_id, plan_id),   -- one row per project, budget line and plan
    CONSTRAINT fk_item_project  FOREIGN KEY (project_id)        REFERENCES project (project_id),
    CONSTRAINT fk_item_line     FOREIGN KEY (budget_line_id)    REFERENCES budget_line (budget_line_id),
    CONSTRAINT fk_item_plan     FOREIGN KEY (plan_id)           REFERENCES plan (plan_id),
    CONSTRAINT fk_item_category FOREIGN KEY (asset_category_id) REFERENCES asset_category (asset_category_id),
    CONSTRAINT fk_item_rating   FOREIGN KEY (rating_id)         REFERENCES rating (rating_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;


-- ----------------------------------------------------------------------------
-- The money
-- ----------------------------------------------------------------------------

-- The planned amount for each plan item in each fiscal year of its plan.
-- Most amounts are zero, because most projects only get money in one or two years.
-- The pair (plan item, fiscal year) identifies a row, so the same year cannot be entered twice.
CREATE TABLE fiscal_year_amount (
    plan_item_id     INT UNSIGNED NOT NULL,
    fiscal_year      SMALLINT     NOT NULL,                    -- for example 2027
    amount_thousands INT          NOT NULL,                    -- thousands of dollars; negative amounts are kept
    PRIMARY KEY (plan_item_id, fiscal_year),
    CONSTRAINT fk_amount_item FOREIGN KEY (plan_item_id) REFERENCES plan_item (plan_item_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;


-- A quick look at the result: this should list nine tables.
SHOW TABLES;
