# App Name: SystemLeveler (Habit & Life RPG)

## 1. Description
An offline-first, gamified productivity app that functions as a hybrid habit tracker, to-do list, and note-taking tool. The UI is inspired by "Solo Leveling" / RPG interfaces. 
The core mechanic is the "21-Day Awakening." Users commit to habits to "level up." It features an interactive reward system and "System Guidance" notifications.

## 2. Architecture & Data Strategy (Offline-First)
- **Local Persistence:** Must utilize `drift` (SQLite) for the local database to ensure full functionality without internet.
- **Sync Engine:** Implement a "Local-First" approach. All CRUD operations happen on the local DB. Firebase Firestore serves as a remote backup/sync layer, triggered only when connectivity is detected.
- **Conflict Resolution:** Last-write-wins strategy for data conflicts between local and remote.

## 3. Theming & UX
- **Theme Engine:** Must support Light and Dark modes.
- **Dynamic Accents:** The app must have a "Persona" system (e.g., 'Warrior' for dark purple accents, 'Aesthetic' for pink accents). 
- **Constraint:** Switching between Light/Dark mode MUST preserve the active "Persona" accent colors. Use `ThemeExtension` for custom accent tokens.
- **Design Language:** Material 3, cybernetic/RPG aesthetic, custom borders, and "Quest-log" style layouts.

## 4. Feature Modules
- **Habit Engine:** Tracks the 21-day streak. Progress bars for each habit.
- **RPG Reward System:** Logic to calculate "EXP" and "System Alerts".
- **Task Manager & Notes:** Local CRUD operations for to-dos and daily journal entries.
- **Notification/Widgets:** Flutter home screen widgets tied to the local `drift` DB.

## 5. Technical Stack
- **Framework:** Flutter (Material 3).
- **State Management:** Riverpod (using `StateNotifierProvider` or `NotifierProvider`).
- **Local DB:** `drift` (SQLite).
- **Remote DB:** `firebase_firestore`.
- **Auth:** `firebase_auth`.

## 6. User Journey (RPG Flow)
1. **Login/Onboarding:** User chooses their "Persona" (this saves the theme accent).
2. **Dashboard:** The "System" screen shows daily quests (Tasks/Habits).
3. **Execution:** User clicks a habit. A "System Level-Up" animation triggers (or a gratifying UI change).
4. **Offline Use:** User goes offline. Edits persist locally. Internet restoration triggers a silent background sync.