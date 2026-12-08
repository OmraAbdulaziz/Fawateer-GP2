# Fawateer (فواتير)

A Zero-Touch digital receipt management system. The customer pays by card as usual, and a detailed receipt appears in the Fawateer mobile application by itself. AI categorizes the expense, finds the warranty and return deadlines, and reminds the customer before they pass.

Graduation Project 2, Information Systems Department, College of Computer and Information Sciences, Imam Mohammad Ibn Saud Islamic University.

| | |
|---|---|
| Course | IS 1483 (Graduation Project 2) |
| Group | M07 |
| Section | 076 |
| Semester | 1st semester 1448 AH (2026/2027) |
| Students | Omar Abdulaziz Saleh Alsalamah (445008567), Mohammed Naif Mohammed Aljaffan (445013121) |
| Supervisor | Dr. Mutlaq Aldajani |

## How It Works

```
Mock POS page ──► pos_db (invoice NEW)
   ──(Hub reads new invoices every 2 s)──► Hub: consent check, personal data removed, sensitive items encrypted
   ──(signed HTTP POST)──► Fawateer backend: Spring AI category and deadlines ──► fawateer_db
   ──(Firebase Cloud Messaging)──► mobile application (decrypts sensitive items on the phone)
```

The shops and the Hub are simulated: the Mock POS page creates invoices, and the Hub plays the neutral party (in real life, for example, ZATCA). Card linking with the bank is assumed: the demo customers' card tokens (PAR) are already registered in the Hub.

## Project Structure

| Folder | Part | Port |
|---|---|---|
| `backend/` | Fawateer backend: REST API, JWT security, Spring AI, push notifications, reminders | 8080 |
| `mobile/` | Fawateer mobile application (Flutter, Android) | — |
| `pos/` | Mock POS page (Spring Boot + Thymeleaf) | 8081 |
| `hub/` | Hub: polls the POS database, filters, encrypts and forwards invoices | 8082 |
| `database/` | PostgreSQL and pgAdmin (Docker Compose); schemas and sample data in `database/init/` | 5432, 5050 |
| `run-demo.ps1` | Starts all parts with one command on Windows | — |

## Required Software

| Software | Version |
|---|---|
| Java JDK | 21 |
| Docker Desktop (with Docker Compose) | Recent version (tested with Docker 29) |
| Flutter SDK | 3.41.7 (Dart 3.11) |
| Android SDK, with an emulator or a phone | Android 9 (API 28) or later |
| Maven | Not needed: each Java project includes the Maven wrapper (`mvnw`) |

The database runs in Docker (PostgreSQL 17, pgAdmin 9), so PostgreSQL does not need to be installed. Two free online services are also needed: a Gemini API key from Google AI Studio, and a Firebase project for push notifications.

## Configuration

No passwords, API keys or other secrets are included in the source code.

1. Copy `.env.example` to `.env` in the project root and replace each placeholder:

   | Variable | Value |
   |---|---|
   | `POSTGRES_USER`, `POSTGRES_PASSWORD` | Any user name and password for the local database |
   | `PGADMIN_EMAIL`, `PGADMIN_PASSWORD` | Login for pgAdmin (optional tool) |
   | `JWT_SECRET` | At least 32 random characters |
   | `GEMINI_API_KEY` | A free key from https://aistudio.google.com |
   | `HUB_INGEST_SECRET` | Any long random text (shared by the Hub and the backend) |
   | `FIREBASE_CREDENTIALS_PATH` | Path to the Firebase service-account JSON file (see step 2) |

2. Firebase (push notifications):
   - Create a free Firebase project and add an Android application with the package name `sa.edu.imsiu.fawateer`.
   - Download `google-services.json` and place it in `mobile/android/app/`. The mobile application does not build without this file.
   - In *Project settings → Service accounts*, generate a private key and set its path in `FIREBASE_CREDENTIALS_PATH`.

## Installation and Running

**1. Database.** From the project root:

```bash
docker compose --env-file .env -f database/docker-compose.yml up -d
```

The first start creates `pos_db`, `hub_db` and `fawateer_db` with the sample data. pgAdmin is available at http://localhost:5050.

**2. Backend, Mock POS page and Hub.** Run each in its own terminal (on Windows, use `.\mvnw`):

```bash
cd backend && ./mvnw spring-boot:run
cd pos && ./mvnw spring-boot:run
cd hub && ./mvnw spring-boot:run
```

Warranty reminders are sent every day at 09:00 (Riyadh time). For a demonstration, start the backend with `./mvnw spring-boot:run "-Dspring-boot.run.profiles=demo"` to check for reminders every 30 seconds.

**3. Mobile application.** Start an Android emulator, then:

```bash
cd mobile
flutter pub get
flutter run
```

On a real phone, connect the phone and the computer to the same Wi-Fi network and pass the computer's IP address:

```bash
flutter run --dart-define=API_BASE_URL=http://<computer-ip>:8080 --dart-define=HUB_BASE_URL=http://<computer-ip>:8082
```

**One command on Windows.** `run-demo.ps1` starts the database, the three servers, an emulator named `Pixel_8` and the mobile application:

```powershell
powershell -ExecutionPolicy Bypass -File run-demo.ps1
```

## Test Accounts

| Account | Password | Notes |
|---|---|---|
| `omar@example.com` | `Demo@1234` | Arabic, with many sample receipts |
| `mohammed@example.com` | `Demo@1234` | English, with a few receipts |

The Mock POS page (http://localhost:8081) and the Hub pages (http://localhost:8082) do not need a login.

## Trying the Zero-Touch Flow

1. Log in to the mobile application as `omar@example.com`, accept the consent screen, and allow notifications.
2. Open the Mock POS page, choose a shop and the customer *Omar Alsalamah*, add a few products (Al Shifa Pharmacy has sensitive items), and click **Create Invoice**.
3. Within a few seconds, the Hub forwards the invoice (see http://localhost:8082) and the phone receives a push notification. The receipt appears categorized, with its warranty or return countdown.
4. In `fawateer_db`, the sensitive item name is stored encrypted; the mobile application shows it in clear text.

## Tests

```bash
cd backend && ./mvnw test    # 24 tests
cd hub && ./mvnw test        # 5 tests
cd pos && ./mvnw test        # 2 tests
cd mobile && flutter test    # 10 tests
```

The backend also has an AI accuracy test that calls the real Gemini model with 20 bilingual sample receipts. It runs only when requested: `./mvnw test -Dtest=AiAccuracyTest -Dai.eval=true` (it needs the `.env` file and the database).

## Source Code Repository

GitHub: https://github.com/OmraAbdulaziz/Fawateer-GP2

Final code commit: `3664117b0ed8bd369e2897df1712af4b5193e261`
