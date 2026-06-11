"""
Centralised configuration: URLs, credentials, device caps.
Override any value via environment variables (e.g. in CI).
"""
import os
from dotenv import load_dotenv

load_dotenv()

# ---------------------------------------------------------------------------
# Web (Next.js) settings
# ---------------------------------------------------------------------------
WEB_BASE_URL = os.getenv("WEB_BASE_URL", "http://localhost:3000")

WEB_USERS = {
    "super_admin": {
        "email": os.getenv("SUPER_ADMIN_EMAIL", "admin@pustipath.health"),
        "password": os.getenv("SUPER_ADMIN_PASS", "password"),
    },
    "health_admin": {
        "email": os.getenv("HEALTH_ADMIN_EMAIL", "health.admin@pustipath.health"),
        "password": os.getenv("HEALTH_ADMIN_PASS", "password"),
    },
    "data_analyst": {
        "email": os.getenv("DATA_ANALYST_EMAIL", "analyst@pushtipath.health"),
        "password": os.getenv("DATA_ANALYST_PASS", "password"),
    },
    "gov_official": {
        "email": os.getenv("GOV_EMAIL", "gov@pushtipath.health"),
        "password": os.getenv("GOV_PASS", "password"),
    },
}

# Pages (routes) accessible by each role
ROLE_ALLOWED_PAGES = {
    "super_admin":   ["/dashboard", "/dashboard/users", "/dashboard/areas",
                      "/dashboard/children", "/dashboard/scans",
                      "/dashboard/reports", "/dashboard/settings",
                      "/dashboard/content/modules", "/dashboard/content/recipes"],
    "health_admin":  ["/dashboard", "/dashboard/areas", "/dashboard/children",
                      "/dashboard/scans", "/dashboard/reports",
                      "/dashboard/content/modules", "/dashboard/content/recipes"],
    "data_analyst":  ["/dashboard", "/dashboard/children",
                      "/dashboard/scans", "/dashboard/reports"],
    "gov_official":  ["/dashboard", "/dashboard/reports"],
}

ROLE_DENIED_PAGES = {
    "data_analyst": ["/dashboard/users", "/dashboard/areas", "/dashboard/settings"],
    "gov_official": ["/dashboard/users", "/dashboard/areas",
                     "/dashboard/children", "/dashboard/scans",
                     "/dashboard/settings"],
}

# ---------------------------------------------------------------------------
# Flutter / Appium settings
# ---------------------------------------------------------------------------
APPIUM_SERVER = os.getenv("APPIUM_SERVER", "http://127.0.0.1:4723")

ANDROID_CAPS = {
    "platformName": "Android",
    "appium:automationName": "UiAutomator2",
    "appium:deviceName": os.getenv("DEVICE_NAME", "Android Emulator"),
    "appium:app": os.getenv(
        "APK_PATH",
        r"C:\Users\codee\pusthipath_app.apk",   # update to real APK path
    ),
    "appium:appPackage": "com.pustipath.pushtipath_app",
    "appium:appActivity": "com.pustipath.pushtipath_app.MainActivity",
    "appium:noReset": False,
    "appium:newCommandTimeout": 120,
    "appium:uiautomator2ServerInstallTimeout": 60000,
}

# Flutter app credentials (email = {phone_without_plus}@pushtipath.app)
FLUTTER_USERS = {
    "mother": {
        "phone": "01711000001",   # user enters local number; app prepends +880
        "password": "PustiPath2024!",
    },
    "chw": {
        "phone": "01811000001",
        "password": "PustiPath2024!",
    },
    "volunteer": {
        "phone": "01611000001",
        "password": "PustiPath2024!",
    },
}

# ---------------------------------------------------------------------------
# Selenium WebDriver options
# ---------------------------------------------------------------------------
BROWSER = os.getenv("BROWSER", "chrome")   # chrome | firefox | edge
HEADLESS = os.getenv("HEADLESS", "false").lower() == "true"
IMPLICIT_WAIT = 10       # seconds
PAGE_LOAD_TIMEOUT = 30   # seconds
