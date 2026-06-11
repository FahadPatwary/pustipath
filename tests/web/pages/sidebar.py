"""Page Object for the sidebar navigation."""
from selenium.webdriver.common.by import By
from .base_page import BasePage


class Sidebar(BasePage):
    SIDEBAR           = (By.XPATH, "//nav | //aside")
    DASHBOARD_LINK    = (By.XPATH, "//a[contains(@href,'/dashboard') and not(contains(@href,'/dashboard/'))]")
    USERS_LINK        = (By.XPATH, "//a[contains(@href,'/dashboard/users')]")
    AREAS_LINK        = (By.XPATH, "//a[contains(@href,'/dashboard/areas')]")
    CHILDREN_LINK     = (By.XPATH, "//a[contains(@href,'/dashboard/children')]")
    SCANS_LINK        = (By.XPATH, "//a[contains(@href,'/dashboard/scans')]")
    REPORTS_LINK      = (By.XPATH, "//a[contains(@href,'/dashboard/reports')]")
    SETTINGS_LINK     = (By.XPATH, "//a[contains(@href,'/dashboard/settings')]")
    MODULES_LINK      = (By.XPATH, "//a[contains(@href,'/dashboard/content/modules')]")
    RECIPES_LINK      = (By.XPATH, "//a[contains(@href,'/dashboard/content/recipes')]")
    LOGOUT_BTN        = (By.XPATH, "//button[contains(text(),'Logout') or contains(text(),'Sign out') or contains(text(),'Log out')]")
    USER_DISPLAY      = (By.XPATH, "//span[contains(@class,'user') or contains(@class,'name') or contains(@class,'email')]")

    def go_to_dashboard(self):
        self.click(*self.DASHBOARD_LINK)
        self.wait_for_url("/dashboard")

    def go_to_users(self):
        self.click(*self.USERS_LINK)
        self.wait_for_url("/dashboard/users")

    def go_to_areas(self):
        self.click(*self.AREAS_LINK)
        self.wait_for_url("/dashboard/areas")

    def go_to_children(self):
        self.click(*self.CHILDREN_LINK)
        self.wait_for_url("/dashboard/children")

    def go_to_scans(self):
        self.click(*self.SCANS_LINK)
        self.wait_for_url("/dashboard/scans")

    def go_to_reports(self):
        self.click(*self.REPORTS_LINK)
        self.wait_for_url("/dashboard/reports")

    def go_to_settings(self):
        self.click(*self.SETTINGS_LINK)
        self.wait_for_url("/dashboard/settings")

    def logout(self):
        self.click(*self.LOGOUT_BTN)
        self.wait_for_url("/login")

    def sidebar_visible(self) -> bool:
        return self.is_visible(*self.SIDEBAR)

    def link_visible(self, href: str) -> bool:
        return self.is_visible(By.XPATH, f"//a[contains(@href,'{href}')]")
