"""
Flutter / Appium fixtures.
Requires:
  - Appium server running: appium --base-path /wd/hub
  - Android emulator or physical device connected
  - APK path set in config.py / ANDROID_CAPS
"""
import os
import sys
import time
import pytest
from appium import webdriver as appium_driver
from appium.options import UiAutomator2Options

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import config


def _build_options():
    opts = UiAutomator2Options()
    caps = config.ANDROID_CAPS
    opts.platform_name          = caps["platformName"]
    opts.automation_name        = caps["appium:automationName"]
    opts.device_name            = caps["appium:deviceName"]
    opts.app                    = caps["appium:app"]
    opts.app_package            = caps["appium:appPackage"]
    opts.app_activity           = caps["appium:appActivity"]
    opts.no_reset               = caps["appium:noReset"]
    opts.new_command_timeout    = caps["appium:newCommandTimeout"]
    return opts


@pytest.fixture(scope="function")
def app():
    """
    Fresh app session (full reset) for each test.
    Skips automatically if Appium server is unreachable.
    """
    import requests
    try:
        requests.get(config.APPIUM_SERVER + "/status", timeout=3)
    except Exception:
        pytest.skip("Appium server not reachable — skipping Flutter tests")

    driver = appium_driver.Remote(
        command_executor=config.APPIUM_SERVER + "/wd/hub",
        options=_build_options(),
    )
    driver.implicitly_wait(10)
    time.sleep(3)    # let the splash screen settle
    yield driver
    driver.quit()


@pytest.fixture(scope="function")
def logged_in_app(app):
    """
    App session already logged in as a Mother user.
    Reuses the `app` fixture and performs login before yielding.
    """
    from flutter.helpers import login_as
    login_as(app, "mother")
    yield app
