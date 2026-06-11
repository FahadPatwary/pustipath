"""Page Object for /dashboard/reports."""
from selenium.webdriver.common.by import By
from .base_page import BasePage


class ReportsPage(BasePage):
    HEADING       = (By.XPATH, "//h1[contains(text(),'Report')] | //h2[contains(text(),'Report')]")
    DATE_FROM     = (By.XPATH, "//input[@type='date'][1] | //input[@name='from' or @id='from']")
    DATE_TO       = (By.XPATH, "//input[@type='date'][2] | //input[@name='to' or @id='to']")
    EXPORT_BTN    = (By.XPATH, "//button[contains(text(),'Export') or contains(text(),'Download')]")
    CHART         = (By.XPATH, "//*[contains(@class,'chart') or .//canvas]")
    TABLE         = (By.XPATH, "//table")
    FILTER_BTN    = (By.XPATH, "//button[contains(text(),'Filter') or contains(text(),'Apply')]")

    def navigate(self):
        self.open("/dashboard/reports")
        return self

    def is_on_reports_page(self) -> bool:
        return self.is_visible(*self.HEADING) or self.page_source_contains("Report")

    def set_date_from(self, date_str: str):
        self.type_into(*self.DATE_FROM, date_str)

    def set_date_to(self, date_str: str):
        self.type_into(*self.DATE_TO, date_str)

    def click_export(self):
        self.click(*self.EXPORT_BTN)

    def export_button_visible(self) -> bool:
        return self.is_visible(*self.EXPORT_BTN)

    def chart_visible(self) -> bool:
        return self.is_visible(*self.CHART)
