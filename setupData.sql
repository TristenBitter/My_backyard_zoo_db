-- setupData.sql — Seed data for "My Backyard Zoo"

-- Plants
INSERT INTO Plants (name, plant_type, quantity) VALUES
('Eucalyptus', 'Tree', 5),
('Bamboo', 'Grove', 7),
('Carrots', 'Garden Veggie', 300),
('Fruit Flies', 'Culture', 50),
('Crickets', 'Insect', 200);

-- Animals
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

-- Diets
-- Koala -> Eucalyptus
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Koala'),
        (SELECT plant_id FROM Plants WHERE name='Eucalyptus'),
        NULL);

-- Panda -> Bamboo
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Panda'),
        (SELECT plant_id FROM Plants WHERE name='Bamboo'),
        NULL);

-- Rabbit -> Carrots
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Rabbit'),
        (SELECT plant_id FROM Plants WHERE name='Carrots'),
        NULL);

-- Cloud Leopard -> Rabbit
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Cloud Leopard'),
        NULL,
        (SELECT animal_id FROM Animals WHERE name='Rabbit'));

-- Snake -> Mouse
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Snake'),
        NULL,
        (SELECT animal_id FROM Animals WHERE name='Mouse'));

-- Lizard -> Mouse
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Lizard'),
        NULL,
        (SELECT animal_id FROM Animals WHERE name='Mouse'));

-- Lizard -> Carrots
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Lizard'),
        (SELECT plant_id FROM Plants WHERE name='Carrots'),
        NULL);

-- Poison Dart Frog -> Fruit Flies
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Poison Dart Frog'),
        (SELECT plant_id FROM Plants WHERE name='Fruit Flies'),
        NULL);

-- Gecko -> Fruit Flies
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Gecko'),
        (SELECT plant_id FROM Plants WHERE name='Fruit Flies'),
        NULL);

-- Gecko -> Crickets
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Gecko'),
        (SELECT plant_id FROM Plants WHERE name='Crickets'),
        NULL);

-- Stork -> Fish
INSERT INTO FoodSources (predator_id, plant_id, prey_id)
VALUES ((SELECT animal_id FROM Animals WHERE name='Stork'),
        NULL,
        (SELECT animal_id FROM Animals WHERE name='Fish'));
