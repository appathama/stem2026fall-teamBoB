## bob_quest

**Turn your to-do list into a quest.**
bob_quest is a fantasy-themed to-do list app built with Flutter. Your assignments are quests with due dates, and a nervous little guy named **Bob** reacts to your deadlines. Finish quests on time to earn XP and gems, buy gear for Bob, level up, and grow your kingdom.

Built for the CCNY App Development class (Fall 2026).

## Team

- [Name 1]
- [Name 2]
- [Name 3]

## Features

| Screen | What it does |
|---|---|
| **Login / Sign Up** | Create an adventurer on this device and log in. An animated, narrated story plays after you log in or sign up (it can be skipped or replayed from Home). |
| **Home** | Bob reminds you about your deadlines. His mood and speech bubble change with your workload. Shows your level, XP bar, gems, and "Bob's pep talk" (a quote from an API). |
| **Quests** | Add assignments with a due date, complete them, or delete them. Overdue quests are shown in red. |
| **Hero** | Bob wearing every piece of gear you have bought. |
| **Shop** | Spend gems on gear: Leather Boots, Iron Shield, Magic Wand, Golden Crown, Dragon Gem. |
| **Kingdom** | Buildings unlock as you level up (Cottage, Market, Library, Blacksmith, Castle). |

Your progress is saved on the device, so quests, XP, gems, and gear are still there when you reopen the app.

## How Bob's mood works

Every unfinished quest adds stress points. The closer the deadline, the more points:

| Unfinished quest is... | Stress points |
|---|---|
| Overdue | 6 |
| Due today | 2 |
| Due within 7 days | 1 |
| Due later | 0 |

Total stress decides Bob's mood: **0-1 calm**, **2-5 worried**, **6 or more overwhelmed**.

## Rewards

- Every quest is worth **20 XP** and **5 gems**.
- Quests finished **after** their deadline give **no reward**.
- Only **3 quests per day** give rewards, so you cannot farm gems by making up quests.
- Level = total XP / 50 + 1. Titles: Rookie, Adventurer (level 3), Hero (level 5), Legend (level 10).

## API

"Bob's pep talk" on the Home screen uses the free
[DummyJSON Quotes API](https://dummyjson.com/docs/quotes) (`https://dummyjson.com/quotes/random`).
The app sends a plain request with no personal data. If the internet or the API is down, Bob shows a backup quote instead of crashing. The code is in `lib/widgets/quote_card.dart`.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) installed.

```
cd bob_quest
flutter pub get
flutter run -d chrome --web-port=5000
```

Use the same `--web-port` every time. In Chrome, saved data belongs to the address (including the port), so a different port looks like a reset app.

## Project structure

```
lib/
  main.dart                 app start, theme, first screen
  models/                   plain data classes (Quest, ShopItem, Building, StoryPage)
  screens/                  one file per screen (login, story, main, home, quests, hero, shop, kingdom)
  widgets/                  small reusable pieces (BobView draws Bob + gear, QuoteCard calls the API)
assets/images/              Bob's moods and the gear pictures
```

## Packages

- `shared_preferences` - saves data on the device
- `http` - talks to the quote API

## Known limitations

- The login is stored **only on the device** and is **not real security** (the password is not encrypted). Do not use a real password. A real login would need a server, such as Firebase.
- One adventurer per device. "Reset everything" on the login screen deletes all saved data.
- The app cannot check that you really finished an assignment. The reward limits are there to keep that fair.

## Ideas for later

- More Kingdom features
- Reminders (notifications) when the app is closed
- Real accounts with a server