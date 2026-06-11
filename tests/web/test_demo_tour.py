"""
PustiPath — authenticated dashboard tour (Selenium demo).

Logs in as a super-admin ONCE, then drives a single Chrome window through every
major admin page — showing the real dashboard, users, CHW approvals, areas,
volunteers, children, scans, reports and content. Visual and impressive for a
live demo (each navigation pauses so it's watchable).

Requires a valid super-admin login (config.WEB_USERS['super_admin']).
Run:  pytest web/test_demo_tour.py -v
"""
import time
import pytest
import config

# Pause on each page so the real data is visible on camera.
DELAY = 1.6

# (route, human label) — the order the demo walks through the dashboard.
TOUR = [
    ("/dashboard", "Dashboard overview"),
    ("/dashboard/users", "User management"),
    ("/dashboard/chw-requests", "CHW approval board"),
    ("/dashboard/areas", "Areas & CHW assignment"),
    ("/dashboard/volunteers", "Volunteer management"),
    ("/dashboard/children", "Children registry"),
    ("/dashboard/scans", "Scan results"),
    ("/dashboard/reports", "Reports & analytics"),
    ("/dashboard/content/recipes", "Recipe content"),
]


@pytest.mark.web
@pytest.mark.smoke
class TestDashboardTour:
    """A logged-in super-admin can reach every major dashboard page."""

    def test_00_super_admin_logs_in(self, super_admin_session):
        """Super-admin login succeeds and lands on the dashboard."""
        time.sleep(DELAY)
        assert "/dashboard" in super_admin_session.current_url, \
            "Super-admin should land on the dashboard after login"

    @pytest.mark.parametrize("route,label", TOUR, ids=[t[1] for t in TOUR])
    def test_01_can_open_dashboard_page(self, super_admin_session, route, label):
        """Each major admin page opens for an authenticated super-admin."""
        driver = super_admin_session
        driver.get(config.WEB_BASE_URL + route)
        time.sleep(DELAY)
        assert route in driver.current_url, f"{label}: should be on {route}"
        assert "/login" not in driver.current_url, \
            f"{label}: super-admin must stay authenticated"
        assert "/unauthorized" not in driver.current_url, \
            f"{label}: super-admin must have access"
