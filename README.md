# Outlier: A Multi-Mode Trivia Game

Outlier is a single-player web trivia game that rewards rare correct answers over obvious ones. Players pick a mode and difficulty, type open-ended answers before the countdown ends, and receive points calculated on the server from each answer's rarity score.

Built for Web Technologies (Semester III), Department of Computer Science, NASTP Institute of Information Technology.

## Features

- Five game modes with independent question banks (40 questions total): Geography, General Knowledge, Movies, Sports, and History.
- Three difficulty levels:
  - **Easy:** 25s timer, category hint, generous typo forgiveness, `1.0x` multiplier.
  - **Medium:** 18s timer, no hints, light typo forgiveness, `1.25x` multiplier.
  - **Hard:** 12s timer, exact or alias match only, common answers halved, `1.5x` multiplier.
- Server-side validation and scoring in PHP (`PDO` + MySQL/MariaDB). Accepted answers never leave the database before submission.
- Guest play without registration, plus optional player accounts with saved statistics, round history, and a mode-filtered leaderboard.
- Responsive retro pixel-CRT deep-sea diving interface for desktop and mobile with animated ocean layers, bobbing/submerging pixel research boat (`1 point = 10 meters`), glowing bow searchlight, depth zone transitions, Web Audio sonar chimes, and keyboard navigation (`Enter` submits answers and advances; `Escape` closes dialogs).

## Technology Stack

- **Frontend:** HTML5, CSS3, vanilla JavaScript (ES6)
- **Backend:** PHP 8.2+ (`pdo_mysql`, `mbstring`, `json`, `session`)
- **Database:** MySQL / MariaDB (`utf8mb4_unicode_ci`)

## Quick Start (PowerShell + XAMPP)

1. Run the launcher script from the project root:

   ```powershell
   .\start.ps1
   ```

   The script starts XAMPP MySQL if stopped, creates and seeds `outlier_db` if empty, and launches PHP's built-in server at `http://127.0.0.1:8080`.

2. Open `http://127.0.0.1:8080` in a browser.

## Manual XAMPP / Apache Setup

1. Copy this folder into `C:\xampp\htdocs\outlier`.
2. Start Apache and MySQL from the XAMPP Control Panel.
3. Import `database/schema.sql`, then `database/seed.sql` in phpMyAdmin (or run `C:\xampp\php\php.exe database/setup.php`).
4. Visit `http://localhost/outlier/`.

## Environment Variables (Optional)

Override database defaults in `config/database.php` with:

- `OUTLIER_DB_HOST` (default `127.0.0.1`)
- `OUTLIER_DB_PORT` (default `3306`)
- `OUTLIER_DB_NAME` (default `outlier_db`)
- `OUTLIER_DB_USER` (default `root`)
- `OUTLIER_DB_PASS` (default empty string)

## Reseeding the Question Bank

- Export standalone `database/seed.sql` only: `C:\xampp\php\php.exe database/setup.php --export-sql`
- Rebuild questions and answers: `C:\xampp\php\php.exe database/setup.php --reseed`
- Drop and recreate all tables: `C:\xampp\php\php.exe database/setup.php --reset-all`

## Project Structure

```text
outlier/
├── index.html                  # Single-page shell and auth dialog
├── start.ps1                   # Local MySQL + PHP launcher
├── config/
│   └── database.php            # PDO MySQL connection helper
├── database/
│   ├── schema.sql              # Database schema (MariaDB 10.4+ / MySQL 8+)
│   ├── seed_data.php           # 5 modes, 40 questions, rarity scores, aliases
│   ├── seed.sql                # Generated phpMyAdmin-ready SQL seed
│   └── setup.php               # Idempotent CLI schema + seed runner
├── backend/lib/
│   ├── Normalizer.php          # Accent, punctuation, and article normalizer
│   └── ScoringEngine.php       # Exact, alias, fuzzy matching, rarity scoring
├── api/
│   ├── bootstrap.php           # Session setup and JSON helpers
│   ├── auth.php                # Register, login, logout, session check
│   ├── modes.php               # Modes, question counts, difficulty rules
│   ├── game.php                # Start, answer, next question, round summary
│   └── profile.php             # Saved player profile and leaderboard
└── assets/
    ├── css/styles.css          # Krillion-style deep-sea CRT theme and pixel UI
    └── js/
        ├── icons.js            # Pixel SVG emblems, creatures, companion, and UI icons
        ├── sea.js              # Canvas ocean depth camera, boat dive physics, sonar audio
        ├── api.js              # Fetch wrappers for PHP endpoints
        └── app.js              # Views, timer, routing, keyboard handlers
```

## Out of Scope (v1)

Per the project proposal, live multiplayer, real-time rarity updates from player submissions, native mobile apps, and user-submitted questions are outside the first release.
