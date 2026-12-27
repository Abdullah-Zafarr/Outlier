# Outlier: A Multi-Mode Solar Rarity Trivia Game

Outlier is a single-player web trivia game that rewards rare correct answers over obvious ones. Every prompt launches your spacecraft from **the Sun** — common answers stop at **Mercury**, mid-range picks reach **Earth**, rare answers fly past **Jupiter** and **Saturn**, and true Outliers reach **Pluto**.

Built for Web Technologies (Semester III), Department of Computer Science, NASTP Institute of Information Technology.

## Screenshots

![Outlier Landing Interface](assets/screenshots/interface.jpg)

![Outlier Mission Summary](assets/screenshots/result.jpg)

## Features

- **Six game modes (60 prompts total):** Mixed Dive (all topics shuffled) plus Geography, General Knowledge, Movies, Sports, and History (12 prompts each, including 20 clever prompts documented in `docs/CLEVER_QUESTIONS.md`).
- **Three difficulty levels:**
  - **Easy:** 25s timer, category hint, smart spell-check, `1.0x` multiplier.
  - **Medium:** 18s timer, no hints, smart spell-check, `1.25x` multiplier.
  - **Hard:** 12s timer, common answers halved, smart spell-check, `1.5x` multiplier.
- **Keep-trying gameplay & Enter-only autocorrect:** Invalid or duplicate answers let you keep guessing until the countdown expires, with zero-spoiler spell correction on Enter.
- **Hybrid Groq AI Rarity Judge + Self-Learning MySQL Cache:**
  - Seeded and cached answers are validated instantly in MySQL (~5ms).
  - Plausible unseen answers are evaluated server-side via the **Groq API** (`openai/gpt-oss-20b`), calibrated against existing MySQL rarity anchors (`10–99` scale), displayed with an **`AI VERIFIED`** badge and 1-line explanation, and automatically cached into MySQL (`source = 'ai'`) for future players.
  - Gracefully falls back to MySQL-only mode if no API key is configured or offline.
- **Six planetary rarity tiers (`10 pts = 1.0 AU`):**
  - **Mercury** (`10–29`) · **Venus** (`30–44`) · **Earth** (`45–54`) · **Jupiter** (`55–69`) · **Saturn** (`70–84`) · **Pluto · Outlier** (`85–99`)
- **Astronomical Solar System UI:** Dark obsidian & Light theme toggle, photorealistic NASA-style planet sprites, zoomed-in Sun-to-planet rocket launch animation with fiery thruster blast, Web Audio space synth, right-edge `AU` distance ruler, guest play, and optional player accounts with saved mission logs and leaderboards.

## Technology Stack

- **Frontend:** HTML5, CSS3 (Dark + Light themes), vanilla JavaScript (ES6 Canvas + Web Audio)
- **Backend:** PHP 8.2+ (`pdo_mysql`, `mbstring`, `json`, `session`, `curl`)
- **Database:** MySQL / MariaDB (`utf8mb4_unicode_ci`)
- **AI Integration:** Groq Chat Completions API (plain PHP `cURL`, strict JSON mode)

## Quick Start (PowerShell + XAMPP)

1. Run the launcher script from the project root:

   ```powershell
   .\start.ps1
   ```

   The script starts XAMPP MySQL if stopped, creates/migrates and seeds `outlier_db` if empty, and launches PHP's built-in server at `http://127.0.0.1:8080`.

2. *(Optional)* Enable the **Groq AI Rarity Judge**:
   - Get a free API key from https://console.groq.com/keys
   - Copy `config/ai.local.example.php` to `config/ai.local.php` (gitignored) and paste your key, **or** set the `OUTLIER_GROQ_API_KEY` environment variable.

3. Open `http://127.0.0.1:8080` in a browser.

## Manual XAMPP / Apache Setup

