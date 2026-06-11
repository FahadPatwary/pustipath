"""Page Object for /dashboard/scans."""
from selenium.webdriver.common.by import By
from .base_page import BasePage


class ScansPage(BasePage):
    HEADING          = (By.XPATH, "//h1[contains(text(),'Scan')] | //h2[contains(text(),'Scan')]")
    TABLE            = (By.XPATH, "//table | //*[contains(@class,'table')]")
    TABLE_ROWS       = (By.XPATH, "//table//tbody//tr")
    SEARCH_INPUT     = (By.XPATH, "//input[@type='search' or @placeholder[contains(.,'Search') or contains(.,'search')]]")
    STATUS_FILTER    = (By.XPATH, "//select[contains(@name,'status') or contains(@id,'status')]")

    # CHW override dialog
    OVERRIDE_BTN     = (By.XPATH, "//button[contains(text(),'Override') or contains(text(),'override') or contains(text(),'CHW Override')]")
    OVERRIDE_DIALOG  = (By.XPATH, "//*[@role='dialog']")
    OVERRIDE_NOTES   = (By.XPATH, "//*[@role='dialog']//textarea | //*[@role='dialog']//input[@name='notes']")
    OVERRIDE_CONFIRM = (By.XPATH, "//*[@role='dialog']//button[@type='submit' or contains(text(),'Confirm') or contains(text(),'Save')]")
    OVERRIDE_CANCEL  = (By.XPATH, "//*[@role='dialog']//button[contains(text(),'Cancel')]")

    SEVERITY_BADGE   = (By.XPATH, "//*[contains(@class,'badge') or contains(@class,'Badge')]")

    def navigate(self):
        self.open("/dashboard/scans")
        return self

    def is_on_scans_page(self) -> bool:
        return self.is_visible(*self.HEADING) or self.page_source_contains("Scan")

    def table_visible(self) -> bool:
        return self.is_visible(*self.TABLE)

    def count_rows(self) -> int:
        return len(self.find_all(*self.TABLE_ROWS))

    def search(self, query: str):
        self.type_into(*self.SEARCH_INPUT, query)
        return self

    def open_override_dialog(self):
        self.click(*self.OVERRIDE_BTN)
        self.find(*self.OVERRIDE_DIALOG)
        return self

    def fill_override_notes(self, notes: str):
        self.type_into(*self.OVERRIDE_NOTES, notes)
        return self

    def confirm_override(self):
        self.click(*self.OVERRIDE_CONFIRM)
        return self

    def cancel_override(self):
        self.click(*self.OVERRIDE_CANCEL)
        return self

    def severity_badges_visible(self) -> bool:
        return self.is_visible(*self.SEVERITY_BADGE)
