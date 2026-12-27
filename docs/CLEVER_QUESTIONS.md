# Clever Questions Bank (`clever_v1`)

This document lists the 20 new prompts added to Outlier across the five existing modes (four prompts per mode), raising the question bank from 40 to 60 total prompts.

Each prompt includes 11–35 curated anchor answers spanning Common (`10–37`), Uncommon (`38–64`), Rare (`65–84`), and Outlier (`85–99`). MySQL validates these anchors instantly. When Groq AI is enabled, `AiRarityEvaluator` uses these anchors to calibrate rarity scores for any unseen valid player answer and caches the result back into MySQL.

## Tiers

| Tier | Score Range | Meaning |
| --- | --- | --- |
| Common | 10–37 | Obvious picks players name first |
| Uncommon | 38–64 | Solid mid-tier picks |
| Rare | 65–84 | Deeper cuts |
| Outlier | 85–99 | Obscure valid picks |

## Geography (`geography`)

### 1. Name a landlocked country

- **Hint:** Think Central Europe, Central Asia, South America, or microstates.
- **Common (10–37):** Switzerland (16), Austria (24), Nepal (22), Afghanistan (30), Mongolia (34), Kazakhstan (36)
- **Uncommon (38–64):** Bolivia (39), Paraguay (47), Czech Republic (42), Hungary (44), Ethiopia (48), Serbia (57), Bhutan (63)
- **Rare (65–84):** Laos (65), Uzbekistan (67), Moldova (76), Andorra (82), Vatican City (71)
- **Outlier (85–99):** Liechtenstein (86), San Marino (90), Lesotho (91), Eswatini (95)

### 2. Name a country whose name starts with the letter M

- **Hint:** Think island nations in the Indian or Pacific Ocean, or small European states.
- **Common (10–37):** Mexico (13), Morocco (23), Malaysia (26), Madagascar (34)
- **Uncommon (38–64):** Mongolia (40), Myanmar (45), Maldives (48), Malta (55), Mozambique (64), Mali (62), Monaco (58)
- **Rare (65–84):** Montenegro (70), Moldova (74), Malawi (79), Mauritius (81)
- **Outlier (85–99):** Mauritania (87), Micronesia (92), Marshall Islands (94)

### 3. Name a capital city that is NOT its country's largest city

- **Hint:** Think planned capitals built for government rather than population.
- **Common (10–37):** Washington, D.C. (16), Canberra (21), Ottawa (26), Brasilia (33), Ankara (37), Islamabad (31), New Delhi (28)
- **Uncommon (38–64):** Bern (44), Wellington (48), Abu Dhabi (41), Pretoria (56), Rabat (60), Hanoi (54)
- **Rare (65–84):** Abuja (71), Astana (68)
- **Outlier (85–99):** Dodoma (87), Naypyidaw (89), Belmopan (94), Yamoussoukro (96), Sucre (91)

### 4. Name a country that spans two continents

- **Hint:** Think Europe-Asia borders, Africa-Asia bridges, or overseas territories.
- **Common (10–37):** Russia (14), Turkey (17), Egypt (24)
- **Uncommon (38–64):** Kazakhstan (38), Indonesia (43), Azerbaijan (55), Georgia (58), Panama (46), Spain (52), United States (49), France (61)
- **Rare (65–84):** Denmark (67), Portugal (75), Chile (81), Greece (72), Italy (79)
- **Outlier (85–99):** Colombia (86), Yemen (88), Papua New Guinea (92)

## General Knowledge (`general-knowledge`)

### 5. Name a chemical element whose symbol does NOT match its English name

- **Hint:** Think Latin or German roots like Aurum, Ferrum, or Wolfram.
- **Common (10–37):** Gold (15), Silver (21), Iron (24), Sodium (32), Potassium (36)
- **Uncommon (38–64):** Copper (44), Lead (48), Mercury (52), Tin (63)
- **Rare (65–84):** Tungsten (76)
- **Outlier (85–99):** Antimony (92)

### 6. Name a mammal that does NOT live mainly on land

- **Hint:** Think marine mammals, freshwater species, or flying mammals.
- **Common (10–37):** Dolphin (14), Whale (18), Blue Whale (27), Bat (25), Seal (34)
- **Uncommon (38–64):** Sea Lion (41), Orca (39), Walrus (45), Otter (50), Sea Otter (54), Manatee (59), Narwhal (63), Platypus (57)
- **Rare (65–84):** Beluga Whale (66), Porpoise (71), Sperm Whale (68), Flying Fox (84)
- **Outlier (85–99):** Dugong (86), Amazon River Dolphin (90), Vaquita (95)

