-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================


DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS chefs;

-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================

CREATE TABLE chefs(
    chef_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    hometown TEXT NOT NULL,
    specialty_cuisine TEXT NOT NULL
);

CREATE TABLE recipes(
    recipe_id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    recipe_description TEXT NOT NULL,
    cook_time_minutes INT NOT NULL,
    chef_id INT REFERENCES chefs(chef_id) ON DELETE CASCADE
);

CREATE TABLE ingredients (
    ingredient_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    unit TEXT NOT NULL
);
CREATE TABLE recipe_ingredients(
recipe_ingredients_id SERIAL PRIMARY KEY,
recipe_id INT REFERENCES recipes(recipe_id)ON DELETE CASCADE,
ingredient_id INT REFERENCES ingredients(ingredient_id) ON DELETE CASCADE,
quantity NUMERIC NOT NULL,
UNIQUE (recipe_id,ingredient_id)
);
-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================

INSERT INTO chefs(name,hometown,specialty_cuisine) VALUES 
('Marcus Samuelsson', 'Dakar, Senegal', 'Senegalese' ),
('Gabriel Cervantes','San Juan, Puerto Rico', 'Puerto Rican'),
('Jesus Martinez','Mexico City, Mexico', 'Mexican');

INSERT INTO recipes(title,recipe_description,cook_time_minutes,chef_id) VALUES
('Jollof Rice', 'A smokey and spicy West African dish with ', 45, 1),
('Mofongo', 'Mashed fried plantains and garlic', 55, 2),
('Mole Negro', 'Mexican dark mole sauce over Chicken', 40, 3),
('Arroz con Pollo', 'Seasoned yellow rice along with Chicken', 50,2);

INSERT INTO ingredients(name,unit) VALUES

('long grain rice', 'cups'),
('crushed tomatoes', 'cups'),
('tomato paste', 'tablespoons'),
('chicken stock', 'cups'),
('scotch bonnet pepper', 'whole'),
('bay leaves', 'whole' ),
('green plantains', 'whole' ),
('pork rinds', 'ounces' ),
('garlic', 'cloves' ),
('olive oil', 'tablespoons' ),
('dried chili pepper', 'whole' ),
('dark chocolate', 'ounces'),
('chicken thighs','whole'),
('cumin', 'teaspoons' ),
('chicken broth','cups'),
('bell pepper', 'whole' ),
('sofrito', 'tablespoons'),
('sazon', 'teaspoons' ),
('olives', 'whole'),
('onion', 'whole'),
('pumpkin seeds', 'cups');

INSERT INTO recipe_ingredients(recipe_id,ingredient_id,quantity) VALUES

(1,1, 2),
(1,2, 1),
(1,3, 2),
(1,4, 2),
(1,5, 1),
(1,6, 2),
(1,9, 3),
(1,20, 1),

(2,7, 3),
(2,8, 4),
(2,9, 4),
(2,10, 2),
(2,15, 1),

(3, 11, 5),
(3, 12, 2),
(3, 21, 1),
(3, 14, 4),
(3, 15, 1),
(3, 9, 3),

(4, 1, 2),
(4, 14, 4),
(4, 17, 1),
(4, 18, 3),
(4, 19, 2),
(4, 20, 10),
(4, 15, 2),
(4,9, 3);

-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.
SELECT recipes.title , recipes.cook_time_minutes 
FROM recipes 
INNER JOIN chefs ON chefs.chef_id = recipes.chef_id 
WHERE chefs.name = 'Marcus Samuelsson';


-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.

SELECT ingredients.name, ingredients.unit, recipe_ingredients.quantity
FROM ingredients 
INNER JOIN recipe_ingredients ON recipe_ingredients.ingredient_id = ingredients.ingredient_id
INNER JOIN recipes ON recipes.recipe_id = recipe_ingredients.recipe_id
WHERE recipes.title = 'Jollof Rice';


-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.
SELECT chefs.name, COUNT(recipes.recipe_id) AS recipe_count
FROM chefs 
LEFT JOIN recipes ON chefs.chef_id = recipes.chef_id
GROUP BY chefs.name
ORDER BY recipe_count DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.

SELECT ingredients.name, COUNT(recipe_ingredients.recipe_id) AS recipe_count
FROM ingredients
INNER JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id
GROUP BY ingredients.name
HAVING COUNT(recipe_ingredients.recipe_id) > 3;