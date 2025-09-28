-- setup.sql — Schema for "My Backyard Zoo"

DROP TABLE IF EXISTS FoodSources;
DROP TABLE IF EXISTS Plants;
DROP TABLE IF EXISTS Animals;

CREATE TABLE Animals (
    animal_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    species_type TEXT,
    quantity INTEGER NOT NULL
);

CREATE TABLE Plants (
    plant_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    plant_type TEXT,
    quantity INTEGER NOT NULL
);

CREATE TABLE FoodSources (
    food_id INTEGER PRIMARY KEY AUTOINCREMENT,
    predator_id INTEGER NOT NULL,   -- the eater
    plant_id INTEGER,               -- food source if plant
    prey_id INTEGER,                -- food source if another animal
    FOREIGN KEY (predator_id) REFERENCES Animals(animal_id),
    FOREIGN KEY (plant_id) REFERENCES Plants(plant_id),
    FOREIGN KEY (prey_id) REFERENCES Animals(animal_id),
    CHECK (
        (plant_id IS NOT NULL AND prey_id IS NULL) OR
        (plant_id IS NULL AND prey_id IS NOT NULL)
    )
);
