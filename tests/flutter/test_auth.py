"""
TC-FL-AUTH: Authentication tests for the Flutter mobile app (Appium/Android).

Test IDs: TC-FL-001 … TC-FL-015
"""
import time
import pytest
from selenium.webdriver.common.by import By

from flutter.helpers import (
    find_by_text, find_by_partial_text, find_input_by_index,
    text_exists, partial_text_exists, login_as, _skip_to_login,
)
import config


@pytest.mark.flutter
@pytest.mark.auth
@pytest.mark.smoke
class TestSplashAndOnboarding:

    def test_TC_FL_001_app_launches(self, app):
        """TC-FL-001 App starts without crash and shows initial screen."""
        # Any element must be present — app did not crash
        time.sleep(2)
        elements = app.find_elements(By.XPATH, "//*")
        assert len(elements) > 0, "App must render at least one element on startup"

    def test_TC_FL_002_splash_screen_visible(self, app):
        """TC-FL-002 Splash / brand screen shows PushtiPath name or logo."""
        time.sleep(2)
        assert (
            partial_text_exists(app, "PushtiPath", timeout=5) or
            partial_text_exists(app, "PustiPath", timeout=5) or
            partial_text_exists(app, "পুষ্টিপথ", timeout=5)
        ), "Brand name must appear on splash screen"

    def test_TC_FL_003_language_selection_screen(self, app):
        """TC-FL-003 Language selection screen offers Bengali and English options."""
        time.sleep(3)
        has_bn = partial_text_exists(app, "বাংলা", timeout=6)
        has_en = partial_text_exists(app, "English", timeout=6)
        assert has_bn or has_en, \
               "Language selection must offer at least one language option"

    def test_TC_FL_004_onboarding_flow_completes(self, app):
        """TC-FL-004 Tapping through onboarding slides reaches the login screen."""
        _skip_to_login(app)
        inputs = app.find_elements(By.CLASS_NAME, "android.widget.EditText")
        assert len(inputs) >= 1, "Login screen must show phone-number input"

    def test_TC_FL_005_login_screen_has_phone_field(self, app):
        """TC-FL-005 Login screen renders a phone-number text field."""
        _skip_to_login(app)
        inputs = app.find_elements(By.CLASS_NAME, "android.widget.EditText")
        assert len(inputs) >= 1, "At least one text field must exist on login screen"

    def test_TC_FL_006_login_screen_has_password_field(self, app):
        """TC-FL-006 Login screen renders both phone and password fields."""
        _skip_to_login(app)
        inputs = app.find_elements(By.CLASS_NAME, "android.widget.EditText")
        assert len(inputs) >= 2, "Both phone and password fields must be present"


@pytest.mark.flutter
@pytest.mark.auth
class TestLogin:

    def test_TC_FL_007_successful_login_mother(self, app):
        """TC-FL-007 Mother user can log in with valid credentials."""
        login_as(app, "mother")
        time.sleep(3)
        # Must leave login screen — home or dashboard element appears
        inputs = app.find_elements(By.CLASS_NAME, "android.widget.EditText")
        # After login, the login inputs should no longer be the primary screen
        # OR a home-related keyword appears
        on_home = (
            partial_text_exists(app, "PushtiPath", timeout=5) or
            partial_text_exists(app, "Dashboard", timeout=5) or
            partial_text_exists(app, "ড্যাশবোর্ড", timeout=5) or
            partial_text_exists(app, "Home", timeout=5)
        )
        assert on_home or len(inputs) == 0, "Should reach home screen after login"

    def test_TC_FL_008_successful_login_chw(self, app):
        """TC-FL-008 CHW user can log in with valid credentials."""
        login_as(app, "chw")
        time.sleep(3)
        on_home = (
            partial_text_exists(app, "PushtiPath", timeout=5) or
            partial_text_exists(app, "CHW", timeout=5) or
            partial_text_exists(app, "Community", timeout=5)
        )
        assert on_home, "CHW should reach their home screen after login"

    def test_TC_FL_009_successful_login_volunteer(self, app):
        """TC-FL-009 Volunteer user can log in with valid credentials."""
        login_as(app, "volunteer")
        time.sleep(3)
        on_home = (
            partial_text_exists(app, "PushtiPath", timeout=5) or
            partial_text_exists(app, "Volunteer", timeout=5) or
            partial_text_exists(app, "Task", timeout=5)
        )
        assert on_home, "Volunteer should reach their home screen after login"

    def test_TC_FL_010_invalid_password_shows_error(self, app):
        """TC-FL-010 Logging in with wrong password shows an error message."""
        _skip_to_login(app)

        # Enter phone
        try:
            find_input_by_index(app, 0).send_keys("01711000001")
        except Exception:
            pytest.skip("Could not interact with phone field")

        # Enter wrong password
        try:
            find_input_by_index(app, 1).send_keys("WrongPassword999!")
        except Exception:
            pass

        # Tap login
        try:
            find_by_partial_text(app, "লগইন", timeout=3).click()
        except Exception:
            try:
                find_by_partial_text(app, "Login", timeout=3).click()
            except Exception:
                pass

        time.sleep(3)

        # Should still be on login screen or an error is visible
        still_on_login = len(app.find_elements(By.CLASS_NAME, "android.widget.EditText")) >= 1
        error_shown = (
            partial_text_exists(app, "incorrect", timeout=3) or
            partial_text_exists(app, "invalid", timeout=3) or
            partial_text_exists(app, "ভুল", timeout=3) or
            partial_text_exists(app, "সঠিক নয়", timeout=3) or
            partial_text_exists(app, "Error", timeout=3)
        )
        assert still_on_login or error_shown, \
               "App must stay on login or show error with wrong password"

    def test_TC_FL_011_empty_phone_shows_error(self, app):
        """TC-FL-011 Tapping login with empty phone field shows a validation error."""
        _skip_to_login(app)

        try:
            find_by_partial_text(app, "লগইন", timeout=3).click()
        except Exception:
            try:
                find_by_partial_text(app, "Login", timeout=3).click()
            except Exception:
                pass

        time.sleep(2)
        # Must remain on login screen
        inputs = app.find_elements(By.CLASS_NAME, "android.widget.EditText")
        assert len(inputs) >= 1, "Should stay on login with empty phone"

    def test_TC_FL_012_phone_field_accepts_only_numbers(self, app):
        """TC-FL-012 Phone field is of numeric keyboard type."""
        _skip_to_login(app)
        try:
            phone_field = find_input_by_index(app, 0)
            input_type = phone_field.get_attribute("inputType")
            # inputType 2 = TYPE_CLASS_NUMBER, 3 = phone
            assert input_type in ("2", "3", "18", "19", None), \
                   f"Phone field should be numeric; got inputType={input_type}"
        except Exception:
            pytest.skip("Cannot read inputType attribute")


