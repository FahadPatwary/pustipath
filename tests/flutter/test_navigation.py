"""
TC-FL-NAV: Navigation and drawer tests.

Test IDs: TC-FL-030 … TC-FL-044
"""
import time
import pytest
from selenium.webdriver.common.by import By

from flutter.helpers import (
    partial_text_exists, open_drawer, find_by_partial_text,
    login_as, navigate_to_settings,
)
import config


@pytest.mark.flutter
@pytest.mark.navigation
class TestDrawerNavigation:

    def test_TC_FL_030_drawer_opens_on_swipe(self, logged_in_app):
        """TC-FL-030 Swiping from the left edge opens the navigation drawer."""
        open_drawer(logged_in_app)
        time.sleep(1)
        # Drawer contains PushtiPath brand or user name
        assert (
            partial_text_exists(logged_in_app, "PushtiPath", timeout=3) or
            partial_text_exists(logged_in_app, "পুষ্টিপথ", timeout=3) or
            partial_text_exists(logged_in_app, "Mother", timeout=3) or
            partial_text_exists(logged_in_app, "মা", timeout=3)
        ), "Drawer must open and show brand / user info"

    def test_TC_FL_031_drawer_shows_role_label(self, logged_in_app):
        """TC-FL-031 Drawer header shows the logged-in user's role label."""
        open_drawer(logged_in_app)
        time.sleep(1)
        has_role = (
            partial_text_exists(logged_in_app, "Guardian", timeout=3) or
            partial_text_exists(logged_in_app, "Mother", timeout=3) or
            partial_text_exists(logged_in_app, "মা", timeout=3) or
            partial_text_exists(logged_in_app, "অভিভাবক", timeout=3)
        )
        assert has_role, "Drawer must show the user's role"

    def test_TC_FL_032_guardian_sees_my_family_section(self, logged_in_app):
        """TC-FL-032 Guardian drawer contains 'My Family' section."""
        open_drawer(logged_in_app)
        time.sleep(1)
        assert (
            partial_text_exists(logged_in_app, "Family", timeout=3) or
            partial_text_exists(logged_in_app, "পরিবার", timeout=3)
        ), "'My Family' section must appear in guardian drawer"

    def test_TC_FL_033_guardian_sees_health_section(self, logged_in_app):
        """TC-FL-033 Guardian drawer contains the Health section."""
        open_drawer(logged_in_app)
        time.sleep(1)
        assert (
            partial_text_exists(logged_in_app, "Health", timeout=3) or
            partial_text_exists(logged_in_app, "স্বাস্থ্য", timeout=3)
        ), "Health section must appear in guardian drawer"

    def test_TC_FL_034_guardian_sees_education_section(self, logged_in_app):
        """TC-FL-034 Guardian drawer contains Academy/Education section."""
        open_drawer(logged_in_app)
        time.sleep(1)
        assert (
            partial_text_exists(logged_in_app, "Academy", timeout=3) or
            partial_text_exists(logged_in_app, "একাডেমি", timeout=3) or
            partial_text_exists(logged_in_app, "Education", timeout=3)
        ), "Education/Academy must appear in guardian drawer"

    def test_TC_FL_035_guardian_sees_community_section(self, logged_in_app):
        """TC-FL-035 Guardian drawer contains Community section."""
        open_drawer(logged_in_app)
        time.sleep(1)
        assert (
            partial_text_exists(logged_in_app, "Community", timeout=3) or
            partial_text_exists(logged_in_app, "সম্প্রদায়", timeout=3)
        ), "Community section must appear in guardian drawer"

    def test_TC_FL_036_navigate_to_growth_chart(self, logged_in_app):
        """TC-FL-036 Tapping Growth Chart navigates to the growth chart screen."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Growth", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "বৃদ্ধি", timeout=5).click()
        time.sleep(2)
        assert (
            partial_text_exists(logged_in_app, "Growth", timeout=5) or
            partial_text_exists(logged_in_app, "Chart", timeout=5) or
            partial_text_exists(logged_in_app, "বৃদ্ধি", timeout=5)
        ), "Growth chart screen must load"

    def test_TC_FL_037_navigate_to_academy(self, logged_in_app):
        """TC-FL-037 Tapping Academy item navigates to Academy home."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Academy", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "একাডেমি", timeout=5).click()
        time.sleep(2)
        assert (
            partial_text_exists(logged_in_app, "Academy", timeout=5) or
            partial_text_exists(logged_in_app, "একাডেমি", timeout=5) or
            partial_text_exists(logged_in_app, "Mom", timeout=5)
        ), "Academy screen must load"

    def test_TC_FL_038_navigate_to_community_heatmap(self, logged_in_app):
        """TC-FL-038 Tapping Community Heatmap opens the heatmap screen."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Heatmap", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "হিটম্যাপ", timeout=5).click()
        time.sleep(2)
        assert (
            partial_text_exists(logged_in_app, "Heatmap", timeout=5) or
            partial_text_exists(logged_in_app, "Community", timeout=5) or
            partial_text_exists(logged_in_app, "হিটম্যাপ", timeout=5)
        ), "Community heatmap screen must load"

    def test_TC_FL_039_navigate_to_settings_via_drawer(self, logged_in_app):
        """TC-FL-039 Tapping Settings in drawer opens Settings screen."""
        navigate_to_settings(logged_in_app)
        assert (
            partial_text_exists(logged_in_app, "Settings", timeout=5) or
            partial_text_exists(logged_in_app, "সেটিংস", timeout=5) or
            partial_text_exists(logged_in_app, "General", timeout=5)
        ), "Settings screen must open from drawer"

    def test_TC_FL_040_back_button_closes_screen(self, logged_in_app):
        """TC-FL-040 Android back button returns from a sub-screen."""
        navigate_to_settings(logged_in_app)
        time.sleep(1)
        from flutter.helpers import tap_back
        tap_back(logged_in_app)
        time.sleep(1)
        # After back, should be on home screen
        assert not (
            partial_text_exists(logged_in_app, "General Settings", timeout=2) and
            not partial_text_exists(logged_in_app, "Home", timeout=2)
        ), "Back button should return to home from settings"


class TestCHWNavigation:

    def test_TC_FL_041_chw_drawer_has_my_work_section(self, app):
        """TC-FL-041 CHW drawer has 'My Work' section (not 'My Family')."""
        login_as(app, "chw")
        time.sleep(3)
        open_drawer(app)
        time.sleep(1)
        assert (
            partial_text_exists(app, "My Work", timeout=3) or
            partial_text_exists(app, "আমার কর্ম", timeout=3)
        ), "CHW drawer must show 'My Work'"

    def test_TC_FL_042_chw_drawer_no_family_section(self, app):
        """TC-FL-042 CHW drawer does NOT show 'My Family' (guardian-only)."""
        login_as(app, "chw")
        time.sleep(3)
        open_drawer(app)
        time.sleep(1)
        # 'My Family' should not be present for CHW
        assert not partial_text_exists(app, "My Family", timeout=2), \
               "CHW drawer must NOT contain 'My Family' section"


class TestVolunteerNavigation:

    def test_TC_FL_043_volunteer_drawer_has_my_tasks_section(self, app):
        """TC-FL-043 Volunteer drawer shows 'My Tasks' section."""
        login_as(app, "volunteer")
        time.sleep(3)
        open_drawer(app)
        time.sleep(1)
        assert (
            partial_text_exists(app, "My Tasks", timeout=3) or
            partial_text_exists(app, "আমার কাজ", timeout=3)
        ), "Volunteer drawer must show 'My Tasks'"

    def test_TC_FL_044_volunteer_drawer_no_scan_item(self, app):
        """TC-FL-044 Volunteer drawer does NOT show Nutrition Scan (CHW-only)."""
        login_as(app, "volunteer")
        time.sleep(3)
        open_drawer(app)
        time.sleep(1)
        assert not partial_text_exists(app, "Nutrition Scan", timeout=2), \
               "Volunteer drawer must NOT show 'Nutrition Scan'"
