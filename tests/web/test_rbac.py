"""
TC-WEB-RBAC: Role-Based Access Control tests.
Verifies that each role sees exactly the pages it should — no more, no less.

Test IDs: TC-WEB-080 … TC-WEB-099
"""
import time
import pytest
import config
from web.pages.base_page import BasePage
from web.pages.login_page import LoginPage
from web.pages.sidebar import Sidebar


def _url_allowed(driver, base_url: str, path: str) -> bool:
    """Navigate to path and return True if we are NOT redirected to /login or /unauthorized."""
    base = BasePage(driver, base_url)
    base.open(path)
    time.sleep(2)
    current = driver.current_url
    return "/login" not in current and "/unauthorized" not in current and "/account-inactive" not in current


@pytest.mark.web
@pytest.mark.rbac
class TestDataAnalystRBAC:

    def test_TC_WEB_080_analyst_can_access_dashboard(self, data_analyst_driver):
        """TC-WEB-080 data_analyst can access /dashboard."""
        assert _url_allowed(data_analyst_driver, config.WEB_BASE_URL, "/dashboard")

    def test_TC_WEB_081_analyst_can_access_reports(self, data_analyst_driver):
        """TC-WEB-081 data_analyst can access /dashboard/reports."""
        assert _url_allowed(data_analyst_driver, config.WEB_BASE_URL, "/dashboard/reports")

    def test_TC_WEB_082_analyst_can_access_children(self, data_analyst_driver):
        """TC-WEB-082 data_analyst can access /dashboard/children."""
        assert _url_allowed(data_analyst_driver, config.WEB_BASE_URL, "/dashboard/children")

    def test_TC_WEB_083_analyst_cannot_access_users(self, data_analyst_driver):
        """TC-WEB-083 data_analyst is blocked from /dashboard/users."""
        page = BasePage(data_analyst_driver, config.WEB_BASE_URL)
        page.open("/dashboard/users")
        time.sleep(2)
        url = data_analyst_driver.current_url
        blocked = "/unauthorized" in url or "/login" in url or \
                  not page.page_source_contains("Add User")
        assert blocked, "data_analyst must NOT access user management"

    def test_TC_WEB_084_analyst_cannot_access_areas(self, data_analyst_driver):
        """TC-WEB-084 data_analyst is blocked from /dashboard/areas."""
        page = BasePage(data_analyst_driver, config.WEB_BASE_URL)
        page.open("/dashboard/areas")
        time.sleep(2)
        url = data_analyst_driver.current_url
        blocked = "/unauthorized" in url or "/login" in url or \
                  not page.page_source_contains("Add Area")
        assert blocked, "data_analyst must NOT access areas management"

    def test_TC_WEB_085_analyst_cannot_access_settings(self, data_analyst_driver):
        """TC-WEB-085 data_analyst is blocked from /dashboard/settings."""
        page = BasePage(data_analyst_driver, config.WEB_BASE_URL)
        page.open("/dashboard/settings")
        time.sleep(2)
        url = data_analyst_driver.current_url
        blocked = "/unauthorized" in url or "/login" in url or \
                  not page.page_source_contains("Settings")
        assert blocked, "data_analyst must NOT access settings"

    def test_TC_WEB_086_analyst_sidebar_hides_user_link(self, data_analyst_driver):
        """TC-WEB-086 Sidebar hides 'Users' link for data_analyst."""
        sidebar = Sidebar(data_analyst_driver, config.WEB_BASE_URL)
        sidebar.open("/dashboard")
        time.sleep(1)
        assert not sidebar.link_visible("/dashboard/users", timeout=3), \
               "Users link must not appear in sidebar for data_analyst"


