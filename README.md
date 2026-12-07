# People Book (Lab 12)

Flutter app: randomuser.me (network) + shared_preferences (settings) + SQLite (favourites).

## First run
This zip has `lib/`, `test/`, `bin/` and `pubspec.yaml` only. Create the platform folders in place:

    flutter create . --project-name people_book
    flutter pub get
    flutter analyze
    flutter test
    flutter run

`flutter create .` keeps existing files. Then add this line inside `<manifest>` (above `<application>`) of
`android/app/src/main/AndroidManifest.xml`:

    <uses-permission android:name="android.permission.INTERNET"/>

## Commit with the part tags
    git init && git add pubspec.yaml analysis_options.yaml .gitignore bin test/fixtures README.md
    git commit -m "Part 1 setup" && git tag p1-setup
    git add lib/models lib/data/people_api.dart test/models_test.dart test/api_test.dart test/test_helpers.dart
    git commit -m "Part 2 models and API" && git tag p2-api
    git add lib/cubit/people_cubit.dart lib/screens/people_screen.dart lib/screens/person_details_screen.dart lib/widgets test/people_cubit_test.dart
    git commit -m "Part 3 people cubit" && git tag p3-cubit
    git add lib/data/settings_store.dart lib/cubit/settings_cubit.dart lib/screens/settings_screen.dart test/settings_store_test.dart
    git commit -m "Part 4 shared_preferences" && git tag p4-prefs
    git add -A
    git commit -m "Part 5 SQLite favourites" && git tag p5-sqlite
    git remote add origin <your lab repo> && git push --tags origin HEAD
