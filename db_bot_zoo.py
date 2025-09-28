import json
from openai import OpenAI
import os
import sqlite3
from time import time

print("Running db_bot_zoo.py!")

fdir = os.path.dirname(__file__)
def getPath(fname):
    return os.path.join(fdir, fname)

# SQLITE
sqliteDbPath = getPath("aidb.sqlite")
setupSqlPath = getPath("setup.sql")
setupSqlDataPath = getPath("setupData.sql")

# Recreate db each run
if os.path.exists(sqliteDbPath):
    os.remove(sqliteDbPath)

sqliteCon = sqlite3.connect(sqliteDbPath) # create new db
sqliteCursor = sqliteCon.cursor()
with open(setupSqlPath) as setupSqlFile:
    setupSqlScript = setupSqlFile.read()
with open(setupSqlDataPath) as setupSqlDataFile:
    setupSQlDataScript = setupSqlDataFile.read()

sqliteCursor.executescript(setupSqlScript) # setup tables and keys
sqliteCursor.executescript(setupSQlDataScript) # seed data

def runSql(query):
    result = sqliteCursor.execute(query).fetchall()
    return result

# OPENAI
configPath = getPath("config.json")
with open(configPath) as configFile:
    config = json.load(configFile)

openAiClient = OpenAI(api_key = config["openaiKey"])
openAiClient.models.list() # ping models endpoint

def getChatGptResponse(content):
    stream = openAiClient.chat.completions.create(
        model="gpt-4o",
        messages=[{"role": "user", "content": content}],
        stream=True,
    )
    responseList = []
    for chunk in stream:
        if chunk.choices[0].delta.content is not None:
            responseList.append(chunk.choices[0].delta.content)
    result = "".join(responseList)
    return result

# Strategies based on the paper (zero-shot, single-domain double-shot)
commonSqlOnlyRequest = " Give me a sqlite select statement that answers the question. Only respond with sqlite syntax. If there is an error do not explain it!"
strategies = {
    "zero_shot": setupSqlScript + commonSqlOnlyRequest,
    "single_domain_double_shot": (
        setupSqlScript +
        " Which animals eat mice? " +
        "\\nSELECT pr.name AS predator\\nFROM FoodSources fs\\nJOIN Animals pr ON pr.animal_id = fs.predator_id\\nJOIN Animals prey ON prey.animal_id = fs.prey_id\\nWHERE prey.name = 'Mouse';\\n " +
        commonSqlOnlyRequest
    )
}

# Questions tailored to the Zoo
questions = [
    "Which predators eat rabbits?",
    "Which animals eat mice?",
    "What plants do geckos eat?",
    "Which predators eat more than one type of food?",
    "List all predators with the total number of distinct food sources.",
    "Which animals are herbivores?",
    "Which animals are carnivores?",
    "Which animals are omnivores?"
]

def sanitizeForJustSql(value):
    gptStartSqlMarker = "```sql"
    gptEndSqlMarker = "```"
    if gptStartSqlMarker in value:
        value = value.split(gptStartSqlMarker)[1]
    if gptEndSqlMarker in value:
        value = value.split(gptEndSqlMarker)[0]
    return value.strip()

for strategy in strategies:
    responses = {"strategy": strategy, "prompt_prefix": strategies[strategy]}
    questionResults = []
    print("########################################################################")
    print(f"Running strategy: {strategy}")
    for question in questions:
        print("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~")
        print("Question:")
        print(question)
        error = "None"
        sqlSyntaxResponse = ""
        queryRawResponse = "[]"
        friendlyResponse = ""
        try:
            prompt = strategies[strategy] + " " + question
            sqlSyntaxResponse = getChatGptResponse(prompt)
            sqlSyntaxResponse = sanitizeForJustSql(sqlSyntaxResponse)
            print("SQL Syntax Response:")
            print(sqlSyntaxResponse)
            queryRawResponse = str(runSql(sqlSyntaxResponse))
            print("Query Raw Response:")
            print(queryRawResponse)

            friendlyResultsPrompt = (
                'I asked a question "' + question + '" and the response was "' + queryRawResponse +
                '" Please, just give a concise response in a more friendly way? Please do not give any other suggestions or chatter.'
            )
            friendlyResponse = getChatGptResponse(friendlyResultsPrompt)
            print("Friendly Response:")
            print(friendlyResponse)
        except Exception as err:
            error = str(err)
            print(err)

        questionResults.append({
            "question": question,
            "sql": sqlSyntaxResponse,
            "queryRawResponse": queryRawResponse,
            "friendlyResponse": friendlyResponse,
            "error": error
        })

    responses["questionResults"] = questionResults
    with open(getPath(f"response_{strategy}_{int(time())}.json"), "w") as outFile:
        json.dump(responses, outFile, indent = 2)

sqliteCursor.close()
sqliteCon.close()
print("Done!")
