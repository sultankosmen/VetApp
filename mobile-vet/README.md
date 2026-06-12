# VetAPP

Flutter mobile frontend for a veterinary clinic. Built with clean architecture, Material 3, and a teal/green theme.

## Features

- **Dashboard** — animal count, today's appointments, upcoming vaccinations, quick navigation
- **Animals** — list, detail (name, species, breed, age, ownerId), per-animal vaccination schedule
- **Appointments** — create, list, calendar (monthly/daily), filter by date
- **Vaccinations** — schedule, next due date, upcoming highlights
- **Notifications** — local reminders (appointments 1h before, vaccinations 1 day before)

## Project structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── helpers/
│   ├── services/notification_service.dart
│   ├── theme/
│   └── widgets/
├── features/
│   ├── animals/
│   ├── appointments/
│   ├── dashboard/
│   ├── settings/
│   ├── shell/
│   └── vaccinations/
├── models/
└── services/api_service.dart
```

## API

Base URL (Android emulator → host machine):

`http://10.0.2.2:5059/api`

| Method | Endpoint |
|--------|----------|
| GET | `/animals` |
| GET | `/animals/{id}` |
| GET | `/appointments` |
| POST | `/appointments` |
| GET | `/vaccinations` |
| GET | `/vaccinations?animalId={id}` |

Expected JSON fields use camelCase (`ownerId`, `dateTime`, `nextDueDate`, etc.). List responses may be a raw array or wrapped in `data` / `items`.

## Run

```bash
flutter pub get
flutter run
```

Use a running backend on port `5059` for live data. Without the API, screens show error states with retry.

## Packages

- `http` — REST API
- `table_calendar` — calendar UI
- `flutter_local_notifications` — local reminders
- `intl` — date formatting
- `timezone` — scheduled notifications
