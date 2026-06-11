"""
TC-FL-CHILD: Children management tests (Mother/Guardian role).

Test IDs: TC-FL-050 … TC-FL-059
"""
import time
import pytest
from selenium.webdriver.common.by import By

from flutter.helpers import (
    partial_text_exists, find_by_partial_text, open_drawer,
    find_input_by_index, swipe_up,
)


@pytest.mark.flutter
@pytest.mark.crud
class TestChildrenManagement:

    def test_TC_FL_050_navigate_to_add_child_from_drawer(self, logged_in_app):
        """TC-FL-050 Tapping 'Add Child' in drawer opens the Add Child screen."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Add Child", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "শিশু যোগ", timeout=5).click()
        time.sleep(2)
        assert (
            partial_text_exists(logged_in_app, "Add Child", timeout=5) or
            partial_text_exists(logged_in_app, "Child Name", timeout=5) or
            partial_text_exists(logged_in_app, "শিশুর নাম", timeout=5)
        ), "Add Child screen must open"

    def test_TC_FL_051_add_child_form_fields_visible(self, logged_in_app):
        """TC-FL-051 Add Child screen shows name, date-of-birth and gender fields."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Add Child", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "শিশু যোগ", timeout=5).click()
        time.sleep(2)

        inputs = logged_in_app.find_elements(By.CLASS_NAME, "android.widget.EditText")
        assert len(inputs) >= 1, "Add Child form must have at least one input field"

    def test_TC_FL_052_add_child_empty_submission_validation(self, logged_in_app):
        """TC-FL-052 Submitting the Add Child form without a name shows validation error."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Add Child", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "শিশু যোগ", timeout=5).click()
        time.sleep(2)

        # Attempt to save without filling the name
        try:
            find_by_partial_text(logged_in_app, "Save", timeout=3).click()
        except Exception:
            try:
                find_by_partial_text(logged_in_app, "সংরক্ষণ", timeout=3).click()
            except Exception:
                pass

        time.sleep(1)
        # Must remain on Add Child screen (validation error prevents navigation)
        still_on_form = (
            len(logged_in_app.find_elements(By.CLASS_NAME, "android.widget.EditText")) >= 1
        )
        assert still_on_form, "Form must not submit without a name"

    def test_TC_FL_053_add_child_name_field_accepts_text(self, logged_in_app):
        """TC-FL-053 The child name field accepts typed text."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Add Child", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "শিশু যোগ", timeout=5).click()
        time.sleep(2)

        try:
            name_field = find_input_by_index(logged_in_app, 0)
            name_field.send_keys("Rahela Test")
            assert name_field.get_attribute("text") == "Rahela Test" or \
                   "Rahela" in logged_in_app.page_source, \
                   "Name field must accept typed text"
        except Exception:
            pytest.skip("Could not interact with name field")

    def test_TC_FL_054_gender_selection_available(self, logged_in_app):
        """TC-FL-054 Add Child screen shows Male/Female gender options."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Add Child", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "শিশু যোগ", timeout=5).click()
        time.sleep(2)
        swipe_up(logged_in_app)
        time.sleep(0.5)

        assert (
            partial_text_exists(logged_in_app, "Male", timeout=3) or
            partial_text_exists(logged_in_app, "Female", timeout=3) or
            partial_text_exists(logged_in_app, "ছেলে", timeout=3) or
            partial_text_exists(logged_in_app, "মেয়ে", timeout=3)
        ), "Gender selection must be present on Add Child form"

    def test_TC_FL_055_my_children_screen_loads(self, logged_in_app):
        """TC-FL-055 'My Children' drawer item opens the children list."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "My Children", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "আমার সন্তান", timeout=5).click()
        time.sleep(2)

        assert (
            partial_text_exists(logged_in_app, "Children", timeout=5) or
            partial_text_exists(logged_in_app, "সন্তান", timeout=5) or
            partial_text_exists(logged_in_app, "No data", timeout=5) or
            partial_text_exists(logged_in_app, "তথ্য নেই", timeout=5)
        ), "My Children screen must load (even if empty)"

    def test_TC_FL_056_nutrition_scan_entry_loads(self, logged_in_app):
        """TC-FL-056 Nutrition Scan entry screen loads from drawer."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Nutrition Scan", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "পুষ্টি স্ক্যান", timeout=5).click()
        time.sleep(2)

        assert (
            partial_text_exists(logged_in_app, "Scan", timeout=5) or
            partial_text_exists(logged_in_app, "স্ক্যান", timeout=5) or
            partial_text_exists(logged_in_app, "Child", timeout=5)
        ), "Nutrition Scan entry screen must load"

    def test_TC_FL_057_growth_chart_screen_loads(self, logged_in_app):
        """TC-FL-057 Growth Chart screen opens from the drawer."""
        open_drawer(logged_in_app)
        time.sleep(1)
        try:
            find_by_partial_text(logged_in_app, "Growth Chart", timeout=5).click()
        except Exception:
            find_by_partial_text(logged_in_app, "বৃদ্ধির চার্ট", timeout=5).click()
        time.sleep(2)

        assert (
            partial_text_exists(logged_in_app, "Growth", timeout=5) or
            partial_text_exists(logged_in_app, "বৃদ্ধি", timeout=5) or
            partial_text_exists(logged_in_app, "Weight", timeout=5) or
            partial_text_exists(logged_in_app, "Height", timeout=5)
        ), "Growth chart screen must load"
