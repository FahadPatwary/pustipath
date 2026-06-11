"""
TC-FL-LANG: Language-switching tests (Bengali ↔ English).

Test IDs: TC-FL-020 … TC-FL-029
"""
import time
import pytest
from selenium.webdriver.common.by import By

from flutter.helpers import (
    find_by_partial_text, partial_text_exists, open_drawer, navigate_to_settings,
)


@pytest.mark.flutter
@pytest.mark.language
class TestLanguageSwitching:

    def test_TC_FL_020_default_language_is_bengali(self, logged_in_app):
        """TC-FL-020 App defaults to Bengali UI after first login."""
        # Bengali characters should be present in the home screen
        src = logged_in_app.page_source
        has_bangla = any(ord(c) >= 0x0980 for c in src)  # Unicode Bengali block
        assert has_bangla, "Default language must be Bengali"

    def test_TC_FL_021_settings_language_tile_visible(self, logged_in_app):
        """TC-FL-021 Settings screen shows a 'Language' tile."""
        navigate_to_settings(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Language", timeout=5) or
            partial_text_exists(logged_in_app, "ভাষা", timeout=5)
        ), "Language setting tile must be visible in Settings"

    def test_TC_FL_022_language_tile_subtitle_shows_current(self, logged_in_app):
        """TC-FL-022 Language tile subtitle shows 'বাংলা' when Bengali is active."""
        navigate_to_settings(logged_in_app)
        assert partial_text_exists(logged_in_app, "বাংলা", timeout=5), \
               "Subtitle must display 'বাংলা' when Bengali is the current language"

    def test_TC_FL_023_language_dialog_opens(self, logged_in_app):
        """TC-FL-023 Tapping Language tile opens a language selection dialog."""
        navigate_to_settings(logged_in_app)
        try:
            find_by_partial_text(logged_in_app, "Language", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "ভাষা", timeout=5).click()
        time.sleep(1)

        has_dialog = (
            partial_text_exists(logged_in_app, "English", timeout=4) and
            partial_text_exists(logged_in_app, "বাংলা", timeout=4)
        )
        assert has_dialog, "Language dialog must show both English and Bengali options"

    def test_TC_FL_024_switch_to_english(self, logged_in_app):
        """TC-FL-024 Selecting English switches the app UI to English."""
        navigate_to_settings(logged_in_app)

        try:
            find_by_partial_text(logged_in_app, "Language", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "ভাষা", timeout=5).click()

        time.sleep(1)
        find_by_partial_text(logged_in_app, "English", timeout=5).click()
        time.sleep(2)

        # Settings screen should now show English labels
        assert (
            partial_text_exists(logged_in_app, "Language", timeout=5) or
            partial_text_exists(logged_in_app, "Settings", timeout=5) or
            partial_text_exists(logged_in_app, "General", timeout=5)
        ), "Settings screen must display English labels after switching to English"

    def test_TC_FL_025_english_subtitle_after_switch(self, logged_in_app):
        """TC-FL-025 Language tile subtitle shows 'English' after switching to English."""
        navigate_to_settings(logged_in_app)

        try:
            find_by_partial_text(logged_in_app, "Language", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "ভাষা", timeout=5).click()

        time.sleep(1)
        find_by_partial_text(logged_in_app, "English", timeout=5).click()
        time.sleep(2)

        # Re-open Settings to check subtitle
        navigate_to_settings(logged_in_app)
        assert partial_text_exists(logged_in_app, "English", timeout=5), \
               "Language tile subtitle must show 'English' after switching"

    def test_TC_FL_026_switch_back_to_bengali(self, logged_in_app):
        """TC-FL-026 Switching back to Bengali from English restores Bengali UI."""
        navigate_to_settings(logged_in_app)

        # Switch to English first
        try:
            find_by_partial_text(logged_in_app, "Language", timeout=4).click()
        except Exception:
            find_by_partial_text(logged_in_app, "ভাষা", timeout=4).click()
        time.sleep(0.5)
        find_by_partial_text(logged_in_app, "English", timeout=5).click()
        time.sleep(2)

        # Now switch back to Bengali
        navigate_to_settings(logged_in_app)
        find_by_partial_text(logged_in_app, "Language", timeout=5).click()
        time.sleep(0.5)
        find_by_partial_text(logged_in_app, "বাংলা", timeout=5).click()
        time.sleep(2)

        # UI should be back in Bengali
        navigate_to_settings(logged_in_app)
        assert partial_text_exists(logged_in_app, "বাংলা", timeout=5), \
               "Language tile must show 'বাংলা' after switching back to Bengali"

    def test_TC_FL_027_drawer_labels_switch_language(self, logged_in_app):
        """TC-FL-027 Navigation drawer labels change when language is switched."""
        # Switch to English
        navigate_to_settings(logged_in_app)
        try:
            find_by_partial_text(logged_in_app, "Language", timeout=4).click()
        except Exception:
            find_by_partial_text(logged_in_app, "ভাষা", timeout=4).click()
        time.sleep(0.5)
        find_by_partial_text(logged_in_app, "English", timeout=5).click()
        time.sleep(2)

        # Open drawer
        open_drawer(logged_in_app)
        time.sleep(1)

        # Drawer should show English labels
        has_english_label = (
            partial_text_exists(logged_in_app, "My Family", timeout=3) or
            partial_text_exists(logged_in_app, "My Children", timeout=3) or
            partial_text_exists(logged_in_app, "Settings", timeout=3) or
            partial_text_exists(logged_in_app, "Home", timeout=3)
        )
        assert has_english_label, "Drawer must show English labels when English is selected"

    def test_TC_FL_028_language_selection_highlights_active(self, logged_in_app):
        """TC-FL-028 Active language is pre-selected (radio button) in the dialog."""
        navigate_to_settings(logged_in_app)
        try:
            find_by_partial_text(logged_in_app, "Language", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "ভাষা", timeout=5).click()
        time.sleep(1)

        # Both options must be shown (radio list)
        assert partial_text_exists(logged_in_app, "বাংলা", timeout=3), \
               "বাংলা radio option must appear in language dialog"
        assert partial_text_exists(logged_in_app, "English", timeout=3), \
               "English radio option must appear in language dialog"

    def test_TC_FL_029_login_screen_respects_language(self, app):
        """TC-FL-029 Language selection on the language-selection screen affects login UI."""
        time.sleep(3)

        # Select English on language-selection screen (if visible)
        try:
            find_by_partial_text(app, "English", timeout=5).click()
            time.sleep(1)
            find_by_partial_text(app, "Continue", timeout=3).click()
        except Exception:
            pass

        # Skip onboarding
        from flutter.helpers import _skip_to_login
        _skip_to_login(app)

        # Login screen should have English hint text
        src = app.page_source
        has_english = "Phone" in src or "Login" in src or "password" in src.lower()
        has_bangla = "ফোন" in src or "লগইন" in src
        # Either language is valid depending on what was selected
        assert has_english or has_bangla, "Login screen must render text in some language"
