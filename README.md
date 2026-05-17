# Login Signup

A Flutter app with email/password **login** and **sign up**, powered by [Supabase](https://supabase.com) Auth. Dark UI, combined auth screen, email confirmation flow, and a simple dashboard after sign-in.

## Features

- Login and sign up on one screen (toggle between modes)
- Supabase authentication (email + password)
- Email confirmation dialog when confirmations are enabled
- Duplicate-email detection on sign up
- Session persistence (returns to dashboard if already logged in)
- Logout from the dashboard

## Prerequisites

Install these before cloning:

| Tool | Purpose |
|------|---------|
| [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.8+) | Build and run the app |
| [Git](https://git-scm.com/) | Clone the repository |
| [Supabase](https://supabase.com) account | Auth backend (free tier is fine) |

**Optional (by platform):**

- **Chrome** — easiest way to run on desktop (`flutter run -d chrome`)
- **Android Studio** — Android emulator or physical Android device
- **Xcode** (macOS only) — iOS simulator or device

Check your setup:

```bash
flutter doctor
```

Fix anything marked with `✗` before continuing.

---

## 1. Clone the repository

```bash
git clone https://github.com/delwar03/flutter-login-signup.git
cd login-signup
```

Replace the URL with your actual GitHub repo URL after you publish it.

---

## 2. Set up Supabase

1. Go to [supabase.com](https://supabase.com) and create a project (or use an existing one).
2. Open **Authentication → Providers → Email** and ensure **Email** is enabled.
3. Open **Authentication → URL Configuration** and add your app URLs if you use web:
   - **Site URL:** `http://localhost:PORT` (use the port Flutter prints when you run on Chrome)
   - **Redirect URLs:** `http://localhost:**`, `http://127.0.0.1:**`
4. Copy credentials from **Project Settings → API** (or **API Keys**):
   - **Project URL** → `SUPABASE_URL`
   - **anon** (JWT) or **publishable** (`sb_publishable_...`) key → `SUPABASE_ANON_KEY`  
   Use the **publishable/anon** key only. Never commit the **service_role** or **secret** key.

**Development tip:** Under **Authentication → Settings**, you can turn off **Enable email confirmations** to skip the confirmation email during local testing. Turn it back on for production.

---

## 3. Configure environment variables

This project loads secrets from a `.env` file (not committed to Git).

```bash
# Windows (PowerShell)
copy .env.example .env

# macOS / Linux
cp .env.example .env
```

Edit `.env` and set your real values:

```env
SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
SUPABASE_ANON_KEY=your_anon_or_publishable_key_here
```

Save the file. **Do not commit `.env`** — it is listed in `.gitignore`.

---

## 4. Install dependencies

```bash
flutter pub get
```

---

## 5. Run the app

### Web (Chrome) — recommended for quick testing

```bash
flutter run -d chrome
```

---

## Project structure

```
lib/
├── main.dart                 # App entry, Supabase init, theme, routes
├── screens/
│   ├── auth_screen.dart      # Login / sign up UI
│   └── home_screen.dart      # Dashboard after login
├── services/
│   └── auth_service.dart     # Supabase auth calls
└── widgets/
    └── custom_text_field.dart
```
