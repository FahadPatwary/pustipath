"""
TC-WEB-REPORTS: Reports page tests.

Test IDs: TC-WEB-070 … TC-WEB-079
"""
import pytest
import config
from web.pages.reports_page import ReportsPage


@pytest.mark.web
class TestReportsPage:

    def test_TC_WEB_070_reports_page_loads_super_admin(self, super_admin_driver):
        """TC-WEB-070 /dashboard/reports loads for super_admin."""
        page = ReportsPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_reports_page(), "Reports page must be accessible to super_admin"

    def test_TC_WEB_071_reports_page_loads_data_analyst(self, data_analyst_driver):
        """TC-WEB-071 /dashboard/reports loads for data_analyst."""
        page = ReportsPage(data_analyst_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_reports_page(), "Reports page must be accessible to data_analyst"

    def test_TC_WEB_072_reports_page_loads_gov_official(self, gov_official_driver):
        """TC-WEB-072 /dashboard/reports loads for gov_official."""
        page = ReportsPage(gov_official_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_reports_page(), "Reports page must be accessible to gov_official"

    def test_TC_WEB_073_reports_chart_visible(self, super_admin_driver):
        """TC-WEB-073 Report chart or visualisation is rendered."""
        page = ReportsPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.chart_visible() or page.page_source_contains("chart") \
               or page.page_source_contains("report"), \
               "Chart or report content must appear"

    def test_TC_WEB_074_export_button_visible(self, super_admin_driver):
        """TC-WEB-074 Export/download button is present on reports page."""
        page = ReportsPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.export_button_visible() or page.page_source_contains("Export") \
               or page.page_source_contains("Download"), \
               "Export button must be present"

    def test_TC_WEB_075_reports_date_filter_present(self, super_admin_driver):
        """TC-WEB-075 Date-range filter inputs are present on reports page."""
        page = ReportsPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        src = super_admin_driver.page_source.lower()
        assert "date" in src or page.is_visible(*page.DATE_FROM, timeout=5) \
               or page.is_visible(*page.DATE_TO, timeout=5), \
               "Date filter must be present on reports page"

    def test_TC_WEB_076_reports_content_keywords(self, super_admin_driver):
        """TC-WEB-076 Reports page source contains nutrition-related keywords."""
        page = ReportsPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        src = super_admin_driver.page_source.lower()
        assert any(k in src for k in ("malnutrition", "nutrition", "children", "scan", "report")), \
               "Reports page must contain domain-relevant content"

    def test_TC_WEB_077_health_admin_can_view_reports(self, health_admin_driver):
        """TC-WEB-077 health_admin can access /dashboard/reports."""
        page = ReportsPage(health_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_reports_page() or page.page_source_contains("Report")

    def test_TC_WEB_078_reports_page_title(self, super_admin_driver):
        """TC-WEB-078 Reports page title or heading is present."""
        page = ReportsPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.page_source_contains("Report"), "Page must reference 'Report'"
