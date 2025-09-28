import sqlite3
import json
from openai import OpenAI
import os

# Paths
fdir = os.path.dirname(__file__)
db_path = os.path.join(fdir, "aidb.sqlite")
config_path = os.path.join(fdir, "config.json")

# Load API key + org/project
with open(config_path) as config_file:
    config = json.load(config_file)

client = OpenAI(
    api_key=config["openaiKey"],
    organization=config.get("org"),
    project=config.get("project")
)

# Connect to SQLite database
conn = sqlite3.connect(db_path)
cursor = conn.cursor()

# Helper: get schema so GPT knows table definitions
def get_schema():
    cursor.execute("SELECT sql FROM sqlite_master WHERE type='table'")
    return "\n".join(row[0] for row in cursor.fetchall())

schema = get_schema()

def clean_sql(value: str) -> str:
    """Remove ```sql fences and extra text."""
    if "```sql" in value:
        value = value.split("```sql")[1]
    if "```" in value:
        value = value.split("```")[0]
    return value.strip()

def ask_zoo(question):
    # Step 1: Ask GPT for SQL
    prompt = f"""
    You are an expert SQLite assistant.
    Here is the schema definition:

    {schema}

    Schema:
    - Animals(animal_id, name, species_type, quantity)
    - Plants(plant_id, name, plant_type, quantity)
    - FoodSources(food_id, predator_id, plant_id, prey_id)

    Relationships:
    - FoodSources.predator_id → Animals.animal_id (the eater)
    - FoodSources.prey_id → Animals.animal_id (the prey, if animal)
    - FoodSources.plant_id → Plants.plant_id (the food, if plant)

    ⚠️ Rules:
    - When filtering by name, always use LOWER(name) = LOWER('X').
    - Only use these tables and columns.
    - Do not invent new columns or tables.
    - If the question is about "who eats X" where X is an animal, join FoodSources.prey_id → Animals.animal_id.
    - If the question is about "who eats X" where X is a plant, join FoodSources.plant_id → Plants.plant_id.
    - Always return ONLY a valid SQL query.

    Question: "{question}"
    """
    sql_response = client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[{"role": "user", "content": prompt}]
    )
    sql_query = clean_sql(sql_response.choices[0].message.content.strip())

    print("\n[DEBUG] GPT generated SQL:\n", sql_query)

    # Step 2: Run the SQL
    try:
        cursor.execute(sql_query)
        rows = cursor.fetchall()
    except Exception as e:
        return f"SQL Error: {e}\nQuery was:\n{sql_query}"

    # Step 3: Convert result to natural language (grounded)
    result_prompt = f"""
    You are a database assistant for the 'My Backyard Zoo' database.

    Rules:
    - Only use the SQL Results provided below.
    - Do not add animals, plants, or facts that are not explicitly in the results.
    - If the results are empty, answer: "No data found in the zoo database."

    - When filtering by name, always use LOWER(name) = LOWER('X').
    - Only use the listed tables and columns.
    - Do not invent new columns or tables.
    - If the question is "who eats X" and X is an ANIMAL, join:
        FoodSources.prey_id = Animals.animal_id
    - If the question is "who eats X" and X is a PLANT, join:
        FoodSources.plant_id = Plants.plant_id
    - Never use Plants when filtering by an animal's name.
    - Always return ONLY a valid SQL query.


    Question: {question}
    SQL Results: {rows}

    Answer in one short sentence using ONLY the SQL Results.
    """
    answer_response = client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[{"role": "user", "content": result_prompt}]
    )
    return answer_response.choices[0].message.content.strip()

# Add zoo-themed emoji flavor
def themed_answer(answer: str, question: str) -> str:
    text = answer.lower()
    if "snake" in text:
        return f"🐍 {answer}"
    if "rabbit" in text or "hare" in text:
        return f"🐇 {answer}"
    if "fish" in text:
        return f"🐠 {answer}"
    if "frog" in text:
        return f"🐸 {answer}"
    if "gecko" in text or "lizard" in text:
        return f"🦎 {answer}"
    if "panda" in text:
        return f"🐼 {answer}"
    if "plant" in question.lower() or "tree" in question.lower() or "bamboo" in question.lower():
        return f"🌱 {answer}"
    # fallback panda
    return f"🐼 {answer}"

if __name__ == "__main__":
    print("🐼 Ask about your Zoo! (type 'quit' to exit)")
    while True:
        q = input("\n❓ Question: ")
        if q.lower() in ("quit", "exit"):
            break
        answer = ask_zoo(q)
        print("\n" + themed_answer(answer, q))
