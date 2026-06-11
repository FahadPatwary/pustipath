"""
TC-WEB-DASH: Dashboard page tests.

Test IDs: TC-WEB-020 … TC-WEB-029
"""
import pytest
import config
from web.pages.dashboard_page import DashboardPage
from web.pages.sidebar import Sidebar


@pytest.mark.web
@pytest.mark.smoke
class TestDashboard:

    def test_TC_WEB_020_dashboard_renders_for_super_admin(self, super_admin_driver):
        """TC-WEB-020 Dashboard page loads without error for super_admin."""
        dash = DashboardPage(super_admin_driver, config.WEB_BASE_URL)
        dash.navigate()
        assert dash.is_on_dashboard(), "Dashboard heading or content must be visible"

    def test_TC_WEB_021_stats_cards_visible(self, super_admin_driver):
        """TC-WEB-021 At least one stats card is rendered on the dashboard."""
        dash = DashboardPage(super_admin_driver, config.WEB_BASE_URL)
        dash.navigate()
        assert dash.stats_cards_visible(), "Stats cards must appear on dashboard"

    def test_TC_WEB_022_risk_chart_present(self, super_admin_driver):
        """TC-WEB-022 Risk breakdown chart renders on the dashboard."""
        dash = DashboardPage(super_admin_driver, config.WEB_BASE_URL)
        dash.navigate()
        assert dash.risk_chart_present(), "Risk breakdown chart (canvas) must be present"

    def test_TC_WEB_023_alerts_section_present(self, super_admin_driver):
        """TC-WEB-023 Recent alerts section is present on the dashboard."""
        dash = DashboardPage(super_admin_driver, config.WEB_BASE_URL)
        dash.navigate()
        assert dash.alerts_section_present() or dash.page_source_contains("alert"), \
               "Alerts section must exist on dashboard"

    def test_TC_WEB_024_sidebar_navigation_visible(self, super_admin_driver):
        """TC-WEB-024 Sidebar is visible and contains navigation links."""
        sidebar = Sidebar(super_admin_driver, config.WEB_BASE_URL)
        assert sidebar.sidebar_visible(), "Sidebar must be visible"
        assert sidebar.link_visible("/dashboard/users"), "Users link must be in sidebar"
        assert sidebar.link_visible("/dashboard/areas"), "Areas link must be in sidebar"
        assert sidebar.link_visible("/dashboard/children"), "Children link must be in sidebar"
        assert sidebar.link_visible("/dashboard/scans"), "Scans link must be in sidebar"
        assert sidebar.link_visible("/dashboard/reports"), "Reports link must be in sidebar"

    def test_TC_WEB_025_dashboard_renders_for_health_admin(self, health_admin_driver):
        """TC-WEB-025 Dashboard loads for health_admin role."""
        dash = DashboardPage(health_admin_driver, config.WEB_BASE_URL)
        dash.navigate()
        assert dash.is_on_dashboard()

    def test_TC_WEB_026_dashboard_renders_for_data_analyst(self, data_analyst_driver):
        """TC-WEB-026 Dashboard loads for data_analyst role."""
        dash = DashboardPage(data_analyst_driver, config.WEB_BASE_URL)
        dash.navigate()
        assert dash.is_on_dashboard()

    def test_TC_WEB_027_sidebar_navigate_to_users(self, super_admin_driver):
        """TC-WEB-027 Sidebar Users link navigates to /dashboard/users."""
        sidebar = Sidebar(super_admin_driver, config.WEB_BASE_URL)
        sidebar.go_to_users()
        assert "/dashboard/users" in super_admin_driver.current_url

    def test_TC_WEB_028_sidebar_navigate_to_areas(self, super_admin_driver):
        """TC-WEB-028 Sidebar Areas link navigates to /dashboard/areas."""
        sidebar = Sidebar(super_admin_driver, config.WEB_BASE_URL)
        sidebar.go_to_areas()
        assert "/dashboard/areas" in super_admin_driver.current_url

    def test_TC_WEB_029_sidebar_navigate_to_reports(self, super_admin_driver):
        """TC-WEB-029 Sidebar Reports link navigates to /dashboard/reports."""
        sidebar = Sidebar(super_admin_driver, config.WEB_BASE_URL)
        sidebar.go_to_reports()
        assert "/dashboard/reports" in super_admin_driver.current_url
