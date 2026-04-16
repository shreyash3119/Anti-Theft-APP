# Anti-Theft IoT Project

An IoT anti-theft system with a Flutter client, a FastAPI backend, and Supabase for authentication, storage, and realtime event updates.

## Overview

This project is built around three pieces:

- `antitheft_frontend`: Flutter app for user sign-in, device claiming, device monitoring, and viewing theft/security events.
- `antitheft_backend`: FastAPI service that validates users and devices, exposes device APIs, and writes heartbeat/event data to Supabase.
- `Supabase`: Handles auth, database access, and realtime streaming for device events.

## Current Features

- User sign up and sign in with Supabase Auth
- Claim a device using `device_id` and `device_secret`
- View all devices owned by the logged-in user
- View device details and recent events
- Device heartbeat endpoint for online/offline tracking
- Device event ingestion endpoint for IoT hardware
- Admin endpoint to create a device and generate its secret
- Realtime event updates in the Flutter device detail page

## Project Structure

```text
Anti-Theft IOT Project/
|-- antitheft_backend/
|   |-- requirements.txt
|   `-- src/
|       |-- main.py
|       |-- config.py
|       |-- device_service.py
|       |-- supabase_client.py
|       `-- routers/
|-- antitheft_frontend/
|   |-- lib/
|   |   |-- main.dart
|   |   |-- pages/
|   |   `-- services/
|   `-- pubspec.yaml
`-- projectImages/
```

## Tech Stack

- Frontend: Flutter, Dart, `supabase_flutter`, `http`
- Backend: FastAPI, Uvicorn, Supabase Python SDK, `bcrypt`
- Backend auth/data store: Supabase Auth + PostgREST
- Realtime updates: Supabase realtime stream on the `events` table

## Backend Setup

1. Create and activate a Python virtual environment.
2. Install dependencies:

```bash
pip install -r antitheft_backend/requirements.txt
```

3. Create a `.env` file for the backend with:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
SUPABASE_ANON_KEY=your_anon_key
ADMIN_HEADER_KEY=your_admin_header_key
```

4. Start the API server:

```bash
uvicorn src.main:app --reload
```

Run that command from `antitheft_backend/`.

## Frontend Setup

1. Install Flutter dependencies:

```bash
flutter pub get
```

2. Run the app:

```bash
flutter run
```

Run those commands from `antitheft_frontend/`.

## Important Configuration Notes

- The Flutter app currently contains hardcoded Supabase credentials in `antitheft_frontend/lib/main.dart`.
- The Flutter backend base URL is currently hardcoded to `http://10.0.2.2:8000` in `antitheft_frontend/lib/services/backend_service.dart`.
- `10.0.2.2` is correct for the Android emulator. For physical devices, web, Windows, or macOS, update it to the correct host IP or domain.
- For production, move secrets and URLs into safer environment-based configuration.

## Expected Supabase Tables

The code expects at least these tables:

### `devices`

Suggested fields used by the app/backend:

- `id`
- `name`
- `owner_uid`
- `phone_numbers`
- `device_secret_hash`
- `is_armed`
- `last_seen`
- `battery`
- `signal`
- `created_at`

### `events`

Suggested fields used by the app/backend:

- `id`
- `device_id`
- `type`
- `payload`
- `created_at`

## Main API Endpoints

### Public device-side endpoints

- `POST /api/heartbeat`
- `POST /api/events`

These require:

- `X-Device-Id`
- `X-Device-Secret`

### Authenticated user endpoints

- `GET /devices`
- `GET /device/{device_id}`
- `GET /device/{device_id}/status`
- `POST /admin/device/claim`

These require a valid Supabase JWT in the `Authorization: Bearer <token>` header.

### Admin endpoint

- `POST /admin/device`

This requires:

- `X-Admin-Key: <ADMIN_HEADER_KEY>`

## Typical Flow

1. Admin creates a device through `/admin/device`.
2. The backend returns a generated `device_id` and `device_secret`.
3. A user signs up or logs in through the Flutter app.
4. The user claims the device inside the app with that ID and secret.
5. The IoT device sends heartbeats and security events to the backend.
6. The user monitors device status and events from the app.

## Screenshots

If you want to include UI previews in GitHub, these images are already in the repo:

![App Screenshot 1](projectImages/Screenshot%20(359).png)
![App Screenshot 2](projectImages/Screenshot%20(360).png)

## Known Gaps

- The Flutter app calls arm/disarm and alarm endpoints from `backend_service.dart`, but matching FastAPI routes are not present in the current backend source.
- Some frontend configuration is hardcoded, which is fine for local development but should be cleaned up before deployment.

## Future Improvements

- Add arm/disarm/alarm backend routes
- Add database schema or migration files
- Add ESP32 or hardware firmware code to the repository
- Add tests for backend routes and Flutter flows
- Move frontend secrets and URLs into environment-based config

## License

No license file is currently included in this repository.
