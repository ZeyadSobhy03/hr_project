<div align="center">

# 👥 HR Management System

**A full-featured HR platform built with Flutter Web and Supabase.**
Employees, daily attendance, payroll, holidays, and role-based permissions, all enforced at the database level.

<br>

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)

![State](https://img.shields.io/badge/State-Bloc%20%2F%20Cubit-0B4F72?style=flat-square)
![Architecture](https://img.shields.io/badge/Architecture-Clean-0B4F72?style=flat-square)
![DI](https://img.shields.io/badge/DI-get__it%20%2B%20injectable-0B4F72?style=flat-square)
![Security](https://img.shields.io/badge/Security-Row%20Level%20Security-3FCF8E?style=flat-square&logo=supabase&logoColor=white)
![Responsive](https://img.shields.io/badge/UI-Responsive%20%7C%20RTL-F08A5D?style=flat-square)
![Platform](https://img.shields.io/badge/Platform-Web-blue?style=flat-square&logo=googlechrome&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)
![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)

</div>

---

## 📸 Screenshots

Every screen is fully responsive. The tables below show each page on **desktop** (1440 px) and on **mobile** (390 px).

### Responsive in action

<!-- Record a short GIF while resizing the browser window: the sidebar turns into a drawer and the cards stack -->
<p align="center">
  <img src="docs/responsive.gif" alt="Resizing the window from desktop to mobile" width="800">
</p>

### All screens

| Screen | 🖥️ Desktop | 📱 Mobile |
|:---|:---:|:---:|
| **🔐 Login** | <img src="docs/screenshots/desktop/login.png" alt="Login - desktop" width="520"> | <img src="docs/screenshots/mobile/login.png" alt="Login - mobile" width="200"> |
| **🧑‍💼 Employees** | <img src="docs/screenshots/desktop/employees.png" alt="Employees - desktop" width="520"> | <img src="docs/screenshots/mobile/employees.png" alt="Employees - mobile" width="200"> |
| **📅 Daily attendance** | <img src="docs/screenshots/desktop/attendance.png" alt="Attendance - desktop" width="520"> | <img src="docs/screenshots/mobile/attendance.png" alt="Attendance - mobile" width="200"> |
| **💰 Payroll** | <img src="docs/screenshots/desktop/payroll.png" alt="Payroll - desktop" width="520"> | <img src="docs/screenshots/mobile/payroll.png" alt="Payroll - mobile" width="200"> |
| **⚙️ General settings** | <img src="docs/screenshots/desktop/settings.png" alt="Settings - desktop" width="520"> | <img src="docs/screenshots/mobile/settings.png" alt="Settings - mobile" width="200"> |
| **🎉 Official holidays** | <img src="docs/screenshots/desktop/holidays.png" alt="Holidays - desktop" width="520"> | <img src="docs/screenshots/mobile/holidays.png" alt="Holidays - mobile" width="200"> |
| **👮 Users & permissions** | <img src="docs/screenshots/desktop/users.png" alt="Users - desktop" width="520"> | <img src="docs/screenshots/mobile/users.png" alt="Users - mobile" width="200"> |

### How the layout adapts

| Element | Wide screen | Narrow screen |
|---|---|---|
| **Navigation** | Fixed sidebar (from 900 px) | Top bar with a drawer menu |
| **Form cards** | Side by side (from 850 px) | Stacked, full width |
| **Filters and buttons** | One row | Wrap onto several rows |
| **Tables** | Fill the available width | Scroll horizontally, columns keep a readable width |
| **Text direction** | RTL (Arabic) | RTL (Arabic) |

---

## 📑 Table of contents

- [Screenshots](#-screenshots)
- [Features](#-features)
- [Security](#-security)
- [Payroll rules](#-payroll-rules)
- [Tech stack](#-tech-stack)
- [Project structure](#-project-structure)
- [Database overview](#-database-overview)
- [Getting started](#-getting-started)
- [Excel import formats](#-excel-import-formats)
- [Notes](#-notes)
- [Author](#-author)

---

## ✨ Features

| | Area | What it does |
|---|---|---|
| 🔐 | **Authentication** | Sign in with email or username. Inactive users are blocked. |
| 🧑‍💼 | **Employees** | Add, edit, and delete employees. Birth date and gender are filled in automatically from the Egyptian National ID. Searchable and paginated. |
| 📅 | **Daily attendance** | Pick a day, see every employee as present or absent, and mark them with one click. Edit check-in/out times, filter (all / present / absent), and mark everyone present in one action. |
| 📥 | **Import / export** | Import attendance records or absence lists from Excel. Export the daily sheet to Excel and PDF. Rejected rows are reported with row numbers and reasons. |
| 💰 | **Payroll** | Monthly payroll calculated on the server: attendance days, absences, overtime, late hours, deductions, and net salary. |
| ⚙️ | **General settings** | Weekly off days and the salary-day basis. |
| 🎉 | **Official holidays** | Holidays that are excluded from attendance and payroll calculations. |
| 👮 | **Users & permissions** | User groups with per-screen permissions (view / add / edit / delete). Users are created and deleted through a secure Edge Function. |

---

## 🛡️ Security

Hiding a button is not protection, so the rules live in Postgres:

- **Row Level Security** on every table. Policies call `has_permission(screen, action)`, which reads the user's group permissions.
- **Salary protection.** The `salary` column cannot be read directly. Salaries are returned only by `get_employee_salaries()` to users who have both employee and payroll access, and a trigger blocks salary changes from anyone else.
- **Privileged operations** (creating and deleting auth users) run in a Supabase **Edge Function**. The `service_role` key never reaches the client.
- **Attendance rules** (no records on weekly off days, holidays, or future dates) are enforced by database triggers.
- The UI only mirrors these permissions: buttons and columns are hidden for users who can't use them.

> ⚠️ Only the Supabase **anon key** is used in the app. Never put the `service_role` key in Flutter code.

---

## 🧮 Payroll rules

```
Expected working days = days in month (up to today) - weekly off days - official holidays
Absent days           = expected working days - attendance days
Daily rate            = salary / salary_days_basis        (default 30)
Hourly rate           = daily rate / shift hours
Late deduction        = late hours x hourly rate
Overtime pay          = overtime hours x hourly rate
Absence deduction     = absent days x daily rate
Net salary            = salary + overtime pay - (late deduction + absence deduction)
```

Late hours are measured against the employee's scheduled check-in, and overtime against the scheduled check-out. Absence is never stored: a working day without an attendance record counts as an absence.

---

## 🧰 Tech stack

| Layer | Tools |
|---|---|
| **Frontend** | Flutter Web, responsive layout, RTL |
| **State management** | flutter_bloc (Cubit) |
| **Dependency injection** | get_it + injectable |
| **Architecture** | Clean Architecture (data / domain / presentation per feature) |
| **Backend** | Supabase: Postgres, Auth, Row Level Security, Edge Functions |
| **Files** | `file_picker` and `excel` for import, `excel` and `pdf` for export |

---

## 🗂️ Project structure

```
lib/
 ├─ core/                  # theme, colors, shared widgets, errors, utils
 └─ presentation/
     └─ main_layout/
         └─ section/
             ├─ employees/
             ├─ attendance/
             ├─ general_settings/
             └─ ...        # each feature has data / domain / presentation

supabase/
 ├─ sql/                   # numbered migrations, run in order
 └─ functions/
     └─ manage-users/      # Edge Function: create / delete / reset password
```

Every feature follows the same flow:

```
Screen -> Cubit -> UseCase -> Repository -> Remote data source -> Supabase
```

Data sources translate Postgres errors into readable messages (`AppException`), so the UI never shows raw database errors.

---

## 🗄️ Database overview

**Tables:** `departments` · `user_groups` · `group_permissions` · `profiles` · `employees` · `settings` (single row) · `official_holidays` · `attendance`

**Views and functions:** `employees_lookup` · `attendance_details` · `get_daily_attendance` · `get_payroll` · `get_employee_salaries` · `import_absences` · `has_permission` · `get_login_email`

**Constraints worth knowing:** 11-digit phone, 14-digit unique national ID, hire date from 2008 onward, minimum age 20 (trigger), check-out after check-in.

---

## 🚀 Getting started

### Prerequisites

- Flutter SDK (Dart 3 or newer)
- A [Supabase](https://supabase.com) project
- [Supabase CLI](https://supabase.com/docs/guides/cli) (for the Edge Function)

### 1. Set up the database

In the Supabase **SQL Editor**, run the files in `supabase/sql/` in order: schema, RLS, functions, attendance, salary protection, then seed.

Before running the seed:

1. Go to **Authentication > Users > Add user** and create your admin (check **Auto Confirm User**).
2. Put that email in the seed file where it says `hr@example.com`.

### 2. Deploy the Edge Function

```bash
supabase login
supabase link --project-ref <your-project-ref>
supabase functions deploy manage-users
```

### 3. Configure the app

Create `env.json` in the project root (it is git-ignored):

```json
{
  "SUPABASE_URL": "https://xxxx.supabase.co",
  "SUPABASE_ANON_KEY": "your-anon-key"
}
```

The app reads them in `main.dart`:

```dart
await Supabase.initialize(
  url: const String.fromEnvironment('SUPABASE_URL'),
  anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
);
```

### 4. Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define-from-file=env.json
```

### Build for production

```bash
flutter build web --dart-define-from-file=env.json
```

---

## 📊 Excel import formats

**Attendance records**

| Employee name | Date | Check-in | Check-out |
|---|---|---|---|
| Mohamed Ahmed | 2026-11-02 | 09:05 | 17:00 |

**Absences** (name and date only)

| Employee name | Date |
|---|---|
| Sara Ali | 2026-11-02 |

Files must be `.xlsx`. Names must match existing employees. Dates accept `yyyy-MM-dd` or `dd/MM/yyyy`, and the first row can be headers or data.

---

## 📝 Notes

- The payroll formula (30-day basis, absences deducted at the daily rate) is a business decision. Change `salary_days_basis` in settings, or edit `get_payroll()`, to match your company's policy.
- Overnight shifts are not supported: check-out must be after check-in on the same day.
- Give the "Groups" permission to admins only, since it controls who can grant permissions.

---

## 👤 Author

**Your Name**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/your-profile)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/your-username)

---

<div align="center">

If you found this project useful, give it a ⭐

</div>
