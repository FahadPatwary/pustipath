"""Base Page Object — shared helpers for all web pages."""
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.common.by import By
from selenium.common.exceptions import TimeoutException, NoSuchElementException


class BasePage:
    def __init__(self, driver, base_url: str):
        self.driver = driver
        self.base_url = base_url
        self.wait = WebDriverWait(driver, timeout=15)
        self.short_wait = WebDriverWait(driver, timeout=5)

    # ------------------------------------------------------------------
    # Navigation helpers
    # ------------------------------------------------------------------
    def open(self, path: str = ""):
        self.driver.get(self.base_url + path)

    def current_path(self) -> str:
        return self.driver.current_url.replace(self.base_url, "")

    # ------------------------------------------------------------------
    # Element helpers
    # ------------------------------------------------------------------
    def find(self, by: By, locator: str):
        return self.wait.until(EC.presence_of_element_located((by, locator)))

    def find_clickable(self, by: By, locator: str):
        return self.wait.until(EC.element_to_be_clickable((by, locator)))

    def find_all(self, by: By, locator: str):
        self.wait.until(EC.presence_of_element_located((by, locator)))
        return self.driver.find_elements(by, locator)

    def click(self, by: By, locator: str):
        self.find_clickable(by, locator).click()

    def type_into(self, by: By, locator: str, text: str):
        el = self.find_clickable(by, locator)
        el.clear()
        el.send_keys(text)

    def text_of(self, by: By, locator: str) -> str:
        return self.find(by, locator).text.strip()

    def is_visible(self, by: By, locator: str, timeout: float = 5) -> bool:
        try:
            WebDriverWait(self.driver, timeout).until(
                EC.visibility_of_element_located((by, locator))
            )
            return True
        except TimeoutException:
            return False

    def wait_for_url(self, path: str, timeout: float = 15):
        WebDriverWait(self.driver, timeout).until(
            EC.url_contains(path)
        )

    def wait_for_text(self, by: By, locator: str, text: str, timeout: float = 10):
        WebDriverWait(self.driver, timeout).until(
            EC.text_to_be_present_in_element((by, locator), text)
        )

    def get_title(self) -> str:
        return self.driver.title

    def page_source_contains(self, text: str) -> bool:
        return text in self.driver.page_source
