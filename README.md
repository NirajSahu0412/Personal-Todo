# Personal To-Do App

A multi-user personal task manager. Every user signs in to their own account and can only ever see and change their own tasks. Built for the GetFly Technologies internship assignment.

| Part                   | Technology              |
| ---------------------- | ----------------------- |
| Mobile app (`mobile/`) | Flutter                 |
| Backend (`backend/`)   | Node.js with Express.js |
| Database               | MongoDB (via Mongoose)  |

## Key features

- **User accounts:** register, log in, log out. Each user has a separate account.
- **Task management:** create, view, edit and delete tasks; mark them complete or reopen them.
- **Task details:** title, description, priority (low / medium / high) and due date/time.
- **Task overview:** Pending, Upcoming, Overdue and Completed views with live counts, plus search (title and description) and a priority filter.
- **Profile:** view and update name and phone, and change password.
- **Privacy:** tasks are scoped to their owner in the backend on every operation.

## Repository layout

```
backend/                 Express API
  src/config/            Environment loading and validation
  src/models/            Mongoose models: User, Task
  src/middleware/        JWT auth, request validation, error handler
  src/controllers/       Auth, profile and task logic
  src/routes/            /api/auth, /api/profile, /api/tasks
mobile/                  Flutter app
  lib/core/              API client, router (go_router), theme, token storage
  lib/data/              Models and repositories (the only code that talks to the API)
  lib/blocs/             AuthBloc, TaskBloc, ProfileBloc (event / state / bloc)
  lib/presentation/      Screens and widgets
docs/screenshots/        Add your app screenshots here
```

## Setup

### Prerequisites

- Node.js 22 or newer
- MongoDB running locally (`mongodb://127.0.0.1:27017`)
- Flutter SDK (Dart 3.3 or newer) with an Android emulator or device

### 1. Backend

```bash
cd backend
npm install
cp .env.example .env        # then edit .env
npm run dev
```

The API listens on `http://localhost:5000`. Check it with `GET /health`.

**Environment variables** (`backend/.env`, never commit real values):

| Variable         | Required | Description                                                                |
| ---------------- | -------- | -------------------------------------------------------------------------- |
| `MONGODB_URI`    | yes      | MongoDB connection string, for example `mongodb://127.0.0.1:27017/todo_db` |
| `JWT_SECRET`     | yes      | Long random string used to sign tokens                                     |
| `PORT`           | no       | Defaults to `5000`                                                         |
| `JWT_EXPIRES_IN` | no       | Token lifetime, defaults to `7d`                                           |
| `CORS_ORIGIN`    | no       | Allowed origins (comma separated) or `*` (default)                         |

### 2. Mobile app

This repository contains the Dart source, `pubspec.yaml` and tests. Generate the platform folders once, then install packages:

```bash
cd mobile
flutter create . --project-name personal_todo --org com.nior.todo
flutter pub get
```

Then run the app against your backend:

```bash
# Android emulator (default base URL is http://10.0.2.2:5000/api)
flutter run

# Physical device or iOS simulator: use your computer's LAN IP / localhost
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api
```

**Android setup notes**

- In `android/app/src/main/AndroidManifest.xml` make sure `<uses-permission android:name="android.permission.INTERNET"/>` is present, and for local development over plain HTTP add `android:usesCleartextTraffic="true"` to the `<application>` tag. Use HTTPS in production.
- `flutter_secure_storage` needs `minSdk` 23 or higher (set it in `android/app/build.gradle` or `build.gradle.kts` if your Flutter version defaults lower).

Run the unit tests with `flutter test`.

## App structure (mobile)

- **State management:** `flutter_bloc`. `AuthBloc` (session), `TaskBloc` (tasks, filters, summary counts, create / update / complete / delete) and `ProfileBloc` (profile update, password change). Each bloc has separate `*_event.dart` and `*_state.dart` files.
- **Routing:** `go_router` with a redirect driven by `AuthBloc`. Signed-out users can only reach `/login` and `/register`; signed-in users land on `/tasks`. Tasks and Profile live in a bottom-navigation shell (`StatefulShellRoute`), and the task form and change-password screens open on top of it.
- **Data layer:** repositories wrap the Dio client. The client attaches the token and signs the user out if the server answers `401` to an authenticated request.

## API overview

All `/api/tasks` and `/api/profile` routes require `Authorization: Bearer <token>`.

| Method             | Path                       | Purpose                                                                                                      |
| ------------------ | -------------------------- | ------------------------------------------------------------------------------------------------------------ |
| POST               | `/api/auth/register`       | Create account, returns `{ token, user }`                                                                    |
| POST               | `/api/auth/login`          | Sign in, returns `{ token, user }`                                                                           |
| GET / PUT          | `/api/profile`             | Get or update `name`, `phone`                                                                                |
| PUT                | `/api/profile/password`    | Change password (`currentPassword`, `newPassword`)                                                           |
| GET                | `/api/tasks`               | List own tasks. Query: `status` (`all`, `pending`, `upcoming`, `overdue`, `completed`), `priority`, `search` |
| GET                | `/api/tasks/summary`       | Counts for pending, completed, overdue, upcoming                                                             |
| POST               | `/api/tasks`               | Create (`title`, `description`, `priority`, `dueDate`)                                                       |
| GET / PUT / DELETE | `/api/tasks/:id`           | Read, edit, delete one of your tasks                                                                         |
| PATCH              | `/api/tasks/:id/completed` | Body `{ "completed": true \| false }` to complete or reopen                                                  |

Status meanings: **pending** = not completed (includes overdue), **upcoming** = not completed and due now or later, **overdue** = not completed and past due, **completed** = done.

## Screenshots

<p align="center">
  <img src="screenshots/Screenshot_20261216-145929.png" alt="Create Account" width="250" />
  <img src="screenshots/Screenshot_20261216-150122.png" alt="Login" width="250" />
  <img src="screenshots/Screenshot_20261216-150234.png" alt="Tasks" width="250" />
  <img src="screenshots/Screenshot_20261216-150218.png" alt="Task form" width="250" />
  <img src="screenshots/Screenshot_20261216-150323.png" alt="Profile" width="250" />
</p>
