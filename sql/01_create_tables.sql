-- Creating the database if it does not exist.
CREATE DATABASE IF NOT EXISTS nyc_climate_budgeting_db
    CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

-- Selecting the database to work in.
USE nyc_climate_budgeting_db;

-- Turning off foreign key checks so the tables can be dropped.
SET FOREIGN_KEY_CHECKS = 0;

-- Dropping the tables if they already exist.
DROP TABLE IF EXISTS fiscal_year_amount, plan_item, budget_line_title, project_description,
                     asset_category, rating, budget_line, project, plan;

-- Turning foreign key checks back on.
SET FOREIGN_KEY_CHECKS = 1;

-- Creating the plan table.
CREATE TABLE plan (
    plan_id           INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    plan_name         VARCHAR(60)   NOT NULL,
    published_date    DATE          NOT NULL,
    first_fiscal_year SMALLINT      NOT NULL,
    last_fiscal_year  SMALLINT      NOT NULL,
    PRIMARY KEY (plan_id),
    UNIQUE KEY uq_plan_name (plan_name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Creating the asset category table.
CREATE TABLE asset_category (
    asset_category_id INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    category_name     VARCHAR(50)   NOT NULL,
    PRIMARY KEY (asset_category_id),
    UNIQUE KEY uq_category_name (category_name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Creating the rating table.
CREATE TABLE rating (
    rating_id    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    rating_label VARCHAR(50)   NOT NULL,
    rating_group ENUM('Aligned', 'Not aligned', 'Pending', 'Other') NOT NULL,
    PRIMARY KEY (rating_id),
    UNIQUE KEY uq_rating_label (rating_label)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Creating the budget line table.
CREATE TABLE budget_line (
    budget_line_id VARCHAR(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (budget_line_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Creating the project table.
CREATE TABLE project (
    project_id VARCHAR(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    PRIMARY KEY (project_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Creating the budget line title table.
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

-- Creating the project description table.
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

-- Creating the plan item table.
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

-- Creating the fiscal year amount table.
CREATE TABLE fiscal_year_amount (
    plan_item_id     INT UNSIGNED NOT NULL,
    fiscal_year      SMALLINT     NOT NULL,
    amount_thousands INT          NOT NULL,
    PRIMARY KEY (plan_item_id, fiscal_year),
    CONSTRAINT fk_amount_item FOREIGN KEY (plan_item_id) REFERENCES plan_item (plan_item_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Listing the tables to check that all nine exist.
SHOW TABLES;
