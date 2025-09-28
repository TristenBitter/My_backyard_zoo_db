# 🐾 My Backyard Zoo — Interactive Q&A

This is an optional interactive script (`ask_zoo.py`) that lets you type questions about your zoo in plain English. GPT generates SQL, runs it on your SQLite database, and summarizes the results.

---

## 1. Setup

Make sure you have:
- Python 3.9+
- Dependencies installed:
  ```bash
  pip install openai
  ```
- A valid `config.json` in the same folder, containing your API key:
  ```json
  { "openaiKey": "sk-..." }
  ```
- Your zoo database built by running:
  ```bash
  python db_bot_zoo.py
  ```

---

## 2. Run Interactive Zoo Q&A

Start the interactive script:
```bash
python ask_zoo.py
```

You’ll see:
```
Ask about your Zoo! (type 'quit' to exit)

❓ Question:
```

---

## 3. Try Example Questions

- `Which animals eat mice?`
- `Which predators eat rabbits?`
- `What plants do geckos eat?`
- `Which animals are omnivores?`
- `List all predators with the total number of distinct food sources.`

---

## 4. Exit

Type `quit` or `exit` to leave.

---
