# Southsea Cinema

A Flutter app for the Southsea Cinema & Arts Centre. Customers can browse
the films that are showing, book tickets, check out, and look back at their
past bookings. Bookings are saved in a SQLite database on the device, so
they are still there after the app is closed and reopened. The app is set
up for Android only.

## Contents

- [Features](#features)
- [How to use the app](#how-to-use-the-app)
- [Platform](#platform)
- [Getting started](#getting-started)
- [How data is stored](#how-data-is-stored)
- [How the code is organised](#how-the-code-is-organised)
- [Tests](#tests)
- [Troubleshooting](#troubleshooting)
- [Packages used](#packages-used)
- [Known limitations](#known-limitations)

## Features

- **Film list:** films are loaded from a bundled JSON file and shown as
  cards with a poster, age rating, screening time and ticket price. A
  spinner shows while they load, and a message shows if they cannot load.
- **Film page:** each film has its own page with the full synopsis, the
  price per ticket and a dropdown to choose 1 to 5 tickets.
- **Basket:** lists each film added with its quantity and line price,
  the total number of tickets, a £1.00 service charge and the total to
  pay. Items can be removed one at a time, or the whole basket can be
  cleared.
- **Checkout and bookings:** checking out saves the basket as a numbered
  booking (starting from #2001) in a SQLite database, with each film saved
  as its own item row, then empties the basket. The booking and its items
  are saved in one transaction, so if anything fails nothing is saved, the
  basket is kept and an error is shown.
- **Past bookings:** every saved booking is listed under the basket,
  newest first, with its number, total and date. Each item is listed with
  its quantity, price per ticket and line total, followed by the service
  charge. Bookings saved before items were added keep their one-line
  summary.
- **Profile:** the settings page has a form for a name and email address
  and a switch for film news and offers.
- **Light and dark mode:** a switch on the settings page changes the whole
  app between a dark and a light theme straight away. The choice is saved
  on the device and used the next time the app opens.
- **Navigation:** a side drawer links the Home, My Basket and My Settings
  pages.

## How to use the app

1. On the home page, scroll through the films and tap **Book Tickets** on
   the one you want.
2. Choose how many tickets you want from the dropdown and tap
   **Add To Order**.
3. Open the menu (☰) and go to **My Basket** to review your tickets.
4. Tap **Checkout**. You will see a message such as
   "Booking #2004 confirmed!", and the booking appears in
   **Past Bookings**.
5. To change the look of the app, open **My Settings** and turn on
   **Light mode**.

## Platform

The app runs on Android only, because it saves bookings in a SQLite
database file on the device, and the `sqflite` package does not support
web or desktop. Use an Android emulator or a physical Android device.

On any other platform, `buildApp()` in `lib/main.dart` shows a message
asking you to run the app on Android instead of starting the full app.

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) with the Android
  toolchain set up.
- Java 17 or 21 for the Android build (see
  [Troubleshooting](#troubleshooting)).
- An Android emulator or device.
- Git.
- Visual Studio Code with the Flutter extension is recommended.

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

If more than one device is connected, choose the emulator, for example:

```bash
flutter run -d emulator-5554
```

In VS Code you can instead pick the emulator in the bottom-right corner of
the window and press F5. While the app is running, press `r` in the
terminal for a hot reload or `R` for a full restart.

## How data is stored

### Films

The films are read from `assets/data/movies.json` when the home page
opens. Each film looks like this:

```json
{
  "id": "interstellar",
  "title": "Interstellar",
  "synopsis": "A team of explorers travel through a wormhole...",
  "ageRating": "12A",
  "screeningTime": "Today, 19:30",
  "ticketPrice": 9.50,
  "imagePath": "assets/images/interstellar.jpg"
}
```

`Movie.fromJson` turns each entry into a `Movie` object. A whole-number
price such as `8` is accepted and stored as `8.0`.

### Basket

The basket is kept in memory by `BasketRepository`, so it is emptied when
the app closes. Only completed bookings are saved.

### Bookings

Bookings are saved in a SQLite database called `cinema_data.db` on the
device. It has two tables. Each booking is one row in `bookings`:

| Column           | Type    | Notes                          |
| ---------------- | ------- | ------------------------------ |
| `id`             | INTEGER | Primary key, set automatically |
| `booking_number` | INTEGER | Shown to the customer          |
| `summary`        | TEXT    | For example "2 x Interstellar" |
| `total`          | REAL    | Total paid, incl. service      |
| `date`           | TEXT    | Format `dd/mm/yyyy hh:mm`      |

Each film in a booking is one row in `booking_items`, so one booking can
have many items:

| Column        | Type    | Notes                                  |
| ------------- | ------- | -------------------------------------- |
| `id`          | INTEGER | Primary key, set automatically         |
| `booking_id`  | INTEGER | Foreign key to `bookings(id)`          |
| `movie_id`    | TEXT    | The film's id when it was booked       |
| `movie_title` | TEXT    | The film's title when it was booked    |
| `unit_price`  | REAL    | Price per ticket, must be 0 or more    |
| `quantity`    | INTEGER | Number of tickets, must be more than 0 |

The title and price are copied into each item, so past bookings do not
change if the film list changes later. Foreign keys are turned on for
every connection with `PRAGMA foreign_keys = ON`, so an item cannot point
at a booking that does not exist. A booking and its items are saved in
one transaction: if any item fails, the whole booking is rolled back.

When the database is created for the first time, three sample bookings
(#2001 to #2003) are added so the Past Bookings list is not empty. Each
new booking gets the highest booking number so far plus one.

### Database versions and migration

The first version of the app only had the `bookings` table. The database
is now version 2. When the app opens a version 1 database that is already
on a phone, `onUpgrade` adds the `booking_items` table and leaves the
existing bookings alone, so nobody loses their past bookings. A brand-new
install runs `onCreate` instead, which creates both tables.

### Light or dark mode

The theme choice is saved with `SharedPreferencesAsync` under the key
`light_mode` (`true` for light, `false` for dark). If nothing is saved,
the app opens in dark mode.

## How the code is organised

```text
lib/
  main.dart            Starts the app and holds the light or dark mode
  constants.dart       App title, colours and the saved-setting key
  theme.dart           Builds the dark and light themes
  database/
    cinema_db.dart     SQLite database for saved bookings
  models/
    movie.dart         A film, with JSON conversion
    basket_item.dart   A film and a ticket quantity in the basket
    booking.dart       A saved booking, with database map conversion
    booking_item.dart  One film in a saved booking
    user_settings.dart The profile form values
  repositories/
    movie_repository.dart   Loads the films from the JSON file
    basket_repository.dart  The in-memory basket
  views/
    home_view.dart     The film list
    movie_listing.dart The page for one film
    basket_view.dart   The basket, checkout and past bookings
    settings_view.dart The profile form and light mode switch
  widgets/
    cinema_button.dart The app's button style
    movie_card.dart    The card shown for each film
    nav_drawer.dart    The side menu
test/                  Mirrors the folders in lib/
```

The pages never talk to the database or the JSON file directly. They go
through `CinemaDatabase`, `MovieRepository` and `BasketRepository`, which
keeps each class focused on one job and makes them easy to test.

## Tests

Run the automated unit and widget tests with:

```bash
flutter test
```

The tests do not need an Android emulator. Database tests use an in-memory
SQLite database from `sqflite_common_ffi`, and the light mode tests use
in-memory shared preferences. Running the app itself does need an Android
emulator or device.

The tests cover:

- **Models:** creating films, bookings and basket items, and converting
  them to and from JSON or database maps.
- **Repositories:** loading the films and adding, removing and totalling
  basket items.
- **Database:** saving bookings, reading them newest first, working out
  the next booking number, adding the sample bookings to a new database
  file, saving a booking and its items in one transaction, rolling back
  when an item fails, the foreign key, and upgrading a version 1 database
  without losing its bookings.
- **Pages:** the film list, loading and error states, the film page and
  ticket dropdown, the basket, checkout, past bookings, a failed save
  keeping the basket, the settings form and the light mode switch.
- **Navigation:** the side drawer opening each page and closing.
- **Whole journeys:** booking films from the home page through to
  checkout.

### Test coverage

To measure test coverage, run:

```bash
flutter test --coverage
```

The report is written to `coverage/lcov.info`, which is ignored by Git.
With the Flutter Coverage extension installed, the Testing view in VS Code
shows the percentage for each folder and file.

- Starting coverage: 95.9% (493 of 514 lines).
- Final coverage: 99.6% (516 of 518 lines).

The tests added to close the gap cover opening the real database file
with its sample bookings, choosing which app to start on each platform,
picking a ticket quantity, the Clear Basket button and closing the
navigation drawer. The only lines left untested are the two in `main()`,
which just calls `runApp(buildApp())`; the choice it makes is tested
through `buildApp()`.

Coverage only shows which lines ran. Each test also checks real results,
such as exact totals and booking numbers, so changing the app's logic
makes at least one test fail.

## Troubleshooting

- **"The Java version used for the build is incompatible with Gradle":**
  the Android build needs Java 17 or 21. Install Java 21 and point Flutter
  at it with `flutter config --jdk-dir="<path to the JDK>"`.
- **"Android sdkmanager did not install NDK":** open Android Studio, go to
  SDK Manager, then SDK Tools, tick "Show Package Details" and install the
  NDK version named in the error.
- **The app shows "Android only" or asks for Developer Mode:** it is
  running on Windows or in a browser. Choose the Android emulator as the
  device and run it again.
- **The emulator shows as "offline":** close it, wait a few seconds and
  start it again. The first start can take a few minutes.

## Packages used

| Package                                 | Used for                   |
| --------------------------------------- | -------------------------- |
| `sqflite`                               | Saving bookings in SQLite  |
| `path`                                  | Building the database path |
| `shared_preferences`                    | Saving light or dark mode  |
| `sqflite_common_ffi` (tests)            | In-memory test database    |
| `shared_preferences_platform_interface` | In-memory test preferences |

## Known limitations

- The basket is not saved, so it is emptied if the app is closed before
  checkout.
- The profile form is not saved yet.
- Films and screening times come from a bundled file, so they cannot be
  updated without a new version of the app.
- Bookings made before version 2 have no item rows, so they only show
  their one-line summary.
