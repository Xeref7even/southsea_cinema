# Southsea Cinema

A Flutter app for the Southsea Cinema & Arts Centre. Customers can browse
the films that are showing, book tickets, check out, and look back at their
past bookings. The app is set up for Android only.

## Features

- Browse films loaded from a bundled JSON file, each with a poster, age
  rating, screening time and ticket price.
- Open a film, choose 1 to 5 tickets and add them to the basket.
- Review the basket, remove items, see the total and check out.
- Each checkout is saved as a numbered booking in a SQLite database on the
  device. Past bookings are listed under the basket, newest first.
- Fill in a customer profile on the settings page.
- Switch between dark mode and light mode. The choice is saved with shared
  preferences and kept when the app restarts.

## Platform

The app runs on Android only, because it saves bookings in a SQLite
database file on the device. Use an Android emulator or a physical Android
device. On any other platform the app shows a message asking you to run it
on Android instead.

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) with the Android
  toolchain set up.
- An Android emulator or device.
- Git.

### Clone

```bash
git clone https://github.com/Xeref7even/southsea_cinema.git
cd southsea_cinema
```

### Install dependencies

```bash
flutter pub get
```

### Run

Start an Android emulator or connect a device, then run:

```bash
flutter run
```

## Tests

Run the automated unit and widget tests with:

```bash
flutter test
```

These tests use an in-memory SQLite database and in-memory shared
preferences, so they do not need an Android emulator. Running the app
itself does need an Android emulator or device.

To measure test coverage, run `flutter test --coverage`. The report is
written to `coverage/lcov.info`.

### Test coverage

Measured with `flutter test --coverage`:

- Starting coverage: 95.9% (493 of 514 lines).
- Final coverage: 99.6% (516 of 518 lines).

The tests added to close the gap cover opening the real database file
with its sample bookings, choosing which app to start on each platform,
picking a ticket quantity, the Clear Basket button and closing the
navigation drawer. The only lines left untested are the two in `main()`,
which just calls `runApp(buildApp())`; the choice it makes is tested
through `buildApp()`.

## Project structure

- `lib/models/` holds the data classes: `Movie`, `BasketItem`, `Booking`
  and `UserSettings`.
- `lib/repositories/` holds the film list and the in-memory basket.
- `lib/database/` holds the SQLite database for saved bookings.
- `lib/views/` holds the home, film listing, basket and settings pages.
- `lib/widgets/` holds the reusable button, film card and navigation
  drawer.
- `lib/theme.dart` builds the dark and light themes.
- `assets/data/movies.json` lists the films, and `assets/images/` holds
  the posters.
- `test/` mirrors the folders in `lib/`.
