<div align="center">

# 👥 HR Management System

### Employees, attendance and payroll in one fast, secure and responsive app, built with Flutter & Supabase

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Bloc](https://img.shields.io/badge/State-Bloc%2FCubit-6C63FF?style=for-the-badge)

</div>

---

## 📑 Table of Contents

- [📖 Overview](#-overview)
- [✨ Features](#-features)
- [🛡️ Security](#️-security)
- [🧮 Payroll Rules](#-payroll-rules)
- [🛠️ Tech Stack](#️-tech-stack)
- [🗂️ Project Structure](#️-project-structure)
- [🧭 Navigation & Layout](#-navigation--layout)
- [📱 Screens](#-screens)
- [🗄️ Database Design](#️-database-design)
- [📊 Excel Import Formats](#-excel-import-formats)
- [🚀 Getting Started](#-getting-started)

---

## 📖 Overview

The idea behind the app is simple: **set up your rules once, then let attendance and payroll follow them.** ⚡

| Step | What you do |
|:---:|---|
| 1️⃣ | Configure the **general settings**: weekly off days and the salary-day basis |
| 2️⃣ | Add the **official holidays** of the year |
| 3️⃣ | Create **user groups** and choose what each group can view, add, edit and delete |
| 4️⃣ | Create **users** and assign each one to a group |
| 5️⃣ | Register your **employees** with their work schedule and salary |
| 6️⃣ | Track **daily attendance**: mark who is present or absent, or import it from Excel 📥 |
| 7️⃣ | Review the monthly **payroll** report, calculated automatically 💰 |

---

## ✨ Features

- 🧩 **Feature-first Clean Architecture** (data / domain / presentation)
- 📱💻 **Fully responsive**: sidebar on wide screens, drawer on small ones, with Arabic **RTL** UI
- 🪪 **Egyptian National ID parsing**: birth date and gender are filled in automatically
- 📅 **Daily attendance**: pick a day, see everyone as present or absent, and mark them in one click
- ✅ **Bulk actions**: mark everyone present, or filter by present / absent
- 📥 **Excel import** for attendance records and for absences, with a per-row error report
- 📤 **Export** the daily sheet to Excel and PDF
- 💰 **Server-side payroll**: absences, late hours, overtime and net salary
- 🗓️ **Weekly off days and official holidays** that automatically affect attendance and payroll
- 🔐 **Per-screen permissions** (view / add / edit / delete) enforced in the database
- 💸 **Protected salaries**: they never reach the browser for users without payroll access
- 🔎 **Search and server-side pagination** on large tables
- 🚨 **Unified error handling** with `AppException` and readable Arabic messages

---

## 🛡️ Security

Hiding a button is not protection, so the rules live in Postgres:

| Layer | How it is protected |
|---|---|
| 🔒 **Row Level Security** | Enabled on every table. Policies call `has_permission(screen, action)`, which reads the user's group permissions. |
| 💸 **Salaries** | The `salary` column can't be read directly. `get_employee_salaries()` returns it only to users with both employee and payroll access, and a trigger blocks salary changes from anyone else. |
| 🔑 **Privileged actions** | Creating and deleting auth users runs in a Supabase **Edge Function**. The `service_role` key never reaches the client. |
| ⛔ **Attendance rules** | Database triggers reject records on weekly off days, holidays and future dates. |
| 🖥️ **The UI** | It only mirrors permissions: buttons and columns are hidden for users who can't use them. |

> ⚠️ Only the Supabase **anon key** is used in the app. Never put the `service_role` key in Flutter code.

---

## 🧮 Payroll Rules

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

- ⏰ Late hours are measured against the employee's scheduled check-in, overtime against the scheduled check-out.
- 🚫 Absence is never stored: a working day without an attendance record counts as an absence.

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| 🎨 UI | Flutter Web (Material), responsive, RTL |
| 🧠 State management | `flutter_bloc` (Cubit) |
| 💉 Dependency injection | `injectable` + `get_it` |
| ☁️ Backend / Database | Supabase (PostgreSQL, Auth, RLS, Edge Functions, RPC) |
| 🏛️ Architecture | Feature-first Clean Architecture |
| 📎 Files | `file_picker` and `excel` for import, `excel` and `pdf` for export |

---

## 🗂️ Project Structure

Each section is a self-contained feature with its own layers:

```
lib/
├── core/
│   ├── errors/                 # AppException (unified error handling)
│   ├── resources/              # colors, styles, shared widgets
│   └── utils/                  # formatters, national ID parser
└── presentation/
    └── main_layout/
        ├── main_layout.dart    # Sidebar / Drawer + page switching
        └── section/
            ├── employees/
            │   ├── data/
            │   │   ├── model/          # Employee, Department
            │   │   └── data_source/    # Supabase data source
            │   ├── domain/
            │   │   └── use_case/       # EmployeesUseCase
            │   └── presentation/
            │       ├── view/           # screen + cards + table
            │       └── view_model/     # EmployeesCubit + state
            ├── attendance/
            ├── payroll/
            ├── general_settings/
            ├── holidays/
            └── users/

supabase/
├── sql/                        # numbered migrations, run in order
└── functions/
    └── manage-users/           # Edge Function: create / delete / reset password
```

🔁 **Data flow:**

```
View  →  Cubit  →  UseCase  →  RemoteDataSource (Supabase)
  ↑                                      │
  └──────────── new State ◄──────────────┘
```

Errors from the data layer are wrapped in `AppException` (with a ready Arabic message) and shown to the user through the Cubit state.

---

## 🧭 Navigation & Layout

`MainLayout` provides the app shell:

- 🖥️ **Wide screens (≥ 900 px):** permanent sidebar.
- 📱 **Narrow screens (< 900 px):** the sidebar becomes a drawer opened from the app bar.
- 🧱 **Cards** sit side by side on wide screens and stack on narrow ones.
- 📋 **Tables** scroll horizontally on narrow screens instead of squeezing the columns.

| 🖥️ Wide | 📱 Mobile (Drawer) |
|:---:|:---:|
| <img src="docs/screenshots/desktop/layout.png" alt="Main layout - wide" width="520"> | <img src="docs/screenshots/mobile/layout.png" alt="Main layout - mobile" width="220"> |

<p align="center">
  <img src="docs/responsive.gif" alt="Resizing the window from desktop to mobile" width="800">
</p>

---

## 📱 Screens

Every screen is shown on desktop (left) and mobile (right).

### 🔐 1. Login

Sign in with an **email or a username** and a password. Invalid or empty fields show validation messages, and deactivated users can't sign in.

| 🖥️ Desktop | 📱 Mobile |
|:---:|:---:|
| <img width="1776" height="916" alt="image" src="https://github.com/user-attachments/assets/f9c20d82-170e-4242-b8bf-b93520702c9f" />
 | <img src="docs/screenshots/mobile/login.png" alt="Login - mobile" width="220"> |

---

### 🧑‍💼 2. Employees

Manage employee records, split into **basic data** and **work data**.

- 🪪 Typing the national ID fills the **birth date** and **gender** automatically
- ✅ Validation: 11-digit phone, 14-digit national ID, hire date from 2008, minimum age 20
- 🏢 Department, hire date, salary, and scheduled check-in / check-out
- 💸 The salary field and column appear **only** for users with payroll access
- ➕ Add · ✏️ Edit · 🗑️ Delete, each shown only if the user has that permission

| 🖥️ Desktop | 📱 Mobile |
|:---:|:---:|
| <img src="docs/screenshots/desktop/employees.png" alt="Employees - desktop" width="520"> | <img src="docs/screenshots/mobile/employees.png" alt="Employees - mobile" width="220"> |

---

### 📅 3. Daily Attendance

The most used screen. Pick a day and see **every employee** with their status.

- 🔘 A **Present / Absent** toggle per employee: *Present* records the scheduled times, *Absent* removes the record
- 🕒 Tap a time to **edit** check-in or check-out
- 🔎 Filter: **All · Present · Absent**, plus search by name or department
- ✅ **Mark all present** in one action
- 🏖️ Weekly off days and holidays are shown as such, with no actions
- 📥 Import attendance or absences from Excel · 📤 Export to Excel and PDF
- 📄 Server-side pagination

| 🖥️ Desktop | 📱 Mobile |
|:---:|:---:|
| <img src="docs/screenshots/desktop/attendance.png" alt="Attendance - desktop" width="520"> | <img src="docs/screenshots/mobile/attendance.png" alt="Attendance - mobile" width="220"> |

---

### 💰 4. Payroll

A monthly report calculated on the server for any month and year.

| Column | Meaning |
|---|---|
| 👤 Employee · 🏢 Department · 💵 Base salary | From the employee record |
| 📆 Attendance days · ❌ Absent days | Calculated from attendance, off days and holidays |
| ⏱️ Overtime hours · ⏳ Late hours | Compared with the scheduled check-in / check-out |
| ➕ Total overtime · ➖ Total deduction | Hours (and absences) converted to money |
| ✅ Net | `salary + overtime - deduction` |

A **print** button per row produces the employee's payslip.

| 🖥️ Desktop | 📱 Mobile |
|:---:|:---:|
| <img src="docs/screenshots/desktop/payroll.png" alt="Payroll - desktop" width="520"> | <img src="docs/screenshots/mobile/payroll.png" alt="Payroll - mobile" width="220"> |

---

### ⚙️ 5. General Settings

- 🗓️ **Weekly off days**: choose from one to three days (for example Friday and Saturday)
- 🔢 **Salary-day basis**: the number of days the salary is divided by to get the daily rate
- ✏️ Fields are read-only until you press **Edit**, then **Save** or **Cancel**

| 🖥️ Desktop | 📱 Mobile |
|:---:|:---:|
| <img src="docs/screenshots/desktop/settings.png" alt="Settings - desktop" width="520"> | <img src="docs/screenshots/mobile/settings.png" alt="Settings - mobile" width="220"> |

---

### 🎉 6. Official Holidays

Add the name and date of each official holiday of the year. Holidays are excluded from attendance and from the expected working days in payroll.

- ➕ Add · ✏️ Edit · 🗑️ Delete

| 🖥️ Desktop | 📱 Mobile |
|:---:|:---:|
| <img src="docs/screenshots/desktop/holidays.png" alt="Holidays - desktop" width="520"> | <img src="docs/screenshots/mobile/holidays.png" alt="Holidays - mobile" width="220"> |

---

### 👮 7. Users & Permissions

- 👥 **Groups:** name a group and tick what it can **view, add, edit and delete** on each screen
- 🧑‍💻 **Users:** full name, username, email, password and group
- 🔑 Users are created and deleted through a secure **Edge Function**, never from the client
- 🛑 Only admins can create, edit or delete admin users

| 🖥️ Desktop | 📱 Mobile |
|:---:|:---:|
| <img src="docs/screenshots/desktop/users.png" alt="Users - desktop" width="520"> | <img src="docs/screenshots/mobile/users.png" alt="Users - mobile" width="220"> |

---

## 🗄️ Database Design

Supabase (PostgreSQL) tables:

| Table | Purpose |
|---|---|
| 🏢 `departments` | Departments |
| 👮 `user_groups` | Permission groups (`is_admin` = full access) |
| 🔐 `group_permissions` | Per group and screen: `can_view`, `can_add`, `can_edit`, `can_delete` |
| 🧑‍💻 `profiles` | App users linked to `auth.users` (name, username, email, group) |
| 🧑‍💼 `employees` | Personal and work data, salary, scheduled times |
| ⚙️ `settings` | A single row: weekly off days and salary-day basis |
| 🎉 `official_holidays` | Holiday name and date |
| 📅 `attendance` | One record per employee per day (check-in / check-out) |

Views and functions:

| Name | Purpose |
|---|---|
| 👁️ `employees_lookup` | Names and departments without salary or national ID |
| 👁️ `attendance_details` | Attendance joined with employee and department |
| 🧮 `get_payroll` | Monthly payroll calculation |
| 📅 `get_daily_attendance` | Every employee with a status for one day |
| 💸 `get_employee_salaries` | Salaries, only for users with payroll access |
| 📥 `import_absences` | Atomic absence import |
| 🔑 `has_permission` | The permission check used by every RLS policy |
| 🪪 `get_login_email` | Resolves a username to an email at sign-in |

Constraints worth knowing: 11-digit phone, unique 14-digit national ID, hire date from 2008 onward, minimum age 20 (trigger), check-out after check-in, and one attendance record per employee per day.

---

## 📊 Excel Import Formats

**Attendance records**

| Employee name | Date | Check-in | Check-out |
|---|---|---|---|
| Mohamed Ahmed | 2026-11-02 | 09:05 | 17:00 |

**Absences** (name and date only)

| Employee name | Date |
|---|---|
| Sara Ali | 2026-11-02 |

Files must be `.xlsx`. Names must match existing employees. Dates accept `yyyy-MM-dd` or `dd/MM/yyyy`, and the first row can be headers or data. Rejected rows are reported with their row number and the reason.

---

## 🚀 Getting Started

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

### 4. Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define-from-file=env.json
```

To build for production:

```bash
flutter build web --dart-define-from-file=env.json
```

---

<div align="center">

Made with ❤️ using Flutter

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/your-profile)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/your-username)

</div>
