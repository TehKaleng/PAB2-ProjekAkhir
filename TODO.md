# Fix Profile Screen Bottom Warning (Lint Issues)

Status: [ ] Not started [x] Planned [ ] In progress [ ] Completed

## Steps:
1. [ ] Edit lib/screens/profile_screen.dart:
   - Add `@override` to `build()` method.
   - Replace deprecated `withOpacity()` with `withAlpha()`.
   - Load real `favoriteFilmCount` from SharedPreferences.
   - Add safe `File.existsSync()` check.
   - Add try-catch for data loading.

2. [ ] Edit lib/widgets/profile_info_item.dart:
   - Replace deprecated `withOpacity()`.

3. [ ] Run `flutter analyze` to verify no warnings in profile_screen.dart.

4. [ ] Test profile screen in app (navigate via bottom nav, check no bottom warnings).

## Notes:
- Fixes `annotate_overrides` and `deprecated_member_use` lints.
- Improves code robustness.