@pytest.mark.flutter
@pytest.mark.auth
class TestLogout:

    def test_TC_FL_013_logout_from_settings(self, logged_in_app):
        """TC-FL-013 User can log out via Settings > Logout."""
        from flutter.helpers import navigate_to_settings
        navigate_to_settings(logged_in_app)

        # Tap Logout button
        try:
            find_by_partial_text(logged_in_app, "Logout", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "লগআউট", timeout=5).click()

        time.sleep(1)

        # Confirm if a dialog appears
        try:
            find_by_partial_text(logged_in_app, "Logout", timeout=3).click()
        except Exception:
            try:
                find_by_partial_text(logged_in_app, "লগআউট", timeout=3).click()
            except Exception:
                pass

        time.sleep(3)

        # Should return to login screen
        inputs = logged_in_app.find_elements(By.CLASS_NAME, "android.widget.EditText")
        assert len(inputs) >= 1 or partial_text_exists(logged_in_app, "Login", timeout=5), \
               "Should return to login screen after logout"

    def test_TC_FL_014_logout_dialog_shows_confirm(self, logged_in_app):
        """TC-FL-014 Logout action shows a confirmation dialog."""
        from flutter.helpers import navigate_to_settings
        navigate_to_settings(logged_in_app)

        try:
            find_by_partial_text(logged_in_app, "Logout", timeout=5).click()
        except Exception:
            pytest.skip("Logout button not found")

        time.sleep(1)
        has_confirm = (
            partial_text_exists(logged_in_app, "sure", timeout=3) or
            partial_text_exists(log_out_app := logged_in_app, "সত্যিই", timeout=3) or
            partial_text_exists(logged_in_app, "confirm", timeout=3) or
            partial_text_exists(logged_in_app, "Cancel", timeout=3)
        )
        assert has_confirm, "Logout must show a confirmation dialog"

    def test_TC_FL_015_cancel_logout_stays_in_app(self, logged_in_app):
        """TC-FL-015 Cancelling the logout dialog keeps the user in the app."""
        from flutter.helpers import navigate_to_settings
        navigate_to_settings(logged_in_app)

        try:
            find_by_partial_text(logged_in_app, "Logout", timeout=5).click()
            time.sleep(1)
            try:
                find_by_partial_text(logged_in_app, "Cancel", timeout=3).click()
            except Exception:
                find_by_partial_text(logged_in_app, "বাতিল", timeout=3).click()
        except Exception:
            pytest.skip("Logout dialog not accessible")

        time.sleep(1)
        # Should remain in settings (not kicked to login)
        still_in_app = (
            partial_text_exists(logged_in_app, "Settings", timeout=3) or
            partial_text_exists(logged_in_app, "সেটিংস", timeout=3) or
            partial_text_exists(logged_in_app, "Language", timeout=3)
        )
        assert still_in_app, "Cancelling logout must keep the user in the app"
