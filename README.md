# Zylu EMS – Employee Management System

// How To Connect::
  -[text](lib/app/config/app_config.dart) go tho this page and change the ip to yours 

A Flutter Employee Management System (EMS) frontend connected to a Laravel/PHP REST backend.

## Visual Language & Highlighting Rule

Built from the uploaded **Zylu** brand logo (`assets/images/zylu-logo-transparent.svg`), using matte obsidian `#111214`, crisp white `#FFFFFF`, and neutral surfaces.

**Emerald green highlighting (`#ECF9F2` surface, `#7FD1AA` border, `#12A164` accent bar)** is reserved exclusively for employees who satisfy **both** conditions:
1. Employment status is **Active**.
2. Joining date indicates **strictly more than 5 completed calendar years** of service (computed via exact Gregorian calendar arithmetic with leap-year handling).

## Running the App

```bash
flutter run
```

To override the API base URL without editing source code:
```bash
flutter run --dart-define=API_BASE_URL=https://api.yourdomain.com/api
```

To enable local sample fallback data when testing without the backend:
```bash
flutter run --dart-define=ENABLE_MOCK_FALLBACK=true
```

## Laravel API Contract

Base URL default: `http://192.168.1.13:8000/api` (configured in `lib/app/config/app_config.dart`).

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `GET` | `/api/getAllEmployees?page=1&per_page=10&search=&isActive=` | Paginated employee list (`isActive=active` / `inactive`; omitted for All) |
| `GET` | `/api/getEmployeeById/{id}` | Single employee details |
| `POST` | `/api/createEmployee` | Create employee (`emp_name`, `emp_email`, `emp_phone`, `emp_address`, `emp_designation`, `emp_joining_date`) |
| `PUT` | `/api/updateEmployee/?employeeId={id}` | Partial update (send any subset of the 6 `emp_*` fields) |
| `DELETE` | `/api/deleteEmployee/?employeeId={id}` | Delete employee |

Joining dates use `Y.m.d` format (e.g., `2016.12.30`).

## Verification

```bash
flutter analyze
flutter test
```
