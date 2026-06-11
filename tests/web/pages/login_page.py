"""Page Object for /login."""
from selenium.webdriver.common.by import By
from .base_page import BasePage


class LoginPage(BasePage):
    # Locators
    EMAIL_INPUT      = (By.ID, "email")
    PASSWORD_INPUT   = (By.ID, "password")
    SHOW_PASS_BTN    = (By.XPATH, "//button[@type='button' and .//*[local-name()='svg']]")
    SUBMIT_BTN       = (By.XPATH, "//button[@type='submit']")
    ERROR_MESSAGE    = (By.XPATH, "//*[contains(@class,'text-red') or contains(@class,'alert-error') or contains(@class,'error')]")
    LOGO_TEXT        = (By.XPATH, "//*[contains(text(),'PushtiPath') or contains(text(),'PustiPath')]")

    def navigate(self):
        self.open("/login")
        return self

    def enter_email(self, email: str):
        self.type_into(*self.EMAIL_INPUT, email)
        return self

    def enter_password(self, password: str):
        self.type_into(*self.PASSWORD_INPUT, password)
        return self

    def toggle_password_visibility(self):
        self.click(*self.SHOW_PASS_BTN)
        return self

    def submit(self):
        self.click(*self.SUBMIT_BTN)
        return self

    def login(self, email: str, password: str):
        self.enter_email(email)
        self.enter_password(password)
        self.submit()
        return self

    def get_error_message(self) -> str:
        return self.text_of(*self.ERROR_MESSAGE)

    def is_on_login_page(self) -> bool:
        return "/login" in self.current_path()

    def logo_visible(self) -> bool:
        return self.is_visible(*self.LOGO_TEXT)

    def email_field_visible(self) -> bool:
        return self.is_visible(*self.EMAIL_INPUT)

    def submit_button_enabled(self) -> bool:
        btn = self.find(*self.SUBMIT_BTN)
        return btn.is_enabled()
