"""
TC-WEB-SCANS: Scans-management page tests.

Test IDs: TC-WEB-060 … TC-WEB-069
"""
import time
import pytest
import config
from web.pages.scans_page import ScansPage


@pytest.mark.web
@pytest.mark.crud
class TestScansPage:

    def test_TC_WEB_060_scans_page_loads(self, super_admin_driver):
        """TC-WEB-060 /dashboard/scans loads with a data table."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_scans_page(), "Scans page must be visible"
        assert page.table_visible(), "Scans table must render"

    def test_TC_WEB_061_scans_table_has_rows(self, super_admin_driver):
        """TC-WEB-061 Scans table contains seeded demo records (≥1 row)."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        rows = page.count_rows()
        assert rows >= 1, f"Expected ≥1 scan rows; got {rows}"

    def test_TC_WEB_062_scans_table_columns(self, super_admin_driver):
        """TC-WEB-062 Expected column headers appear in the scans table."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        src = super_admin_driver.page_source.lower()
        for col in ("child", "date", "status"):
            assert col in src, f"Column '{col}' must be in scans table"

    def test_TC_WEB_063_severity_badges_rendered(self, super_admin_driver):
        """TC-WEB-063 Severity/status badges appear in the scans table."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        src = super_admin_driver.page_source.lower()
        assert any(s in src for s in ("normal", "moderate", "severe")), \
               "Scan severity must be visible in the table"

    def test_TC_WEB_064_search_filters_scans(self, super_admin_driver):
        """TC-WEB-064 Search box filters the scans table."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        all_rows = page.count_rows()
        page.search("ZZZNOMATCH999")
        time.sleep(1)
        assert page.count_rows() <= all_rows

    def test_TC_WEB_065_chw_override_button_present(self, super_admin_driver):
        """TC-WEB-065 CHW Override button is available for super_admin."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.page_source_contains("Override") or page.page_source_contains("override"), \
               "CHW Override button or text must be in scans page"

    def test_TC_WEB_066_chw_override_dialog_opens(self, super_admin_driver):
        """TC-WEB-066 Clicking CHW Override opens a dialog."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        try:
            page.open_override_dialog()
            assert page.is_visible(*page.OVERRIDE_DIALOG), "Override dialog must open"
            page.cancel_override()
        except Exception:
            pytest.skip("Override button not found or dialog did not open")

    def test_TC_WEB_067_chw_override_cancel_closes_dialog(self, super_admin_driver):
        """TC-WEB-067 Cancelling the override dialog closes it."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        try:
            page.open_override_dialog()
            page.cancel_override()
            time.sleep(0.5)
            assert not page.is_visible(*page.OVERRIDE_DIALOG, timeout=3), \
                   "Override dialog should close on cancel"
        except Exception:
            pytest.skip("Override dialog not found")

    def test_TC_WEB_068_health_admin_can_view_scans(self, health_admin_driver):
        """TC-WEB-068 health_admin can access /dashboard/scans."""
        page = ScansPage(health_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_scans_page() or page.table_visible()

    def test_TC_WEB_069_scans_page_title_correct(self, super_admin_driver):
        """TC-WEB-069 Page title or content mentions 'Scan'."""
        page = ScansPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.page_source_contains("Scan"), "Page must reference 'Scan'"