### 7. Name a recognized phobia (fear)

- **Hint:** Think Greek roots for fears of heights, water, crowds, or numbers.
- **Common (10–37):** Arachnophobia (14), Claustrophobia (18), Acrophobia (28), Agoraphobia (35)
- **Uncommon (38–64):** Hydrophobia (38), Trypophobia (41), Nyctophobia (49), Thalassophobia (45), Ophidiophobia (56), Aerophobia (53), Coulrophobia (62), Germaphobia (58)
- **Rare (65–84):** Hemophobia (65), Astraphobia (71), Cynophobia (69), Glossophobia (76), Megalophobia (74), Entomophobia (81), Pyrophobia (83)
- **Outlier (85–99):** Ornithophobia (88), Triskaidekaphobia (93)

### 8. Name a unit of measurement

- **Hint:** Try SI derived units, astronomy distances, or old imperial measures.
- **Common (10–37):** Meter (13), Kilogram (16), Second (22), Mile (25), Liter (27), Pound (30), Foot (32), Celsius (34)
- **Uncommon (38–64):** Watt (41), Volt (43), Ampere (47), Joule (50), Newton (48), Kelvin (53), Hertz (55), Ohm (59), Light-Year (57)
- **Rare (65–84):** Pascal (66), Candela (76), Mole (69), Lumen (72), Tesla (75), Knot (68), Parsec (83)
- **Outlier (85–99):** Furlong (86), Angstrom (89), Becquerel (93), Sievert (96)

## Movies (`movies`)

### 9. Name a movie with a one-word title

- **Hint:** Think classics, Pixar hits, or sci-fi and thriller single-word titles.
- **Common (10–37):** Titanic (14), Avatar (17), Inception (19), Interstellar (22), Jaws (25), Gladiator (28), Frozen (24), Rocky (30), Shrek (27), Joker (32), Up (35), Dune (36)
- **Uncommon (38–64):** Psycho (40), Alien (38), Coco (44), Parasite (42), Whiplash (48), Memento (53), Arrival (56), Gravity (51), Fargo (60), Moonlight (62), Scarface (46), Casablanca (49), Heat (64)
- **Rare (65–84):** Vertigo (67), Akira (71), Amelie (73), Metropolis (77), Sicario (75)
- **Outlier (85–99):** Rashomon (85), Stalker (87), Solaris (88), Primer (93), Incendies (91)

### 10. Name a movie where a main character is a robot, AI, or android

- **Hint:** Think sci-fi thrillers, animated robots, or indie AI dramas.
- **Common (10–37):** WALL-E (14), The Terminator (17), RoboCop (25), I, Robot (28), Transformers (22), Big Hero 6 (35)
- **Uncommon (38–64):** Ex Machina (41), Blade Runner (38), The Iron Giant (44), A.I. Artificial Intelligence (52), Her (49), Chappie (57), M3GAN (54), Alita: Battle Angel (63), The Wild Robot (61)
- **Rare (65–84):** Bicentennial Man (68), Short Circuit (74), Metropolis (78), Upgrade (76)
- **Outlier (85–99):** After Yang (92)

### 11. Name an actor who has played Batman, Spider-Man, or James Bond on film

- **Hint:** Remember classic 1960s stars, voice actors, or one-film Bonds.
- **Common (10–37):** Christian Bale (14), Robert Pattinson (19), Tom Holland (16), Tobey Maguire (20), Andrew Garfield (24), Daniel Craig (22), Sean Connery (29), Michael Keaton (32), Ben Affleck (27), Pierce Brosnan (36)
- **Uncommon (38–64):** Roger Moore (42), George Clooney (45), Val Kilmer (52), Timothy Dalton (61), Adam West (57)
- **Rare (65–84):** George Lazenby (75), Shameik Moore (71), Kevin Conroy (79), Will Arnett (83)
- **Outlier (85–99):** David Niven (93)

### 12. Name a movie based on a video game

- **Hint:** Think 90s adaptations, horror hits, or underrated indie picks.
- **Common (10–37):** The Super Mario Bros. Movie (14), Sonic the Hedgehog (18), A Minecraft Movie (22), Detective Pikachu (28), Mortal Kombat (31), Tomb Raider (34), Resident Evil (33), Uncharted (36)
- **Uncommon (38–64):** Five Nights at Freddy's (39), Gran Turismo (47), Warcraft (50), Assassin's Creed (48), Rampage (55), Silent Hill (58), Prince of Persia (53), Hitman (61), Need for Speed (56), Street Fighter (64)
- **Rare (65–84):** Max Payne (69), Doom (74)
- **Outlier (85–99):** Final Fantasy: The Spirits Within (88), Werewolves Within (93)

