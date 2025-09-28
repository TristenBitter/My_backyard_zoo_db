# Handy SQL Queries (SQLite)

-- All tables
.tables

-- Animals
SELECT \* FROM Animals;

-- Plants
SELECT \* FROM Plants;

-- Predator -> Plant foods
SELECT pr.name AS predator, pl.name AS plant
FROM FoodSources fs
JOIN Animals pr ON pr.animal_id = fs.predator_id
JOIN Plants pl ON pl.plant_id = fs.plant_id;

-- Predator -> Prey foods
SELECT pr.name AS predator, prey.name AS prey
FROM FoodSources fs
JOIN Animals pr ON pr.animal_id = fs.predator_id
JOIN Animals prey ON prey.animal_id = fs.prey_id;

-- Which animals eat mice?
SELECT pr.name AS predator
FROM FoodSources fs
JOIN Animals pr ON pr.animal_id = fs.predator_id
JOIN Animals prey ON prey.animal_id = fs.prey_id
WHERE prey.name = 'Mouse';

-- Herbivores (only plant foods)
SELECT a.name
FROM Animals a
WHERE a.animal_id IN (
SELECT predator_id FROM FoodSources WHERE plant_id IS NOT NULL
)
AND a.animal_id NOT IN (
SELECT predator_id FROM FoodSources WHERE prey_id IS NOT NULL
);

-- Carnivores (only prey foods)
SELECT a.name
FROM Animals a
WHERE a.animal_id IN (
SELECT predator_id FROM FoodSources WHERE prey_id IS NOT NULL
)
AND a.animal_id NOT IN (
SELECT predator_id FROM FoodSources WHERE plant_id IS NOT NULL
);

-- Omnivores (both plant and prey foods)
SELECT a.name
FROM Animals a
WHERE a.animal_id IN (
SELECT predator_id FROM FoodSources WHERE prey_id IS NOT NULL
)
AND a.animal_id IN (
SELECT predator_id FROM FoodSources WHERE plant_id IS NOT NULL
);

-- Predators with count of distinct food sources
SELECT a.name AS predator,
COUNT(DISTINCT COALESCE('plant:'||pl.plant_id, 'prey:'||prey.animal_id)) AS distinct_foods
FROM FoodSources fs
JOIN Animals a ON a.animal_id = fs.predator_id
LEFT JOIN Plants pl ON pl.plant_id = fs.plant_id
LEFT JOIN Animals prey ON prey.animal_id = fs.prey_id
GROUP BY a.animal_id
ORDER BY distinct_foods DESC;
