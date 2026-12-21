import os
import re
from pathlib import Path

import pytest
from selenium import webdriver


@pytest.fixture
def browser():
    browser_name = os.getenv('SELENIUM_BROWSER', 'chromium')
    if browser_name == 'firefox':
        options = webdriver.FirefoxOptions()
    else:
        options = webdriver.ChromeOptions()
        options.add_argument('--disable-dev-shm-usage')
    driver = webdriver.Remote(
        command_executor=os.getenv('SELENIUM_REMOTE_URL', 'http://grid:4444'),
        options=options,
    )
    driver.set_window_size(1280, 900)
    try:
        yield driver
    finally:
        driver.quit()


@pytest.hookimpl(hookwrapper=True)
def pytest_runtest_makereport(item, call):
    outcome = yield
    report = outcome.get_result()
    if report.when != 'call' or not report.failed:
        return

    driver = item.funcargs.get('browser')
    if driver is None:
        return

    safe_name = re.sub(r'[^a-zA-Z0-9_-]+', '-', item.name).strip('-')
    output = Path('artifacts/failures')
    output.mkdir(parents=True, exist_ok=True)
    driver.save_screenshot(str(output / f'{safe_name}.png'))
    (output / f'{safe_name}.html').write_text(driver.page_source, encoding='utf-8')