## Sports (`sports`)

### 13. Name a sport played with a racket or paddle

- **Hint:** Go beyond the big three: think walled courts, beaches, or historic games.
- **Common (10–37):** Tennis (12), Badminton (16), Table Tennis (20), Squash (29), Pickleball (33), Padel (37)
- **Uncommon (38–64):** Racquetball (48), Beach Tennis (64)
- **Rare (65–84):** Real Tennis (79), Soft Tennis (82), Paddle Tennis (74)
- **Outlier (85–99):** Basque Pelota (87), Crossminton (91), Frontenis (93), Rackets (86), Matkot (96), Touchtennis (90)

### 14. Name a city that has hosted the Summer or Winter Olympic Games

- **Hint:** Think smaller European or North American Winter host towns.
- **Common (10–37):** Paris (14), London (16), Tokyo (18), Beijing (21), Rio de Janeiro (24), Los Angeles (23), Athens (27), Sydney (29), Rome (33), Barcelona (35)
- **Uncommon (38–64):** Seoul (38), Atlanta (42), Montreal (44), Munich (43), Moscow (41), Berlin (40), Sochi (48), Vancouver (47), Salt Lake City (51), Stockholm (60), Helsinki (62), Melbourne (54), Mexico City (53), Amsterdam (58)
- **Rare (65–84):** Antwerp (67), Nagano (70), Lillehammer (78), Sapporo (74), Innsbruck (76), Turin (69), PyeongChang (68), Sarajevo (81), Calgary (66)
- **Outlier (85–99):** Chamonix (89), Lake Placid (86)

### 15. Name a football (soccer) player who has won the Ballon d'Or

- **Hint:** Think defenders, goalkeepers, or 1950s–1980s European legends.
- **Common (10–37):** Lionel Messi (11), Cristiano Ronaldo (13), Luka Modric (24), Karim Benzema (26), Rodri (29), Kaka (32), Ronaldinho (27), Zinedine Zidane (30), Ronaldo Nazario (31)
- **Uncommon (38–64):** Johan Cruyff (42), Franz Beckenbauer (49), Michel Platini (53), Marco van Basten (56), Fabio Cannavaro (54), Luis Figo (51), Michael Owen (58), Rivaldo (57), George Best (60), Lev Yashin (64), Andriy Shevchenko (63)
- **Rare (65–84):** Alfredo Di Stefano (68), Eusebio (66), Gerd Muller (69), Roberto Baggio (65), George Weah (67), Pavel Nedved (71), Hristo Stoichkov (78), Lothar Matthaus (76)
- **Outlier (85–99):** Stanley Matthews (85), Matthias Sammer (91), Oleg Blokhin (94)

### 16. Name a sport where players do NOT use a ball

- **Hint:** Think combat, winter ice sports, track field throws, or water events.
- **Common (10–37):** Swimming (15), Boxing (19), Ice Hockey (23), Badminton (25), Gymnastics (29), Wrestling (31), Fencing (36), Cycling (34)
- **Uncommon (38–64):** Archery (38), Rowing (42), Judo (45), Taekwondo (47), Figure Skating (44), Skiing (40), Weightlifting (46), Surfing (49), Karate (43), Curling (56), Diving (51), Pole Vault (59), Javelin Throw (61), Sumo (64)
- **Rare (65–84):** Speed Skating (67), Biathlon (75), Bobsleigh (72), Luge (79), Kendo (84)
- **Outlier (85–99):** Skeleton (88)

## History (`history`)

### 17. Name a country or empire that no longer exists

- **Hint:** Think 20th-century breakups, European duchies, or historical kingdoms.
- **Common (10–37):** Soviet Union (14), Ottoman Empire (18), Roman Empire (20), Yugoslavia (26), Czechoslovakia (30), British Empire (28), Austro-Hungarian Empire (36), Persian Empire (35), Mongol Empire (37), Mughal Empire (33)
- **Uncommon (38–64):** Byzantine Empire (39), Prussia (42), East Germany (44), Aztec Empire (46), Inca Empire (48), Holy Roman Empire (52), Carthage (57), Kingdom of Siam (64)
- **Rare (65–84):** Republic of Venice (67), Rhodesia (72), Gran Colombia (77), Polish-Lithuanian Commonwealth (75), Republic of Texas (69), Zaire (74), Abyssinia (83)
- **Outlier (85–99):** Kingdom of Hawaii (86)

