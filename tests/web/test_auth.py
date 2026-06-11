"""
TC-WEB-AUTH: Authentication tests for the Next.js web dashboard.

Test IDs: TC-WEB-001 … TC-WEB-010
"""
import pytest
import config
from web.pages.login_page import LoginPage
from web.pages.dashboard_page import DashboardPage
from web.pages.sidebar import Sidebar


@pytest.mark.web
@pytest.mark.auth
@pytest.mark.smoke
class TestLoginPage:

    def test_TC_WEB_001_login_page_loads(self, driver):
        """TC-WEB-001 Login page renders with expected elements."""
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.navigate()

        assert page.is_on_login_page(), "Should be on /login"
        assert page.email_field_visible(), "Email field must be visible"
        assert page.is_visible(*page.PASSWORD_INPUT), "Password field must be visible"
        assert page.submit_button_enabled(), "Submit button must be enabled"

    def test_TC_WEB_002_logo_present_on_login(self, driver):
        """TC-WEB-002 PushtiPath logo / brand text visible on login page."""
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.logo_visible() or page.page_source_contains("PushtiPath") \
               or page.page_source_contains("PustiPath"), \
               "Brand name must appear on login page"

    def test_TC_WEB_003_root_redirects_to_login(self, driver):
        """TC-WEB-003 Unauthenticated visit to / redirects to /login."""
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.open("/")
        page.wait_for_url("/login", timeout=10)
        assert "/login" in driver.current_url, "Root should redirect to /login"

    def test_TC_WEB_004_unauthenticated_dashboard_redirects(self, driver):
        """TC-WEB-004 Unauthenticated visit to /dashboard redirects to /login."""
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.open("/dashboard")
        page.wait_for_url("/login", timeout=10)
        assert "/login" in driver.current_url

    def test_TC_WEB_005_login_super_admin(self, driver):
        """TC-WEB-005 Super-admin can log in and lands on /dashboard."""
        creds = config.WEB_USERS["super_admin"]
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.navigate()
        page.login(creds["email"], creds["password"])
        page.wait_for_url("/dashboard")

        assert "/dashboard" in driver.current_url, "Should reach dashboard after login"
        dash = DashboardPage(driver, config.WEB_BASE_URL)
        assert dash.is_on_dashboard(), "Dashboard content must be visible"

    def test_TC_WEB_006_login_health_admin(self, driver):
        """TC-WEB-006 Health-admin can log in and reaches dashboard."""
        creds = config.WEB_USERS["health_admin"]
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.navigate()
        page.login(creds["email"], creds["password"])
        page.wait_for_url("/dashboard")
        assert "/dashboard" in driver.current_url

    def test_TC_WEB_007_login_invalid_password(self, driver):
        """TC-WEB-007 Login with wrong password shows error; stays on /login."""
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.navigate()
        page.login("superadmin@pushtipath.health", "wrongpassword123")

        # Must stay on login page
        import time; time.sleep(2)
        assert "/login" in driver.current_url or "/dashboard" not in driver.current_url, \
               "Should not reach dashboard with wrong credentials"

    def test_TC_WEB_008_login_empty_email(self, driver):
        """TC-WEB-008 Submitting without email shows validation error."""
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.navigate()
        page.enter_password("SomePassword1!")
        page.submit()
        import time; time.sleep(1)
        assert "/login" in driver.current_url, "Should remain on login with empty email"

    def test_TC_WEB_009_login_empty_password(self, driver):
        """TC-WEB-009 Submitting without password shows validation error."""
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.navigate()
        page.enter_email("superadmin@pushtipath.health")
        page.submit()
        import time; time.sleep(1)
        assert "/login" in driver.current_url, "Should remain on login with empty password"

    def test_TC_WEB_010_password_toggle_visibility(self, driver):
        """TC-WEB-010 Password show/hide toggle changes input type."""
        page = LoginPage(driver, config.WEB_BASE_URL)
        page.navigate()
        page.enter_password("test1234")
        pw_input = page.find(*page.PASSWORD_INPUT)
        assert pw_input.get_attribute("type") == "password", "Should be masked initially"
        page.toggle_password_visibility()
        import time; time.sleep(0.5)
        assert pw_input.get_attribute("type") == "text", "Should be visible after toggle"

    def test_TC_WEB_011_logout_super_admin(self, super_admin_driver):
        """TC-WEB-011 Logout redirects back to /login."""
        sidebar = Sidebar(super_admin_driver, config.WEB_BASE_URL)
        assert sidebar.sidebar_visible(), "Sidebar must be visible after login"
        sidebar.logout()
        assert "/login" in super_admin_driver.current_url, \
               "Should redirect to /login after logout"

    def test_TC_WEB_012_cannot_access_dashboard_after_logout(self, super_admin_driver):
        """TC-WEB-012 After logout, accessing /dashboard redirects to /login."""
        sidebar = Sidebar(super_admin_driver, config.WEB_BASE_URL)
        sidebar.logout()
        page = LoginPage(super_admin_driver, config.WEB_BASE_URL)
        page.open("/dashboard")
        page.wait_for_url("/login", timeout=10)
        assert "/login" in super_admin_driver.current_url
