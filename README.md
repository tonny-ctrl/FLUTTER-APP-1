# flutter_application_1

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Database-backed screens

The Profile, Orders, Categories, and Dashboard screens read from the
`carsale_db` tables through the PHP API in `backend/daystar_api`. Run the
`backend/daystar_api/migrations/001_api_tokens.sql` migration once before
logging in with the updated app:

```powershell
Get-Content -Raw backend\daystar_api\migrations\001_api_tokens.sql |
  & C:\xampp\mysql\bin\mysql.exe -u root -D carsale_db
```

For a fresh database, seed the showroom categories with:

```powershell
Get-Content -Raw backend\daystar_api\migrations\002_seed_car_categories.sql |
  & C:\xampp\mysql\bin\mysql.exe -u root -D carsale_db
```

To replace the previous SUV/Sedan/Hatchback categories on an existing database,
clear current car-category assignments, and install the new categories, run:

```powershell
Get-Content -Raw backend\daystar_api\migrations\003_replace_car_categories.sql |
  & C:\xampp\mysql\bin\mysql.exe -u root -D carsale_db
```

After the category migration, populate the catalog from the vehicle photos
already present in `C:\xampp\htdocs\daystar_api\carimages`:

```powershell
Get-Content -Raw backend\daystar_api\migrations\004_seed_vehicle_inventory.sql |
  & C:\xampp\mysql\bin\mysql.exe -u root -D carsale_db
```

The photo-only entries use indicative model years and Kenyan-market price
estimates; verify both against the actual vehicle before treating the entries
as sale listings. Mileage and vehicle specifications are left unspecified.

The API issues a 30-day bearer token at login. Categories, orders, favorites,
and activities only appear when corresponding records exist in the database.
Cars must have a `category_id` to be counted under a category.

Selecting an available car opens its details. Reserving it creates a
processing order, marks the car as reserved, and adds a dashboard activity in
one database transaction.