### 18. Name a famous battle in world history

- **Hint:** Think ancient clashes, medieval turning points, or South Asian battles.
- **Common (10–37):** Battle of Waterloo (15), Battle of Gettysburg (20), Battle of Stalingrad (22), Battle of Normandy (24), Battle of Thermopylae (31), Battle of Hastings (33), Battle of Midway (37)
- **Uncommon (38–64):** Battle of Marathon (38), Battle of Trafalgar (44), Battle of the Somme (41), Battle of Verdun (46), Battle of Agincourt (52), Battle of Panipat (49), Battle of Bunker Hill (50), Battle of Cannae (62), Battle of Plassey (61), Battle of Austerlitz (64), Battle of Kursk (60)
- **Rare (65–84):** Battle of Actium (66), Battle of Gaugamela (69), Battle of Salamis (68), Battle of Tours (74), Battle of Lepanto (79), Battle of Sekigahara (83), Battle of Zama (81)
- **Outlier (85–99):** Battle of Yarmouk (86), Battle of Hattin (89)

### 19. Name a historical treaty, charter, or peace agreement

- **Hint:** Think ancient peace treaties, colonial accords, or climate pacts.
- **Common (10–37):** Treaty of Versailles (14), Magna Carta (19), Geneva Convention (25), Treaty of Paris (27), Paris Agreement (31), Kyoto Protocol (36)
- **Uncommon (38–64):** Camp David Accords (44), Treaty of Tordesillas (52), Treaty of Westphalia (55), Treaty of Ghent (58), Treaty of Guadalupe Hidalgo (64)
- **Rare (65–84):** Treaty of Brest-Litovsk (67), Treaty of Utrecht (72), Treaty of Nanking (74), Treaty of Waitangi (78), Treaty of Lausanne (71), Treaty of Sevres (76), Peace of Augsburg (83), Edict of Nantes (81)
- **Outlier (85–99):** Treaty of Verdun (85), Treaty of Kadesh (92)

### 20. Name a famous woman in history (before the year 2000)

- **Hint:** Think scientists, ancient rulers, educators, or trailblazers.
- **Common (10–37):** Cleopatra (13), Marie Curie (16), Joan of Arc (20), Queen Victoria (24), Rosa Parks (22), Amelia Earhart (26), Queen Elizabeth I (28), Florence Nightingale (31), Frida Kahlo (34), Anne Frank (29), Harriet Tubman (33), Mother Teresa (30), Helen Keller (36)
- **Uncommon (38–64):** Ada Lovelace (42), Catherine the Great (44), Jane Austen (39), Eleanor Roosevelt (46), Indira Gandhi (48), Rosalind Franklin (54), Sacagawea (52), Sojourner Truth (57), Grace Hopper (63), Hedy Lamarr (61)
- **Rare (65–84):** Emmeline Pankhurst (66), Wu Zetian (68), Boudica (69), Hatshepsut (73), Razia Sultana (71), Mary Wollstonecraft (75), Hypatia (82)
- **Outlier (85–99):** Fatima al-Fihri (86), Ching Shih (90)

## Deploying to the Database

Vercel hosts only the frontend and PHP API. It does not run `database/setup.php` when you push to GitHub, so you must update the database separately.

### Local XAMPP MySQL

Run the non-destructive sync command from the project root:

```powershell
C:\xampp\php\php.exe database/setup.php --sync
```

This adds missing modes, questions, answers, and aliases while keeping players, game sessions, and AI-cached answers intact.

### Live Cloud MySQL (TiDB Cloud on Vercel)

**Option A — SQL Editor (easiest):**
1. Open your TiDB Cloud cluster and launch the SQL Editor.
2. Select your Outlier database.
3. Paste and run `database/add_clever_questions.sql`.

**Option B — CLI sync:**
Set `OUTLIER_DB_HOST`, `OUTLIER_DB_PORT`, `OUTLIER_DB_NAME`, `OUTLIER_DB_USER`, and `OUTLIER_DB_PASS` in your terminal, then run:

```powershell
C:\xampp\php\php.exe database/setup.php --sync
```

Both options are safe to re-run and preserve players, leaderboards, and AI-cached answers.