1. Copy this folder into `C:\xampp\htdocs\outlier`.
2. Start Apache and MySQL from the XAMPP Control Panel.
3. Import `database/schema.sql`, then `database/seed.sql` in phpMyAdmin (or run `C:\xampp\php\php.exe database/setup.php`).
4. Visit `http://localhost/outlier/`.

## Environment Variables (Optional)

Override defaults in `config/database.php` and `config/ai.php` with:

- `OUTLIER_DB_HOST` (default `127.0.0.1`)
- `OUTLIER_DB_PORT` (default `3306`)
- `OUTLIER_DB_NAME` (default `outlier_db`)
- `OUTLIER_DB_USER` (default `root`)
- `OUTLIER_DB_PASS` (default empty string)
- `OUTLIER_GROQ_API_KEY` (optional — enables AI rarity evaluation for unseen answers)
- `OUTLIER_GROQ_MODEL` (default `openai/gpt-oss-20b`)

## Reseeding the Question Bank

- Export standalone `database/seed.sql` and additive `database/add_clever_questions.sql`: `C:\xampp\php\php.exe database/setup.php --export-sql`
- Add missing modes, questions, answers, and aliases without wiping data (keeps players, sessions, and AI-cached answers): `C:\xampp\php\php.exe database/setup.php --sync`
- Rebuild questions and answers: `C:\xampp\php\php.exe database/setup.php --reseed`
- Drop and recreate all tables: `C:\xampp\php\php.exe database/setup.php --reset-all`

For live cloud MySQL (TiDB Cloud on Vercel), run `database/add_clever_questions.sql` in the SQL Editor (or run `php database/setup.php --sync` with `OUTLIER_DB_*` environment variables set). Vercel does not execute `database/setup.php` during deployment.

## Project Structure

```text
outlier/
├── index.html                        # Single-page shell, navbar, Solar Ruler, auth dialog
├── start.ps1                         # Local MySQL + PHP launcher
├── config/
│   ├── database.php                  # PDO MySQL connection helper
│   ├── ai.php                        # Groq AI config loader (env + local gitignored file)
│   └── ai.local.example.php          # Template for local Groq API key
├── database/
│   ├── schema.sql                    # Database schema (MariaDB 10.4+ / MySQL 8+)
│   ├── seed_data.php                 # 5 modes + Mixed Dive, 60 questions, rarity scores, aliases
│   ├── seed.sql                      # Generated phpMyAdmin-ready full SQL seed
│   ├── add_clever_questions.sql      # Idempotent additive SQL for the 20 clever questions
│   └── setup.php                     # Idempotent CLI schema, migration, sync, and seed runner
├── docs/
│   └── CLEVER_QUESTIONS.md           # Curated list of the 20 clever questions and anchors
├── backend/lib/
│   ├── Normalizer.php                # Accent, punctuation, and article normalizer
│   ├── AiRarityEvaluator.php         # Groq AI hybrid rarity judge + gibberish pre-filter
│   └── ScoringEngine.php             # Exact, alias, fuzzy matching, AI fallback + MySQL cache
├── api/
│   ├── bootstrap.php                 # Session setup and JSON helpers
│   ├── auth.php                      # Register, login, logout, session check
│   ├── modes.php                     # Modes, question counts, difficulty rules
│   ├── game.php                      # Start, answer (with retry), suggest, next, summary
│   └── profile.php                   # Saved player profile and leaderboard
└── assets/
    ├── img/                          # Transparent NASA-style planet & spacecraft PNG sprites
    ├── css/styles.css                # Obsidian Dark + Daylight Light astronomical theme
    └── js/
        ├── icons.js                  # Sleek SVG UI icons, mode emblems, planet badges
        ├── space.js                  # Solar System canvas, rocket launch camera, Web Audio synth
        ├── api.js                    # Fetch wrappers for PHP endpoints
        └── app.js                    # Views, timer, theme toggle, routing, keyboard handlers
```

## Out of Scope (v1)

Per the project proposal, live multiplayer, native mobile apps, and user-submitted questions are outside the first release.
