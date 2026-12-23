CREATE SCHEMA IF NOT EXISTS my_food;

CREATE TABLE IF NOT EXISTS my_food.user (
    id                  BIGINT          GENERATED ALWAYS AS IDENTITY,
    username            VARCHAR(50)     NOT NULL,
    email               VARCHAR(254)    NOT NULL,
    password_hash       TEXT            NOT NULL,
    created_at          TIMESTAMPTZ     NOT NULL,

    PRIMARY KEY (id),

    CHECK (TRIM(username) <> ''),
    CHECK (TRIM(email) <> ''),
    CHECK (TRIM(password_hash) <> '')
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_user_username
    ON my_food.user (LOWER(username));

CREATE UNIQUE INDEX IF NOT EXISTS uq_user_email
    ON my_food.user (LOWER(email));



CREATE TABLE IF NOT EXISTS my_food.recipe (
    id                  BIGINT          GENERATED ALWAYS AS IDENTITY,
    user_id             BIGINT          NOT NULL,
    title               VARCHAR(255)    NOT NULL,
    description         TEXT            NULL,
    difficulty          SMALLINT        NOT NULL,
    total_time_min      INT             NOT NULL,
    active_time_min     INT             NOT NULL,
    servings            INT             NOT NULL,
    created_at          TIMESTAMPTZ     NOT NULL,
    updated_at          TIMESTAMPTZ     NOT NULL,

    PRIMARY KEY (id),

    FOREIGN KEY (user_id) REFERENCES my_food.user(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CHECK (difficulty BETWEEN 1 AND 5),
    CHECK (total_time_min > 0),
    CHECK (active_time_min > 0),
    CHECK (active_time_min <= total_time_min),
    CHECK (servings > 0),
    CHECK (updated_at >= created_at),
    CHECK (TRIM(title) <> '')
);

CREATE INDEX IF NOT EXISTS idx_recipe_user_id
    ON my_food.recipe (user_id);



CREATE TABLE IF NOT EXISTS my_food.ingredient (
    id                  BIGINT          GENERATED ALWAYS AS IDENTITY,
    name                VARCHAR(150)    NOT NULL,

    PRIMARY KEY (id),

    CHECK (TRIM(name) <> '')
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_ingredient_name
    ON my_food.ingredient (LOWER(name));



CREATE TABLE IF NOT EXISTS my_food.measurement_unit (
    id                  SMALLINT        GENERATED ALWAYS AS IDENTITY,
    code                VARCHAR(20)     NOT NULL UNIQUE,
    name                VARCHAR(50)     NOT NULL UNIQUE,

    PRIMARY KEY (id),

    CHECK (TRIM(code) <> ''),
    CHECK (TRIM(name) <> '')
);



CREATE TABLE IF NOT EXISTS my_food.recipe_step (
    id                  BIGINT          GENERATED ALWAYS AS IDENTITY,
    recipe_id           BIGINT          NOT NULL,
    step_number         INT             NOT NULL,
    instruction         TEXT            NOT NULL,

    PRIMARY KEY (id),

    FOREIGN KEY (recipe_id) REFERENCES my_food.recipe(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    UNIQUE (recipe_id, step_number),
    CHECK (step_number > 0),
    CHECK (TRIM(instruction) <> '')
);



CREATE TABLE IF NOT EXISTS my_food.recipe_ingredient (
    id                  BIGINT          GENERATED ALWAYS AS IDENTITY,
    recipe_id           BIGINT          NOT NULL,
    ingredient_id       BIGINT          NOT NULL,
    measurement_unit_id SMALLINT,
    quantity            NUMERIC(12,3),
    note                TEXT,

    PRIMARY KEY (id),

    FOREIGN KEY (recipe_id) REFERENCES my_food.recipe(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (ingredient_id) REFERENCES my_food.ingredient(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    FOREIGN KEY (measurement_unit_id) REFERENCES my_food.measurement_unit(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    
    CHECK (quantity > 0 AND quantity <> 'NaN'::NUMERIC),
    CHECK ((quantity IS NULL AND measurement_unit_id IS NULL) OR
           (quantity IS NOT NULL AND measurement_unit_id IS NOT NULL))
);

CREATE INDEX IF NOT EXISTS idx_recipe_ingredient_recipe_id
    ON my_food.recipe_ingredient (recipe_id);

CREATE INDEX IF NOT EXISTS idx_recipe_ingredient_ingredient_id
    ON my_food.recipe_ingredient (ingredient_id);

CREATE INDEX IF NOT EXISTS idx_recipe_ingredient_measurement_unit_id
    ON my_food.recipe_ingredient (measurement_unit_id);



INSERT INTO my_food.measurement_unit (code, name)
VALUES
    ('g', 'Грамм'),
    ('ml', 'Миллилитр'),
    ('pcs', 'Штука')
ON CONFLICT (code) DO NOTHING;
