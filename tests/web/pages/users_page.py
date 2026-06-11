"""Page Object for /dashboard/users."""
from selenium.webdriver.common.by import By
from .base_page import BasePage


class UsersPage(BasePage):
    HEADING          = (By.XPATH, "//h1[contains(text(),'User')] | //h2[contains(text(),'User')]")
    ADD_USER_BTN     = (By.XPATH, "//button[contains(text(),'Add User') or contains(text(),'Add user') or contains(text(),'New User')]")
    TABLE            = (By.XPATH, "//table | //*[contains(@class,'table')]")
    TABLE_ROWS       = (By.XPATH, "//table//tbody//tr | //*[contains(@class,'table')]//tr[not(contains(@class,'header'))]")
    SEARCH_INPUT     = (By.XPATH, "//input[@type='search' or @placeholder[contains(.,'Search') or contains(.,'search')]]")
    ROLE_FILTER      = (By.XPATH, "//select | //*[contains(@class,'select') and contains(@class,'role')]")

    # Add-user dialog
    DIALOG           = (By.XPATH, "//*[@role='dialog'] | //*[contains(@class,'modal') or contains(@class,'dialog')]")
    DIALOG_NAME      = (By.XPATH, "//*[@role='dialog']//input[@id='name' or @name='name' or @placeholder[contains(.,'Name')]]")
    DIALOG_EMAIL     = (By.XPATH, "//*[@role='dialog']//input[@id='email' or @type='email']")
    DIALOG_ROLE_SEL  = (By.XPATH, "//*[@role='dialog']//select | //*[@role='dialog']//*[contains(@class,'select')]")
    DIALOG_SAVE_BTN  = (By.XPATH, "//*[@role='dialog']//button[@type='submit' or contains(text(),'Save') or contains(text(),'Create') or contains(text(),'Add')]")
    DIALOG_CLOSE_BTN = (By.XPATH, "//*[@role='dialog']//button[contains(text(),'Cancel') or contains(text(),'Close') or @aria-label='Close']")

    SUCCESS_TOAST    = (By.XPATH, "//*[contains(@class,'toast') or contains(@class,'alert') or contains(@class,'success')]")

    def navigate(self):
        self.open("/dashboard/users")
        return self

    def is_on_users_page(self) -> bool:
        return self.is_visible(*self.HEADING) or self.page_source_contains("Users")

    def table_visible(self) -> bool:
        return self.is_visible(*self.TABLE)

    def count_table_rows(self) -> int:
        rows = self.find_all(*self.TABLE_ROWS)
        return len(rows)

    def click_add_user(self):
        self.click(*self.ADD_USER_BTN)
        self.find(*self.DIALOG)
        return self

    def fill_new_user(self, name: str, email: str, role: str = "chw"):
        self.type_into(*self.DIALOG_NAME, name)
        self.type_into(*self.DIALOG_EMAIL, email)
        # attempt role selection
        try:
            from selenium.webdriver.support.ui import Select
            sel_el = self.find(*self.DIALOG_ROLE_SEL)
            Select(sel_el).select_by_value(role)
        except Exception:
            pass
        return self

    def save_new_user(self):
        self.click(*self.DIALOG_SAVE_BTN)
        return self

    def close_dialog(self):
        self.click(*self.DIALOG_CLOSE_BTN)
        return self

    def search_user(self, query: str):
        self.type_into(*self.SEARCH_INPUT, query)
        return self

    def add_user_button_visible(self) -> bool:
        return self.is_visible(*self.ADD_USER_BTN)