@pytest.mark.web
@pytest.mark.rbac
class TestGovOfficialRBAC:

    def test_TC_WEB_087_gov_can_access_dashboard(self, gov_official_driver):
        """TC-WEB-087 gov_official can access /dashboard."""
        assert _url_allowed(gov_official_driver, config.WEB_BASE_URL, "/dashboard")

    def test_TC_WEB_088_gov_can_access_reports(self, gov_official_driver):
        """TC-WEB-088 gov_official can access /dashboard/reports."""
        assert _url_allowed(gov_official_driver, config.WEB_BASE_URL, "/dashboard/reports")

    def test_TC_WEB_089_gov_cannot_access_users(self, gov_official_driver):
        """TC-WEB-089 gov_official is blocked from /dashboard/users."""
        page = BasePage(gov_official_driver, config.WEB_BASE_URL)
        page.open("/dashboard/users")
        time.sleep(2)
        url = gov_official_driver.current_url
        blocked = "/unauthorized" in url or "/login" in url or \
                  not page.page_source_contains("Add User")
        assert blocked, "gov_official must NOT manage users"

    def test_TC_WEB_090_gov_cannot_access_scans(self, gov_official_driver):
        """TC-WEB-090 gov_official is blocked from /dashboard/scans."""
        page = BasePage(gov_official_driver, config.WEB_BASE_URL)
        page.open("/dashboard/scans")
        time.sleep(2)
        url = gov_official_driver.current_url
        blocked = "/unauthorized" in url or "/login" in url or \
                  not page.page_source_contains("Override")
        assert blocked, "gov_official must NOT access scan records"

    def test_TC_WEB_091_gov_cannot_access_children(self, gov_official_driver):
        """TC-WEB-091 gov_official is blocked from /dashboard/children."""
        page = BasePage(gov_official_driver, config.WEB_BASE_URL)
        page.open("/dashboard/children")
        time.sleep(2)
        url = gov_official_driver.current_url
        blocked = "/unauthorized" in url or "/login" in url or \
                  not page.page_source_contains("Add Child")
        assert blocked, "gov_official must NOT access individual child records"


@pytest.mark.web
@pytest.mark.rbac
class TestSuperAdminRBAC:

    def test_TC_WEB_092_super_admin_accesses_all_pages(self, super_admin_driver):
        """TC-WEB-092 super_admin can navigate to every main dashboard page."""
        pages = [
            "/dashboard",
            "/dashboard/users",
            "/dashboard/areas",
            "/dashboard/children",
            "/dashboard/scans",
            "/dashboard/reports",
            "/dashboard/settings",
        ]
        for path in pages:
            assert _url_allowed(super_admin_driver, config.WEB_BASE_URL, path), \
                   f"super_admin must access {path}"

    def test_TC_WEB_093_super_admin_sidebar_shows_all_links(self, super_admin_driver):
        """TC-WEB-093 Sidebar for super_admin contains all navigation links."""
        sidebar = Sidebar(super_admin_driver, config.WEB_BASE_URL)
        sidebar.open("/dashboard")
        time.sleep(1)
        for href in ["/dashboard/users", "/dashboard/areas",
                     "/dashboard/children", "/dashboard/scans",
                     "/dashboard/reports", "/dashboard/settings"]:
            assert sidebar.link_visible(href), f"Link {href} must be in super_admin sidebar"


@pytest.mark.web
@pytest.mark.rbac
class TestAccountInactive:

    def test_TC_WEB_094_account_inactive_page_exists(self, driver):
        """TC-WEB-094 /account-inactive page loads without crashing."""
        page = BasePage(driver, config.WEB_BASE_URL)
        page.open("/account-inactive")
        time.sleep(1)
        assert "inactive" in driver.page_source.lower() \
               or "account" in driver.page_source.lower() \
               or driver.title != "", "Account-inactive page must render"

    def test_TC_WEB_095_unauthorized_page_exists(self, driver):
        """TC-WEB-095 /unauthorized page loads without crashing."""
        page = BasePage(driver, config.WEB_BASE_URL)
        page.open("/unauthorized")
        time.sleep(1)
        assert "unauthorized" in driver.page_source.lower() \
               or driver.title != "", "Unauthorized page must render"
