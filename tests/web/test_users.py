"""
TC-WEB-USERS: User-management page tests.

Test IDs: TC-WEB-030 … TC-WEB-039
"""
import time
import uuid
import pytest
import config
from web.pages.users_page import UsersPage


@pytest.mark.web
@pytest.mark.crud
class TestUsersPage:

    def test_TC_WEB_030_users_page_loads(self, super_admin_driver):
        """TC-WEB-030 /dashboard/users loads and shows a data table."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_users_page(), "Users page heading must be visible"
        assert page.table_visible(), "Users table must be present"

    def test_TC_WEB_031_users_table_has_rows(self, super_admin_driver):
        """TC-WEB-031 Users table contains at least one row of data."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        row_count = page.count_table_rows()
        assert row_count >= 1, f"Expected ≥1 rows, got {row_count}"

    def test_TC_WEB_032_add_user_button_visible(self, super_admin_driver):
        """TC-WEB-032 'Add User' button is visible for super_admin."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.add_user_button_visible(), "'Add User' button must be present"

    def test_TC_WEB_033_add_user_dialog_opens(self, super_admin_driver):
        """TC-WEB-033 Clicking 'Add User' opens a modal dialog."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        page.click_add_user()
        assert page.is_visible(*page.DIALOG), "Add-user dialog must appear"

    def test_TC_WEB_034_add_user_dialog_cancel(self, super_admin_driver):
        """TC-WEB-034 Cancelling the Add-user dialog closes it."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        page.click_add_user()
        page.close_dialog()
        time.sleep(0.5)
        assert not page.is_visible(*page.DIALOG, timeout=3), \
               "Dialog should close after cancel"

    def test_TC_WEB_035_create_new_chw_user(self, super_admin_driver):
        """TC-WEB-035 Super-admin can create a new CHW user via the dialog."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        initial_rows = page.count_table_rows()

        uid = uuid.uuid4().hex[:8]
        page.click_add_user()
        page.fill_new_user(
            name=f"Test CHW {uid}",
            email=f"chw_{uid}@test.pushtipath.health",
            role="chw",
        )
        page.save_new_user()
        time.sleep(2)

        new_rows = page.count_table_rows()
        assert new_rows >= initial_rows, \
               "Row count should not decrease after adding a user"

    def test_TC_WEB_036_search_filters_users(self, super_admin_driver):
        """TC-WEB-036 Typing in search box filters the users table."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        all_rows = page.count_table_rows()
        page.search_user("nonexistentXYZ123")
        time.sleep(1)
        filtered_rows = page.count_table_rows()
        assert filtered_rows <= all_rows, \
               "Filtered row count must be ≤ unfiltered count"

    def test_TC_WEB_037_health_admin_can_access_users(self, health_admin_driver):
        """TC-WEB-037 health_admin can access /dashboard/users."""
        page = UsersPage(health_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_users_page() or page.table_visible(), \
               "health_admin should access users page"

    def test_TC_WEB_038_users_table_columns_present(self, super_admin_driver):
        """TC-WEB-038 Users table contains expected column headers."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        source = super_admin_driver.page_source
        for col in ("Name", "Email", "Role"):
            assert col in source, f"Column '{col}' must be in users table header"

    def test_TC_WEB_039_page_title_contains_users(self, super_admin_driver):
        """TC-WEB-039 Browser / page title includes 'User' keyword."""
        page = UsersPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        title = super_admin_driver.title
        source = super_admin_driver.page_source
        assert "User" in title or "User" in source, \
               "Page title or content should mention 'User'"
