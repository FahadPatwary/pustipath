"""Page Object for /dashboard/children and /dashboard/children/[id]."""
from selenium.webdriver.common.by import By
from .base_page import BasePage


class ChildrenPage(BasePage):
    HEADING         = (By.XPATH, "//h1[contains(text(),'Child') or contains(text(),'Children')]")
    TABLE           = (By.XPATH, "//table | //*[contains(@class,'table')]")
    TABLE_ROWS      = (By.XPATH, "//table//tbody//tr")
    SEARCH_INPUT    = (By.XPATH, "//input[@type='search' or @placeholder[contains(.,'Search') or contains(.,'search')]]")
    STATUS_FILTER   = (By.XPATH, "//select | //*[contains(@class,'filter')]")
    VIEW_BTN        = (By.XPATH, "(//button[contains(text(),'View')] | //a[contains(text(),'View')])[1]")

    # Child detail page
    GROWTH_CHART    = (By.XPATH, "//*[contains(@class,'chart') or contains(@class,'Chart') or .//canvas]")
    CHILD_NAME_H    = (By.XPATH, "//h1 | //h2 | //h3")
    BACK_BTN        = (By.XPATH, "//button[contains(text(),'Back')] | //a[contains(text(),'Back')]")

    def navigate(self):
        self.open("/dashboard/children")
        return self

    def navigate_to_child(self, child_id: str):
        self.open(f"/dashboard/children/{child_id}")
        return self

    def is_on_children_page(self) -> bool:
        return self.is_visible(*self.HEADING) or self.page_source_contains("Children")

    def table_visible(self) -> bool:
        return self.is_visible(*self.TABLE)

    def count_rows(self) -> int:
        return len(self.find_all(*self.TABLE_ROWS))

    def search(self, query: str):
        self.type_into(*self.SEARCH_INPUT, query)
        return self

    def click_first_child(self):
        self.click(*self.VIEW_BTN)
        return self

    def growth_chart_visible(self) -> bool:
        return self.is_visible(*self.GROWTH_CHART)
