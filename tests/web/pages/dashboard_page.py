"""Page Object for /dashboard."""
from selenium.webdriver.common.by import By
from .base_page import BasePage


class DashboardPage(BasePage):
    STATS_CARDS      = (By.XPATH, "//*[contains(@class,'stats') or contains(@class,'stat-card') or contains(@class,'StatsCard')]")
    RISK_CHART       = (By.XPATH, "//*[contains(@class,'chart') or contains(@class,'Chart') or .//canvas]")
    ALERTS_SECTION   = (By.XPATH, "//*[contains(text(),'Alert') or contains(text(),'alert')]")
    HEADING          = (By.XPATH, "//h1 | //h2[contains(text(),'Dashboard')]")
    ANY_CARD         = (By.XPATH, "//*[contains(@class,'card') or contains(@class,'Card')]")

    def navigate(self):
        self.open("/dashboard")
        return self

    def is_on_dashboard(self) -> bool:
        return self.is_visible(*self.HEADING) or self.page_source_contains("Dashboard")

    def stats_cards_visible(self) -> bool:
        return self.is_visible(*self.STATS_CARDS) or self.is_visible(*self.ANY_CARD)

    def risk_chart_present(self) -> bool:
        return self.is_visible(*self.RISK_CHART)

    def alerts_section_present(self) -> bool:
        return self.is_visible(*self.ALERTS_SECTION) or self.page_source_contains("alert")

    def count_stats_cards(self) -> int:
        cards = self.find_all(*self.STATS_CARDS)
        return len(cards)
