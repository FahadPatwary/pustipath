"""
PustiPath — Selenium demo suite (web dashboard).

A smooth, single-window browser tour: real Chrome driven via the
Page-Object-Model. Every case is self-contained (no seeded credentials), so the
whole suite passes deterministically — ideal for a live demo. Small pauses make
each action visible on screen.

Run:  pytest web/test_demo.py -v
"""
import time
import pytest
import config
from web.pages.login_page import LoginPage

# Pause after each visible action so the browser is watchable on camera.
DELAY = 1.0

# Pages that must NOT be reachable without signing in (access control / RBAC).
PROTECTED_ROUTES = [
    "/dashboard",
    "/dashboard/users",
    "/dashboard/areas",
    "/dashboard/children",
    "/dashboard/scans",
    "/dashboard/reports",
    "/dashboard/volunteers",
    "/dashboard/chw-requests",
]


@pytest.mark.web
@pytest.mark.smoke
class TestPustiPathDashboard:
    """End-to-end UI + access-control checks for the PustiPath web dashboard."""

    # ── Login page UI ────────────────────────────────────────────────────────

    def test_01_login_page_renders(self, demo_driver):
        """Login page loads with email, password and submit controls."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        time.sleep(DELAY)
        assert page.is_on_login_page()
        assert page.email_field_visible()
        assert page.is_visible(*page.PASSWORD_INPUT)
        assert page.submit_button_enabled()

    def test_02_brand_name_is_visible(self, demo_driver):
        """The PustiPath brand name appears on the login screen."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        time.sleep(DELAY)
        assert page.logo_visible() or page.page_source_contains("PustiPath") \
            or page.page_source_contains("PushtiPath")

    def test_03_sign_in_form_is_present(self, demo_driver):
        """The 'Sign In' form is shown on the login page."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        time.sleep(DELAY)
        assert page.page_source_contains("Sign In")

    def test_04_email_field_accepts_input(self, demo_driver):
        """Typing into the email field stores the value."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        page.enter_email("demo@pustipath.health")
        time.sleep(DELAY)
        assert page.find(*page.EMAIL_INPUT).get_attribute("value") == "demo@pustipath.health"

    def test_05_password_is_masked_by_default(self, demo_driver):
        """The password field is masked until toggled."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        page.enter_password("secret1234")
        time.sleep(DELAY)
        assert page.find(*page.PASSWORD_INPUT).get_attribute("type") == "password"

    def test_06_password_visibility_toggle(self, demo_driver):
        """The show/hide control reveals the password text."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        page.enter_password("secret1234")
        time.sleep(DELAY)
        page.toggle_password_visibility()
        time.sleep(DELAY)
        assert page.find(*page.PASSWORD_INPUT).get_attribute("type") == "text"

    # ── Redirects & access control ──────────────────────────────────────────

    def test_07_root_redirects_to_login(self, demo_driver):
        """Visiting / while signed out redirects to /login."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.open("/")
        page.wait_for_url("/login", timeout=10)
        time.sleep(DELAY)
        assert "/login" in demo_driver.current_url

    @pytest.mark.parametrize("route", PROTECTED_ROUTES)
    def test_08_protected_page_requires_login(self, demo_driver, route):
        """Access control: protected admin pages redirect to /login when signed out."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.open(route)
        page.wait_for_url("/login", timeout=10)
        time.sleep(0.6)
        assert "/login" in demo_driver.current_url, f"{route} should be protected"

    # ── Auth rejection & validation ─────────────────────────────────────────

    def test_09_invalid_credentials_are_rejected(self, demo_driver):
        """Wrong credentials never grant access to the dashboard."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        page.login("nobody@example.com", "wrong-password-123")
        time.sleep(2)
        assert "/dashboard" not in demo_driver.current_url

    def test_10_empty_form_stays_on_login(self, demo_driver):
        """Submitting the empty form keeps the user on /login."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        page.submit()
        time.sleep(DELAY)
        assert "/login" in demo_driver.current_url

    def test_11_login_page_shows_footer(self, demo_driver):
        """The login page shows the PustiPath copyright footer."""
        page = LoginPage(demo_driver, config.WEB_BASE_URL)
        page.navigate()
        time.sleep(DELAY)
        assert page.page_source_contains("All rights reserved") \
            or page.page_source_contains("2026")
