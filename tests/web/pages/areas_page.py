"""Page Object for /dashboard/areas."""
from selenium.webdriver.common.by import By
from .base_page import BasePage


class AreasPage(BasePage):
    HEADING         = (By.XPATH, "//h1[contains(text(),'Area')] | //h2[contains(text(),'Area')]")
    ADD_AREA_BTN    = (By.XPATH, "//button[contains(text(),'Add Area') or contains(text(),'New Area')]")
    TABLE           = (By.XPATH, "//table | //*[contains(@class,'table')]")
    TABLE_ROWS      = (By.XPATH, "//table//tbody//tr")

    # Add-area dialog
    DIALOG          = (By.XPATH, "//*[@role='dialog']")
    DIALOG_NAME     = (By.XPATH, "//*[@role='dialog']//input[@name='name' or @id='name' or @placeholder[contains(.,'Area name') or contains(.,'Name')]]")
    DIALOG_DIV_SEL  = (By.XPATH, "//*[@role='dialog']//select[contains(@name,'division') or contains(@id,'division')]")
    DIALOG_DIST_SEL = (By.XPATH, "//*[@role='dialog']//select[contains(@name,'district') or contains(@id,'district')]")
    DIALOG_SAVE_BTN = (By.XPATH, "//*[@role='dialog']//button[@type='submit' or contains(text(),'Save') or contains(text(),'Create')]")

    ASSIGN_CHW_BTN  = (By.XPATH, "//button[contains(text(),'Assign') or contains(text(),'CHW')]")

    def navigate(self):
        self.open("/dashboard/areas")
        return self

    def is_on_areas_page(self) -> bool:
        return self.is_visible(*self.HEADING) or self.page_source_contains("Area")

    def table_visible(self) -> bool:
        return self.is_visible(*self.TABLE)

    def count_rows(self) -> int:
        return len(self.find_all(*self.TABLE_ROWS))

    def click_add_area(self):
        self.click(*self.ADD_AREA_BTN)
        self.find(*self.DIALOG)

    def fill_area_name(self, name: str):
        self.type_into(*self.DIALOG_NAME, name)

    def save_area(self):
        self.click(*self.DIALOG_SAVE_BTN)

    def assign_chw_button_visible(self) -> bool:
        return self.is_visible(*self.ASSIGN_CHW_BTN)
