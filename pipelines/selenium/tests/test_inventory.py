import os

from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait


BASE_URL = os.getenv('APP_URL', 'http://web')


def iniciar_sesion(browser):
    espera = WebDriverWait(browser, 15)
    browser.get(f'{BASE_URL}/')
    espera.until(EC.visibility_of_element_located((By.ID, 'email'))).send_keys('ana@brujula.invalid')
    browser.find_element(By.ID, 'password').send_keys('brujula-demo')
    browser.find_element(By.CSS_SELECTOR, 'button[type="submit"]').click()
    espera.until(EC.visibility_of_element_located((By.ID, 'stock-form')))
    return espera


def test_muestra_nombre_del_producto(browser):
    espera = iniciar_sesion(browser)
    browser.find_element(By.ID, 'sku').send_keys('chaqueta-01')
    browser.find_element(By.ID, 'name').send_keys('Chaqueta ligera')
    browser.find_element(By.CSS_SELECTOR, 'button[type="submit"]').click()

    fila = espera.until(EC.visibility_of_element_located((By.CSS_SELECTOR, '#stock-list li')))
    assert fila.text == 'CHAQUETA-01 — Chaqueta ligera'
    assert browser.find_element(By.ID, 'stock-status').text == 'Existencia añadida.'


def test_rechaza_un_sku_duplicado(browser):
    espera = iniciar_sesion(browser)
    browser.find_element(By.ID, 'sku').send_keys('cable-01')
    browser.find_element(By.ID, 'name').send_keys('Cable de montaña')
    browser.find_element(By.CSS_SELECTOR, 'button[type="submit"]').click()
    fila = espera.until(EC.visibility_of_element_located((By.CSS_SELECTOR, '#stock-list li')))
    assert fila.text == 'CABLE-01 — Cable de montaña'

    browser.find_element(By.ID, 'sku').send_keys('CABLE-01')
    browser.find_element(By.ID, 'name').send_keys('Cable duplicado')
    browser.find_element(By.CSS_SELECTOR, 'button[type="submit"]').click()

    espera.until(EC.text_to_be_present_in_element((By.ID, 'stock-status'), 'El SKU CABLE-01 ya existe.'))
    assert len(browser.find_elements(By.CSS_SELECTOR, '#stock-list li')) == 1
