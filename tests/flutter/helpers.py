"""
Shared helper functions for Flutter / Appium tests.
Element-finding strategy:
  - accessibility_id  — for Semantics-labeled widgets
  - uiautomator       — by text / description for Android UIAutomator2
  - xpath             — fallback
"""
import time
from selenium.webdriver.common.by import By
from appium.webdriver.common.appiumby import AppiumBy

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import config


# ---------------------------------------------------------------------------
# Low-level finders
# ---------------------------------------------------------------------------

def find_by_text(driver, text: str, timeout: int = 10):
    """Find a visible element that contains the given text."""
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    locator = f'new UiSelector().text("{text}")'
    return WebDriverWait(driver, timeout).until(
        EC.presence_of_element_located((AppiumBy.ANDROID_UIAUTOMATOR, locator))
    )


def find_by_partial_text(driver, partial: str, timeout: int = 10):
    locator = f'new UiSelector().textContains("{partial}")'
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    return WebDriverWait(driver, timeout).until(
        EC.presence_of_element_located((AppiumBy.ANDROID_UIAUTOMATOR, locator))
    )


def find_by_desc(driver, description: str, timeout: int = 10):
    """Find by content description (Semantics label)."""
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    locator = f'new UiSelector().description("{description}")'
    return WebDriverWait(driver, timeout).until(
        EC.presence_of_element_located((AppiumBy.ANDROID_UIAUTOMATOR, locator))
    )


def find_input_by_index(driver, index: int):
    """Get the nth EditText on screen (0-based)."""
    inputs = driver.find_elements(By.CLASS_NAME, "android.widget.EditText")
    return inputs[index]


def text_exists(driver, text: str, timeout: int = 5) -> bool:
    try:
        find_by_text(driver, text, timeout=timeout)
        return True
    except Exception:
        return False


def partial_text_exists(driver, text: str, timeout: int = 5) -> bool:
    try:
        find_by_partial_text(driver, text, timeout=timeout)
        return True
    except Exception:
        return False


def tap_back(driver):
    driver.press_keycode(4)    # Android BACK key
    time.sleep(0.5)


def swipe_up(driver):
    size = driver.get_window_size()
    driver.swipe(
        start_x=size["width"] // 2,
        start_y=int(size["height"] * 0.8),
        end_x=size["width"] // 2,
        end_y=int(size["height"] * 0.2),
        duration=600,
    )


# ---------------------------------------------------------------------------
# Login helper
# ---------------------------------------------------------------------------

def login_as(driver, role: str = "mother"):
    """
    Perform the full login flow for the given role.
    Handles: splash → language → onboarding → login.
    """
    creds = config.FLUTTER_USERS[role]

    # Skip through splash / language selection / onboarding
    _skip_to_login(driver)

    # Enter phone number
    try:
        phone_input = find_input_by_index(driver, 0)
        phone_input.clear()
        phone_input.send_keys(creds["phone"])
    except Exception:
        pass

    # Enter password
    try:
        pass_input = find_input_by_index(driver, 1)
        pass_input.clear()
        pass_input.send_keys(creds["password"])
    except Exception:
        pass

    # Tap login button
    try:
        btn = find_by_partial_text(driver, "লগইন", timeout=5)
        btn.click()
    except Exception:
        try:
            btn = find_by_partial_text(driver, "Login", timeout=5)
            btn.click()
        except Exception:
            # Last resort: tap the only button visible
            btns = driver.find_elements(By.CLASS_NAME, "android.widget.Button")
            if btns:
                btns[0].click()

    time.sleep(3)


def _skip_to_login(driver):
    """Click through splash, language, onboarding screens until login is visible."""
    for _ in range(8):
        if _login_screen_visible(driver):
            return
        # Try common continue/skip buttons
        for label in ("Continue", "Skip", "এড়িয়ে যান", "পরবর্তী", "শুরু করুন", "Get Started"):
            try:
                find_by_text(driver, label, timeout=2).click()
                time.sleep(1)
                break
            except Exception:
                pass
        else:
            time.sleep(1)


def _login_screen_visible(driver) -> bool:
    """Return True if the login screen's phone-number input is visible."""
    inputs = driver.find_elements(By.CLASS_NAME, "android.widget.EditText")
    return len(inputs) >= 1 and (
        partial_text_exists(driver, "লগইন", timeout=1) or
        partial_text_exists(driver, "Login", timeout=1) or
        partial_text_exists(driver, "ফোন", timeout=1) or
        partial_text_exists(driver, "Phone", timeout=1)
    )


def open_drawer(driver):
    """Open the navigation drawer (swipe from left edge or tap hamburger)."""
    size = driver.get_window_size()
    driver.swipe(
        start_x=5,
        start_y=size["height"] // 2,
        end_x=size["width"] // 2,
        end_y=size["height"] // 2,
        duration=400,
    )
    time.sleep(0.8)


def navigate_to_settings(driver):
    """Open drawer and tap Settings."""
    open_drawer(driver)
    try:
        find_by_partial_text(driver, "Settings", timeout=3).click()
    except Exception:
        find_by_partial_text(driver, "সেটিংস", timeout=3).click()
    time.sleep(1)
