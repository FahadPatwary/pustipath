"""
Web test fixtures — shared by all web/* test modules.
Provides per-test WebDriver instance and pre-authenticated drivers per role.
"""
import os
import sys
import pytest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from selenium import webdriver
from selenium.webdriver.chrome.options import Options as ChromeOptions
from selenium.webdriver.firefox.options import Options as FirefoxOptions
from selenium.webdriver.edge.options import Options as EdgeOptions

import config
from web.pages.login_page import LoginPage


def _build_driver():
    browser = config.BROWSER.lower()
    headless = config.HEADLESS

    if browser == "chrome":
        opts = ChromeOptions()
        if headless:
            opts.add_argument("--headless=new")
        opts.add_argument("--no-sandbox")
        opts.add_argument("--disable-dev-shm-usage")
        opts.add_argument("--window-size=1366,768")
        # Selenium 4.6+ built-in Selenium Manager resolves the correct
        # platform driver automatically — no webdriver-manager needed.
        driver = webdriver.Chrome(options=opts)

    elif browser == "firefox":
        opts = FirefoxOptions()
        if headless:
            opts.add_argument("--headless")
        driver = webdriver.Firefox(options=opts)

    else:  # edge
        opts = EdgeOptions()
        if headless:
            opts.add_argument("--headless=new")
        driver = webdriver.Edge(options=opts)

    driver.implicitly_wait(config.IMPLICIT_WAIT)
    driver.set_page_load_timeout(config.PAGE_LOAD_TIMEOUT)
    driver.maximize_window()
    return driver


@pytest.fixture(scope="function")
def driver():
    """Fresh browser for each test — no login."""
    d = _build_driver()
    yield d
    d.quit()


@pytest.fixture(scope="class")
def demo_driver():
    """One shared browser reused across the demo suite — a single, smooth
    window that tours the app (no per-test browser flicker)."""
    d = _build_driver()
    yield d
    d.quit()


@pytest.fixture(scope="class")
def super_admin_session():
    """One shared, already-logged-in super-admin browser — used to tour the
    authenticated dashboard in a single smooth window."""
    d = _authenticated_driver("super_admin")
    yield d
    d.quit()


def _authenticated_driver(role: str):
    """Return a driver already logged in as *role*."""
    d = _build_driver()
    creds = config.WEB_USERS[role]
    page = LoginPage(d, config.WEB_BASE_URL)
    page.navigate()
    page.login(creds["email"], creds["password"])
    page.wait_for_url("/dashboard")
    return d


@pytest.fixture(scope="function")
def super_admin_driver():
    d = _authenticated_driver("super_admin")
    yield d
    d.quit()


@pytest.fixture(scope="function")
def health_admin_driver():
    d = _authenticated_driver("health_admin")
    yield d
    d.quit()


@pytest.fixture(scope="function")
def data_analyst_driver():
    d = _authenticated_driver("data_analyst")
    yield d
    d.quit()


@pytest.fixture(scope="function")
def gov_official_driver():
    d = _authenticated_driver("gov_official")
    yield d
    d.quit()
