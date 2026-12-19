# SystemLeveler — Habit & Life RPG

An offline-first, gamified productivity app (hybrid habit tracker, to-do list, and
note-taking tool) with a **Solo Leveling / RPG** interface. Built with Flutter +
Material 3, Riverpod, drift (SQLite), and Firebase sync.

## Core mechanics
- **21-Day Awakening** — commit to habits, build streaks, "awaken" at 21 days.
- **RPG Reward System** — EXP, levels, badges (Week Warrior, Awakened, Level 5/10, Task Master…).
- **System Guidance** — level-up popups + reward toasts (dopamine hits).
- **Persona Theming** — Warrior (blue), Mage (purple), Rogue (violet), Paladin (gold), Aesthetic (cyan).
- **Offline-First** — all writes hit the local drift DB; Firebase syncs when online (last-write-wins).
- **Light/Dark mode** preserves the active Persona accent via a custom `ThemeExtension`.

## Tech stack
| Layer | Choice |
|-------|--------|
| Framework | Flutter (Material 3) |
| State management | Riverpod (`StateNotifierProvider`) |
| Local DB | drift (SQLite) via `sqlite3_flutter_libs` |
| Remote DB | Firebase Firestore + Firebase Auth |
| Connectivity | `connectivity_plus` |
| Utilities | `uuid`, `intl`, `equatable`, `google_fonts`, `lottie`, `animate_do` |

## Project structure
```
lib/
  main.dart                      # Entry point + theme/router
  core/
    database/
      app_database.dart          # Drift database (singleton)
      tables/{habits,tasks,notes}.dart   # Drift table definitions
      daos/{habit,task,note}_dao.dart    # Data access objects
    theme/
      persona.dart               # PersonaTheme (ThemeExtension) + accent colors
      app_theme.dart             # Material 3 theme builder (light/dark)
  models/
    player.dart                  # RPG profile: level, EXP, persona, awakenings
    habit.dart                   # Habit model (21-day streak, awakened)
    task.dart                    # Task model (priority, EXP)
    note.dart                    # Note/journal model
    reward.dart                  # Badge definitions + catalog
  providers/
    theme_provider.dart          # Dark mode + Persona selection
    player_provider.dart         # EXP/level logic
    habit_provider.dart          # Habit CRUD + streak toggling
    task_provider.dart           # Task CRUD + EXP + rewards
    note_provider.dart           # Note CRUD
    reward_provider.dart         # Badge evaluation + pending toasts
    sync_provider.dart           # Local-first Firebase sync engine
  screens/
    onboarding_screen.dart       # Persona + name selection (Awakening)
    system_dashboard.dart        # SYSTEM screen: EXP bar, quests, tasks
    notes_screen.dart            # Daily journal / notes
  widgets/
    exp_bar.dart                 # RPG EXP progress bar
    habit_card.dart              # Streak + 21-day progress card
    task_card.dart               # Priority-tinted task card
    persona_chip.dart            # Persona accent indicator
    level_up_popup.dart          # Full-screen level-up celebration
    reward_toast.dart            # Badge-unlocked toast
```

## Setup

1. **Install Flutter** (if not already): https://docs.flutter.dev/get-started/install
2. **Enable desktop/mobile** as desired:
   ```bash
   flutter config --enable-windows-desktop   # or --enable-macos-desktop / --enable-linux-desktop
   ```
3. **Get dependencies**:
   ```bash
   flutter pub get
   ```
4. **Generate drift DAO code**:
   ```bash
   flutter pub run build_runner build
   ```
5. **Configure Firebase** (optional, for sync):
   - Add your `google-services.json` (Android) / `GoogleService-Info.plist` (iOS)
   - Run `flutterfire configure` if you have the Firebase CLI
   - The app calls `Firebase.initializeApp()` in `main()` — it will work in offline/local-only mode without Firestore configured.
6. **Run**:
   ```bash
   flutter run
   ```

## Offline-first behavior
- All habit/task/note writes go to the local drift DB immediately — works fully offline.
- Streaks, EXP, level-ups, and rewards compute locally.
- When `connectivity_plus` detects a connection and a Firebase user is signed in, `sync_provider` pushes changes to Firestore using last-write-wins.

## Persona accents (preserved across Light/Dark)
| Persona | Accent |
|---------|--------|
| Warrior | Glowing system blue |
| Mage | Arcane purple |
| Rogue | Shadow violet |
| Paladin | Holy gold |
| Aesthetic | Moonlight cyan |

Switching Light/Dark mode keeps the active Persona's colors because `PersonaTheme` is a `ThemeExtension` applied on top of the Material 3 color seed.

## Data stored
Everything is stored locally on the device (drift SQLite in the app documents directory). No data leaves the device unless you sign in and enable Firebase sync.

---
Built for offline-first gamified productivity. 🎮