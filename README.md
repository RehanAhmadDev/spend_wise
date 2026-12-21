# SpendWise

[![Flutter tests](https://github.com/RehanAhmadDev/spend_wise/actions/workflows/flutter-tests.yml/badge.svg)](https://github.com/RehanAhmadDev/spend_wise/actions/workflows/flutter-tests.yml)

**Personal finance** &nbsp; / &nbsp; Flutter · Provider · SQLite

Track income and expenses, filter transactions by date and compare spending with a monthly budget.

<img src="./docs/workflow.svg" width="640" alt="60% of a 50,000 budget spent, leaving 20,000">

*Illustrated workflow with sample data.*

## Code walkthrough

**Where does a saved expense show up in the budget?**

1. [Enter a transaction](lib/screens/add_transaction_screen.dart)
2. [Inspect local storage](lib/database/db_helper.dart)
3. [Trace category totals and budget usage](lib/providers/transaction_provider.dart)

## Run locally

Use a Flutter SDK with Dart 3.11 or a compatible later 3.x release. Connect an Android device or start an emulator.

```sh
git clone https://github.com/RehanAhmadDev/spend_wise.git
cd spend_wise
flutter pub get
flutter run
```

## Verification

The model tests check income and expense records, including fractional amounts. For a manual check, add income of 1,000 and an expense of 250 in the same date range. The balance should be 750.

[Read the test cases](test/widget_test.dart)

```sh
flutter test test/widget_test.dart
```

[More projects by Rehan Ahmad](https://github.com/RehanAhmadDev)
