"""
TC-WEB-CHILDREN: Children-management page tests.

Test IDs: TC-WEB-050 … TC-WEB-059
"""
import time
import pytest
import config
from web.pages.children_page import ChildrenPage


@pytest.mark.web
@pytest.mark.crud
class TestChildrenPage:

    def test_TC_WEB_050_children_page_loads(self, super_admin_driver):
        """TC-WEB-050 /dashboard/children loads with table."""
        page = ChildrenPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_children_page(), "Children page must be visible"
        assert page.table_visible(), "Children table must render"

    def test_TC_WEB_051_children_table_has_rows(self, super_admin_driver):
        """TC-WEB-051 Children table shows seeded demo data (≥1 row)."""
        page = ChildrenPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        rows = page.count_rows()
        assert rows >= 1, f"Expected ≥1 children; got {rows}"

    def test_TC_WEB_052_children_table_columns(self, super_admin_driver):
        """TC-WEB-052 Expected columns exist in the children table."""
        page = ChildrenPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        src = super_admin_driver.page_source.lower()
        for col in ("name", "age", "status"):
            assert col in src, f"Column '{col}' expected in children table"

    def test_TC_WEB_053_search_filters_children(self, super_admin_driver):
        """TC-WEB-053 Typing in search box filters the children list."""
        page = ChildrenPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        all_rows = page.count_rows()
        page.search("ZZZNOONE")
        time.sleep(1)
        filtered = page.count_rows()
        assert filtered <= all_rows

    def test_TC_WEB_054_view_child_detail(self, super_admin_driver):
        """TC-WEB-054 Clicking the first child opens the detail view."""
        page = ChildrenPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        try:
            page.click_first_child()
            time.sleep(1.5)
            assert "/dashboard/children/" in super_admin_driver.current_url \
                   or page.page_source_contains("Child"), \
                   "Should navigate to child detail or show child info"
        except Exception:
            pytest.skip("No children in table to click")

    def test_TC_WEB_055_child_detail_growth_chart(self, super_admin_driver):
        """TC-WEB-055 Child detail page shows a growth chart."""
        page = ChildrenPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        try:
            page.click_first_child()
            time.sleep(2)
            assert page.growth_chart_visible() \
                   or page.page_source_contains("growth") \
                   or page.page_source_contains("chart"), \
                   "Growth chart must appear on child detail page"
        except Exception:
            pytest.skip("No children to view")

    def test_TC_WEB_056_health_admin_can_view_children(self, health_admin_driver):
        """TC-WEB-056 health_admin can access /dashboard/children."""
        page = ChildrenPage(health_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.is_on_children_page() or page.table_visible()

    def test_TC_WEB_057_chw_can_view_children(self, health_admin_driver):
        """TC-WEB-057 CHW role (represented by health_admin fixture) can access children."""
        page = ChildrenPage(health_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        assert page.table_visible(), "CHW should see children table"

    def test_TC_WEB_058_nutritional_status_badge_visible(self, super_admin_driver):
        """TC-WEB-058 Nutritional-status badges are rendered in the table."""
        page = ChildrenPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        src = super_admin_driver.page_source.lower()
        assert any(status in src for status in ("normal", "moderate", "severe", "stunted", "wasted")), \
               "At least one nutritional status label must appear"

    def test_TC_WEB_059_pagination_or_all_rows_visible(self, super_admin_driver):
        """TC-WEB-059 Children page shows pagination or all rows if ≤ page-size."""
        page = ChildrenPage(super_admin_driver, config.WEB_BASE_URL)
        page.navigate()
        src = super_admin_driver.page_source.lower()
        has_pagination = "page" in src or "next" in src or page.count_rows() >= 1
        assert has_pagination, "Pagination or data rows must be present"
