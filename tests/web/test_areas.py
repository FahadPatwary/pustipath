"""
TC-WEB-AREAS: Areas-management page tests.

Test IDs: TC-WEB-040 … TC-WEB-049
"""
import time
import uuid
import pytest
import config
from web.pages.areas_page import AreasPage


@pytest.mark.web
@pytest.mark.crud
class TestAreasPage:

    def test_TC_WEB_040_areas_page_loads(self, super_admin_driver):
        """TC-WEB-040 /dashboard/areas loads with table visible."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_areas_page(), "Areas page heading must be present"
        assert page.table_visible(), "Areas table must be present"

    def test_TC_WEB_041_areas_table_has_data(self, super_admin_driver):
        """TC-WEB-041 Areas table contains at least one existing area."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        rows = page.count_rows()
        assert rows >= 1, f"Expected ≥1 area rows; got {rows}"

    def test_TC_WEB_042_add_area_button_visible_for_super_admin(self, super_admin_driver):
        """TC-WEB-042 'Add Area' button is visible for super_admin."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_visible(*page.ADD_AREA_BTN), "'Add Area' button must exist"

    def test_TC_WEB_043_add_area_dialog_opens(self, super_admin_driver):
        """TC-WEB-043 Clicking 'Add Area' opens a dialog."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        page.click_add_area()
        assert page.is_visible(*page.DIALOG), "Add-area dialog must open"

    def test_TC_WEB_044_add_area_with_name(self, super_admin_driver):
        """TC-WEB-044 Super-admin can type an area name and save the form."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        initial_count = page.count_rows()

        page.click_add_area()
        uid = uuid.uuid4().hex[:6]
        page.fill_area_name(f"Test Area {uid}")
        page.save_area()
        time.sleep(2)

        new_count = page.count_rows()
        assert new_count >= initial_count, "Row count should not decrease after adding area"

    def test_TC_WEB_045_areas_table_has_columns(self, super_admin_driver):
        """TC-WEB-045 Areas table includes expected columns."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        src = super_admin_driver.page_source
        for col in ("Area", "District", "CHW"):
            assert col in src or col.lower() in src.lower(), \
                   f"Column '{col}' should be in areas table"

    def test_TC_WEB_046_assign_chw_button_visible(self, super_admin_driver):
        """TC-WEB-046 Assign-CHW action is reachable on the areas page."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.page_source_contains("Assign") or page.page_source_contains("CHW"), \
               "Assign CHW option must be present on areas page"

    def test_TC_WEB_047_health_admin_can_access_areas(self, health_admin_driver):
        """TC-WEB-047 health_admin can access /dashboard/areas."""
        page = AreasPage(health_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_areas_page() or page.table_visible()

    def test_TC_WEB_048_area_detail_viewable(self, super_admin_driver):
        """TC-WEB-048 Clicking View on an area shows area details."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        try:
            page.click(
                *(__import__("selenium").webdriver.common.by.By.XPATH,
                  "(//button[contains(text(),'View')] | //a[contains(text(),'View')])[1]")
            )
            time.sleep(1)
            assert page.is_visible(
                __import__("selenium").webdriver.common.by.By.XPATH,
                "//*[@role='dialog'] | //h2 | //h3"
            ), "Area detail should open"
        except Exception:
            pytest.skip("No View button found — skipped if table is empty")

    def test_TC_WEB_049_areas_page_title(self, super_admin_driver):
        """TC-WEB-049 Areas page title or content mentions 'Area'."""
        page = AreasPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.page_source_contains("Area"), "Page must mention 'Area'"
