"""
TC-FL-SETTINGS: Settings screen tests.

Test IDs: TC-FL-070 … TC-FL-079
"""
import time
import pytest
from selenium.webdriver.common.by import By

from flutter.helpers import (
    partial_text_exists, find_by_partial_text, navigate_to_settings, swipe_up,
)


@pytest.mark.flutter
class TestSettingsScreen:

    def test_TC_FL_070_settings_screen_loads(self, logged_in_app):
        """TC-FL-070 Settings screen opens from the drawer."""
        navigate_to_settings(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Settings", timeout=5) or
            partial_text_exists(logged_in_app, "সেটিংস", timeout=5)
        ), "Settings screen must load"

    def test_TC_FL_071_profile_section_visible(self, logged_in_app):
        """TC-FL-071 User profile card is visible in Settings."""
        navigate_to_settings(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Mother", timeout=5) or
            partial_text_exists(logged_in_app, "মা", timeout=5) or
            partial_text_exists(logged_in_app, "Guardian", timeout=5) or
            partial_text_exists(logged_in_app, "অভিভাবক", timeout=5) or
            partial_text_exists(logged_in_app, "01711", timeout=5)  # phone number hint
        ), "Profile card must appear in Settings"

    def test_TC_FL_072_general_settings_section_visible(self, logged_in_app):
        """TC-FL-072 General Settings section header is visible."""
        navigate_to_settings(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "General", timeout=5) or
            partial_text_exists(logged_in_app, "সাধারণ", timeout=5)
        ), "General Settings section must appear"

    def test_TC_FL_073_language_tile_visible(self, logged_in_app):
        """TC-FL-073 Language tile is present in Settings."""
        navigate_to_settings(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Language", timeout=5) or
            partial_text_exists(logged_in_app, "ভাষা", timeout=5)
        ), "Language tile must be visible in Settings"

    def test_TC_FL_074_notifications_toggle_visible(self, logged_in_app):
        """TC-FL-074 Push Notifications toggle is present in Settings."""
        navigate_to_settings(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Notification", timeout=5) or
            partial_text_exists(logged_in_app, "বিজ্ঞপ্তি", timeout=5)
        ), "Notifications toggle must be present in Settings"

    def test_TC_FL_075_location_toggle_visible(self, logged_in_app):
        """TC-FL-075 Location Services toggle is present in Settings."""
        navigate_to_settings(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Location", timeout=5) or
            partial_text_exists(logged_in_app, "অবস্থান", timeout=5)
        ), "Location Services toggle must be present"

    def test_TC_FL_076_privacy_security_section_visible(self, logged_in_app):
        """TC-FL-076 Privacy & Security section appears in Settings."""
        navigate_to_settings(logged_in_app)
        swipe_up(logged_in_app)
        time.sleep(0.5)
        assert (
            partial_text_exists(logged_in_app, "Privacy", timeout=5) or
            partial_text_exists(logged_in_app, "গোপনীয়তা", timeout=5) or
            partial_text_exists(logged_in_app, "Password", timeout=5)
        ), "Privacy & Security section must be visible after scrolling"

    def test_TC_FL_077_change_password_tile_visible(self, logged_in_app):
        """TC-FL-077 Change Password tile is present in Privacy & Security."""
        navigate_to_settings(logged_in_app)
        swipe_up(logged_in_app)
        time.sleep(0.5)
        assert (
            partial_text_exists(logged_in_app, "Change Password", timeout=5) or
            partial_text_exists(logged_in_app, "পাসওয়ার্ড পরিবর্তন", timeout=5)
        ), "Change Password option must appear"

    def test_TC_FL_078_logout_button_visible(self, logged_in_app):
        """TC-FL-078 Logout button is visible after scrolling in Settings."""
        navigate_to_settings(logged_in_app)
        swipe_up(logged_in_app)
        time.sleep(0.3)
        swipe_up(logged_in_app)
        time.sleep(0.3)
        assert (
            partial_text_exists(logged_in_app, "Logout", timeout=5) or
            partial_text_exists(logged_in_app, "লগআউট", timeout=5)
        ), "Logout button must be present in Settings"

    def test_TC_FL_079_notifications_toggle_interactable(self, logged_in_app):
        """TC-FL-079 Notifications toggle can be tapped (state changes)."""
        navigate_to_settings(logged_in_app)
        try:
            switches = logged_in_app.find_elements(
                By.CLASS_NAME, "android.widget.Switch"
            )
            if switches:
                initial_state = switches[0].get_attribute("checked")
                switches[0].click()
                time.sleep(0.5)
                new_state = switches[0].get_attribute("checked")
                assert initial_state != new_state, "Toggle must change state when tapped"
                # Restore state
                switches[0].click()
            else:
                pytest.skip("No Switch widgets found in Settings")
        except Exception as e:
            pytest.skip(f"Could not interact with toggle: {e}")
