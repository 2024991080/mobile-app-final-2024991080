# Pawan Kitchen

A Flutter recipe app. Browse recipes by category, search for meals, read the
full recipe, and save your favorites on the device.

Final project for Mobile App Design (Flutter), Semester 2026-2.

| | |
|---|---|
| **Name** | Pawan Khadka |
| **Student ID** | 2024991080 |
| **App name** | Pawan Kitchen |
| **Flutter version** | Flutter 3.47.4 • channel stable • https://github.com/flutter/flutter.git |

## Screenshots

| Home | Meal list | Recipe |
|:---:|:---:|:---:|
| <img src="screenshots/home.png" width="240" alt="Home screen with the category grid"> | <img src="screenshots/meal_list.png" width="240" alt="List of chicken meals"> | <img src="screenshots/meal_detail.png" width="240" alt="Recipe with picture and ingredients"> |

| Search | Favorites |
|:---:|:---:|
| <img src="screenshots/search.png" width="240" alt="Search results for pasta"> | <img src="screenshots/favorites.png" width="240" alt="Saved favorite meals"> |

## How to run the app

You need Flutter, an Android emulator, and an internet connection.

1. Download the project:

   ```
   git clone https://github.com/2024991080/mobile-app-final-2024991080.git
   cd mobile-app-final-2024991080
   ```

2. Start the Android emulator.

3. Install the packages and run the app:

   ```
   flutter pub get
   flutter run
   ```

## Features

- **Home:** all meal categories in a grid
- **Meal list:** the meals in one category
- **Recipe:** picture, category, country, ingredients and instructions
- **Search:** find meals by name
- **Favorites:** tap the heart to save a meal; it stays saved after the app is closed
- **Loading and errors:** a loading spinner, and an error message with a Retry button
- **About:** tap the info icon on Home

## Optional extensions (bonus)

- **Random Meal button:** the dice button on Home opens a random recipe
- **Pull-to-refresh:** pull down on the Home grid or a meal list to load it again

## Recipe data

Recipes and pictures come from [TheMealDB](https://www.themealdb.com).