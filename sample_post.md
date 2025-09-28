# My Backyard Zoo — Natural Language SQL Project

**Purpose**: Track animals, plants, and who eats what in a small “backyard zoo,” then answer questions in plain English using an LLM that generates SQL and summarizes results.

## Schema (Mermaid ERD)

```mermaid
erDiagram
  Animals ||--o{ FoodSources : predator_id
  Animals ||--o{ FoodSources : prey_id
  Plants  ||--o{ FoodSources : plant_id

  Animals {
    INTEGER animal_id PK
    TEXT name
    TEXT species_type
    INTEGER quantity
  }

  Plants {
    INTEGER plant_id PK
    TEXT name
    TEXT plant_type
    INTEGER quantity
  }

  FoodSources {
    INTEGER food_id PK
    INTEGER predator_id FK
    INTEGER plant_id FK
    INTEGER prey_id FK
  }
```

## Example Prompts & Results

**Working example**  
- Question: *Which animals eat mice?*  
- SQL (example):  
```sql
SELECT pr.name AS predator
FROM FoodSources fs
JOIN Animals pr ON pr.animal_id = fs.predator_id
JOIN Animals prey ON prey.animal_id = fs.prey_id
WHERE prey.name = 'Mouse';
```
- Friendly response: *Snakes and Lizards eat mice.*

**Example that can fail** (ambiguous grouping)  
- Question: *Which animals have the most food sources?*  
- A naïve LLM might forget `DISTINCT` or mis-handle the joins and produce incorrect counts.
- Fix: Use `COUNT(DISTINCT ...)` and careful joins.

## Six More Example Questions

1. *Which predators eat rabbits?*  
2. *What plants do geckos eat?*  
3. *Which predators eat more than one type of food?*  
4. *List all predators with the total number of distinct food sources.*  
5. *Which animals are herbivores?* (only plants)  
6. *Which animals are carnivores?* (only prey)  
7. *Which animals are omnivores?* (both plant and prey)

## Prompting Strategies Tried

- **Zero-shot**: Provided only the schema and asked for SQL. Works on simple joins but sometimes drops necessary `LEFT JOIN`s or mis-names columns.  
- **Single-domain, double-shot**: Included one in-domain example Q→SQL before asking a new question. This improved join correctness and column naming on our schema.

## How to Run

```bash
# Ensure Python deps are installed
pip install openai

# Make sure config.json contains your OpenAI key:
# { "openaiKey": "sk-..." }

# From this folder, run the zoo driver:
python db_bot_zoo.py

# Result JSON files like response_zero_shot_<time>.json will be created.
# The script recreates aidb.sqlite each run from setup.sql + setupData.sql
```
