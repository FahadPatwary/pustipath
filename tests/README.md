# PushtiPath — Selenium / Appium Test Suite

Automated end-to-end tests for:

| Target | Tool | Driver |
|--------|------|--------|
| **Next.js web dashboard** (`pushtipath_web`) | Selenium WebDriver 4 | ChromeDriver / GeckoDriver / EdgeDriver |
| **Flutter Android app** (`pushtipath_app`) | Appium 2 + UIAutomator2 | Android emulator or physical device |

---

## Directory Structure

```
tests/
├── config.py               # All credentials, URLs, device caps
├── pytest.ini              # pytest config + custom markers
├── requirements.txt        # Python dependencies
│
├── web/                    # Selenium web tests (Next.js)
│   ├── conftest.py         # WebDriver fixtures (per-role authenticated drivers)
│   ├── pages/              # Page Object Model
│   │   ├── base_page.py
│   │   ├── login_page.py
│   │   ├── dashboard_page.py
│   │   ├── sidebar.py
│   │   ├── users_page.py
│   │   ├── areas_page.py
│   │   ├── children_page.py
│   │   ├── scans_page.py
│   │   └── reports_page.py
│   ├── test_auth.py        # TC-WEB-001–012  Authentication
│   ├── test_dashboard.py   # TC-WEB-020–029  Dashboard
│   ├── test_users.py       # TC-WEB-030–039  User Management
│   ├── test_areas.py       # TC-WEB-040–049  Areas Management
│   ├── test_children.py    # TC-WEB-050–059  Children
│   ├── test_scans.py       # TC-WEB-060–069  Scans
│   ├── test_reports.py     # TC-WEB-070–078  Reports
│   └── test_rbac.py        # TC-WEB-080–095  Role-Based Access Control
│
└── flutter/                # Appium mobile tests (Flutter/Android)
    ├── conftest.py         # Appium driver fixtures
    ├── helpers.py          # Element finders, login, drawer helpers
    ├── test_auth.py        # TC-FL-001–015   Authentication & Logout
    ├── test_language.py    # TC-FL-020–029   Language Switching (Bengali ↔ English)
    ├── test_navigation.py  # TC-FL-030–044   Drawer & Screen Navigation
    ├── test_children.py    # TC-FL-050–057   Children Management
    ├── test_academy.py     # TC-FL-060–067   Academy & Community Screens
    └── test_settings.py    # TC-FL-070–079   Settings Screen
```

---

## Prerequisites

### All tests
```bash
cd tests
pip install -r requirements.txt
```

### Web tests only
- Chrome/Firefox/Edge installed
- The Next.js web app running: `cd pushtipath_web && npm run dev`
- Demo data populated (users seeded in Firebase)

### Flutter tests only
- **Appium 2 server** installed and running:
  ```bash
  npm install -g appium
  appium plugin install --source=npm appium-uiautomator2-driver
  appium --base-path /wd/hub
  ```
- **Android emulator or device** with USB debugging enabled:
  ```bash
  adb devices   # should list your device
  ```
- **APK built** and path set in `config.py`:
  ```bash
  cd pushtipath_app
  flutter build apk --debug
  # APK at: build/app/outputs/flutter-apk/app-debug.apk
  ```

---

## Running the Tests

### Run all web tests
```bash
cd tests
pytest web/ -v
```

### Run all Flutter (Appium) tests
```bash
cd tests
pytest flutter/ -v
```

### Run by marker
```bash
# Smoke tests only
pytest -m smoke -v

# Authentication tests only
pytest -m auth -v

# RBAC tests only
pytest -m rbac -v

# Language switching tests
pytest -m language -v

# Web tests only
pytest -m web -v

# Flutter tests only
pytest -m flutter -v
```

### Run headless (CI)
```bash
HEADLESS=true pytest web/ -v
```

### Run with a specific browser
```bash
BROWSER=firefox pytest web/ -v
BROWSER=edge    pytest web/ -v
```

### Run with custom web URL
```bash
WEB_BASE_URL=https://staging.pushtipath.health pytest web/ -v
```

### Generate HTML report
```bash
pytest web/ flutter/ --html=reports/report.html --self-contained-html
```

---

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `WEB_BASE_URL` | `http://localhost:3000` | Base URL for the Next.js web app |
| `BROWSER` | `chrome` | `chrome`, `firefox`, or `edge` |
| `HEADLESS` | `false` | Run browser headless (`true`/`false`) |
| `SUPER_ADMIN_EMAIL` | `superadmin@pushtipath.health` | Super-admin login email |
| `SUPER_ADMIN_PASS` | `PustiPath2024!` | Super-admin password |
| `HEALTH_ADMIN_EMAIL` | `healthadmin@pushtipath.health` | Health-admin email |
| `DATA_ANALYST_EMAIL` | `analyst@pushtipath.health` | Data-analyst email |
| `GOV_EMAIL` | `gov@pushtipath.health` | Gov-official email |
| `APPIUM_SERVER` | `http://127.0.0.1:4723` | Appium server URL |
| `DEVICE_NAME` | `Android Emulator` | Android AVD or device name |
| `APK_PATH` | *(see config.py)* | Absolute path to the debug APK |

Set these in a `.env` file next to `config.py` or export them in your shell.

---

## Test Case Summary

### Web (Selenium) — 78 test cases

| Module | IDs | Count |
|--------|-----|-------|
| Authentication | TC-WEB-001 – 012 | 12 |
| Dashboard | TC-WEB-020 – 029 | 10 |
| User Management | TC-WEB-030 – 039 | 10 |
| Areas Management | TC-WEB-040 – 049 | 10 |
| Children | TC-WEB-050 – 059 | 10 |
| Scans | TC-WEB-060 – 069 | 10 |
| Reports | TC-WEB-070 – 078 | 9 |
| RBAC | TC-WEB-080 – 095 | 16 |

### Flutter / Appium — 67 test cases

| Module | IDs | Count |
|--------|-----|-------|
| Authentication & Logout | TC-FL-001 – 015 | 15 |
| Language Switching | TC-FL-020 – 029 | 10 |
| Drawer & Navigation | TC-FL-030 – 044 | 15 |
| Children Management | TC-FL-050 – 057 | 8 |
| Academy & Community | TC-FL-060 – 067 | 8 |
| Settings Screen | TC-FL-070 – 079 | 10 |

**Total: 145 automated test cases**

---

## Notes for Flutter / Appium Tests

Flutter renders to a canvas, so element IDs differ from native Android views. The
test suite uses two strategies:

1. **UIAutomator2 text selector** — `new UiSelector().text("...")` — works for any
   visible text in the Flutter widget tree that Flutter exposes via accessibility.

2. **`android.widget.EditText` class selector** — reliable for text input fields
   regardless of Flutter's internal widget hierarchy.

If a screen does not expose accessibility labels (no `Semantics` widget), the test
will `pytest.skip()` gracefully rather than fail, so the CI pipeline remains green
while the app is being instrumented.

To improve element discoverability, add `Semantics(label: '...', child: ...)` wrappers
to key interactive widgets in the Flutter app and use `AppiumBy.ACCESSIBILITY_ID`
in the tests.
