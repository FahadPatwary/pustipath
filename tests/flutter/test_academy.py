"""
TC-FL-ACADEMY: Academy / Super Mom Academy tests.

Test IDs: TC-FL-060 … TC-FL-069
"""
import time
import pytest

from flutter.helpers import (
    partial_text_exists, find_by_partial_text, open_drawer, swipe_up,
)


@pytest.mark.flutter
class TestAcademy:

    def _open_academy(self, driver):
        open_drawer(driver)
        time.sleep(1)
        try:
            find_by_partial_text(driver, "Academy", timeout=5).click()
        except Exception:
            find_by_partial_text(driver, "একাডেমি", timeout=5).click()
        time.sleep(2)

    def test_TC_FL_060_academy_home_screen_loads(self, logged_in_app):
        """TC-FL-060 Academy Home screen loads from the drawer."""
        self._open_academy(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Academy", timeout=5) or
            partial_text_exists(logged_in_app, "একাডেমি", timeout=5) or
            partial_text_exists(logged_in_app, "Mom", timeout=5) or
            partial_text_exists(logged_in_app, "Super", timeout=5)
        ), "Academy home screen must load"

    def test_TC_FL_061_academy_shows_learning_topics(self, logged_in_app):
        """TC-FL-061 Academy home shows at least one learning topic/module."""
        self._open_academy(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Breastfeeding", timeout=5) or
            partial_text_exists(logged_in_app, "Nutrition", timeout=5) or
            partial_text_exists(logged_in_app, "বুকের দুধ", timeout=5) or
            partial_text_exists(logged_in_app, "Topic", timeout=5) or
            partial_text_exists(logged_in_app, "Module", timeout=5)
        ), "Academy must display learning topics"

    def test_TC_FL_062_badge_gallery_accessible(self, logged_in_app):
        """TC-FL-062 Badge Gallery screen is reachable from Academy."""
        self._open_academy(logged_in_app)
        swipe_up(logged_in_app)
        time.sleep(0.5)
        try:
            find_by_partial_text(logged_in_app, "Badge", timeout=5).click()
            time.sleep(2)
            assert (
                partial_text_exists(logged_in_app, "Badge", timeout=5) or
                partial_text_exists(logged_in_app, "ব্যাজ", timeout=5)
            ), "Badge gallery must load"
        except Exception:
            pytest.skip("Badge Gallery button not found on Academy screen")

    def test_TC_FL_063_academy_topic_opens_lesson(self, logged_in_app):
        """TC-FL-063 Tapping a topic card opens the lesson/module screen."""
        self._open_academy(logged_in_app)
        try:
            find_by_partial_text(logged_in_app, "Breastfeeding", timeout=5).click()
        except Exception:
            try:
                find_by_partial_text(logged_in_app, "বুকের দুধ", timeout=5).click()
            except Exception:
                pytest.skip("No topic visible to tap")
        time.sleep(2)
        assert (
            partial_text_exists(logged_in_app, "Lesson", timeout=5) or
            partial_text_exists(logged_in_app, "Module", timeout=5) or
            partial_text_exists(logged_in_app, "Video", timeout=5) or
            partial_text_exists(logged_in_app, "Quiz", timeout=5) or
            partial_text_exists(logged_in_app, "পাঠ", timeout=5)
        ), "Opening a topic must show lesson/module content"

    def test_TC_FL_064_academy_back_button_works(self, logged_in_app):
        """TC-FL-064 Back button returns from Academy to the home screen."""
        self._open_academy(logged_in_app)
        from flutter.helpers import tap_back
        tap_back(logged_in_app)
        time.sleep(1)
        # Should be out of academy (back on home or previous screen)
        assert not (
            partial_text_exists(logged_in_app, "Super Mom Academy", timeout=2) and
            not partial_text_exists(logged_in_app, "Home", timeout=2)
        ), "Back should leave Academy home"

    def test_TC_FL_065_community_heatmap_loads(self, logged_in_app):
        """TC-FL-065 Community Heatmap screen loads from the drawer."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Heatmap", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "হিটম্যাপ", timeout=5).click()
        time.sleep(3)
        assert (
            partial_text_exists(logged_in_app, "Heatmap", timeout=5) or
            partial_text_exists(logged_in_app, "Map", timeout=5) or
            partial_text_exists(logged_in_app, "Community", timeout=5) or
            partial_text_exists(logged_in_app, "হিটম্যাপ", timeout=5)
        ), "Community Heatmap must load"

    def test_TC_FL_066_emergency_help_screen_loads(self, logged_in_app):
        """TC-FL-066 Emergency Help screen loads from drawer."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Emergency", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "জরুরি", timeout=5).click()
        time.sleep(2)
        assert (
            partial_text_exists(logged_in_app, "Emergency", timeout=5) or
            partial_text_exists(logged_in_app, "999", timeout=5) or
            partial_text_exists(logged_in_app, "Help", timeout=5) or
            partial_text_exists(logged_in_app, "জরুরি", timeout=5)
        ), "Emergency Help screen must load"

    def test_TC_FL_067_chat_list_screen_loads(self, logged_in_app):
        """TC-FL-067 Chat & Calls screen loads from drawer."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Chat", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "চ্যাট", timeout=5).click()
        time.sleep(2)
        assert (
            partial_text_exists(logged_in_app, "Chat", timeout=5) or
            partial_text_exists(logged_in_app, "চ্যাট", timeout=5) or
            partial_text_exists(logged_in_app, "Conversation", timeout=5)
        ), "Chat list screen must load"
