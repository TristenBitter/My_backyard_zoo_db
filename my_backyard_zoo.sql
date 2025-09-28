-- My Backyard Zoo Database Schema and Data

-- Drop tables if they exist (for reset purposes)
DROP TABLE IF EXISTS FoodSources;
DROP TABLE IF EXISTS Plants;
DROP TABLE IF EXISTS Animals;

-- Create Animals table
CREATE TABLE Animals (
    animal_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    species_type TEXT,
    quantity INTEGER NOT NULL
);

-- Create Plants table
CREATE TABLE Plants (
    plant_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    plant_type TEXT,
    quantity INTEGER NOT NULL
);

-- Create FoodSources table
CREATE TABLE FoodSources (
    food_id INTEGER PRIMARY KEY AUTOINCREMENT,
    predator_id INTEGER NOT NULL,   -- the eater
    plant_id INTEGER,               -- food source if plant
    prey_id INTEGER,                -- food source if another animal
    FOREIGN KEY (predator_id) REFERENCES Animals(animal_id),
    FOREIGN KEY (plant_id) REFERENCES Plants(plant_id),
    FOREIGN KEY (prey_id) REFERENCES Animals(animal_id)
);

-- Insert Plants
INSERT INTO Plants (name, plant_type, quantity) VALUES
('Eucalyptus', 'Tree', 5),
('Bamboo', 'Grove', 7),
('Carrots', 'Garden Veggie', 300),
('Fruit Flies', 'Insect', 50),
('Crickets', 'Insect', 200);

-- Insert Animals
INSERT INTO Animals (name, species_type, quantity) VALUES
('Koala', 'Mammal', 2),
('Panda', 'Mammal', 3),
('Rabbit', 'Mammal', 27),
('Cloud Leopard', 'Mammal', 1),
('Mouse', 'Mammal', 100),
('Snake', 'Reptile', 7),
('Lizard', 'Reptile', 1),
('Poison Dart Frog', 'Amphibian', 12),
('Gecko', 'Reptile', 15),
('Fish', 'Fish', 163),
('Stork', 'Bird', 1);

-- Insert FoodSources relationships
-- Koalas eat eucalyptus
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Koala'),
        (SELECT plant_id FROM Plants WHERE name='Eucalyptus'),
        NULL);

-- Pandas eat bamboo
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Panda'),
        (SELECT plant_id FROM Plants WHERE name='Bamboo'),
        NULL);

-- Rabbits eat carrots
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Rabbit'),
        (SELECT plant_id FROM Plants WHERE name='Carrots'),
        NULL);

-- Cloud Leopard eats rabbits
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Cloud Leopard'),
        NULL,
        (SELECT animal_id FROM Animals WHERE name='Rabbit'));

-- Snakes eat mice
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Snake'),
        NULL,
        (SELECT animal_id FROM Animals WHERE name='Mouse'));

-- Lizard eats mice
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Lizard'),
        NULL,
        (SELECT animal_id FROM Animals WHERE name='Mouse'));

-- Lizard eats carrots
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Lizard'),
        (SELECT plant_id FROM Plants WHERE name='Carrots'),
        NULL);

-- Poison Dart Frogs eat fruit flies
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Poison Dart Frog'),
        (SELECT plant_id FROM Plants WHERE name='Fruit Flies'),
        NULL);

-- Geckos eat fruit flies
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Gecko'),
        (SELECT plant_id FROM Plants WHERE name='Fruit Flies'),
        NULL);

-- Geckos eat crickets
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Gecko'),
        (SELECT plant_id FROM Plants WHERE name='Crickets'),
        NULL);

-- Stork eats fish
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Stork'),
        NULL,
        (SELECT animal_id FROM Animals WHERE name='Fish'));
