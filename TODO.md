# Film Review App Migration TODO

## Status: In Progress

### 1. [ ] Update pubspec.yaml
   - Rename package to riview_film
   - Update description

### 2. [x] Create this TODO.md

### 3. [ ] Models
   - Rename/Replace lib/models/game.dart → lib/models/film.dart
     - Game → Film class
     - platform → year (String)

### 4. [ ] Data
   - Rename/Replace lib/data/game_data.dart → lib/data/film_data.dart
     - gameList → filmList with film data

### 5. [ ] Widgets
   - lib/widgets/game_card.dart → film_card.dart

### 6. [ ] Screens (priority order)
   - lib/screens/home_screen.dart (uses gameList → filmList)
   - lib/screens/detail_screen.dart
   - lib/screens/favorite_screen.dart
   - lib/screens/search_screen.dart
   - lib/screens/profile_screen.dart
   - lib/screens/main_screen.dart
   - lib/screens/splash_screen.dart
   - Auth: signIn_screen.dart, signUp_screen.dart

### 7. [ ] Entry points
   - lib/main.dart (app name, routes, imports)

### 8. [ ] Other
   - lib/widgets/profile_info_item.dart if needed
   - Update all imports 'riview_game' → 'riview_film'

### 9. [ ] Assets (User)
   - Rename assets/images/game*.jpg → film*.jpg (provide film posters)

### 10. [ ] Test & Complete
    - flutter pub get
    - flutter run
    - Update README.md
    - attempt_completion

*Run `flutter pub get` after pubspec changes.*

