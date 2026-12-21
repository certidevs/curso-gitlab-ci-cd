import json
import os
import time
from urllib.error import URLError
from urllib.request import urlopen


app_url = os.getenv('APP_URL', 'http://web').rstrip('/')
grid_url = os.getenv('SELENIUM_REMOTE_URL', 'http://grid:4444').rstrip('/')
deadline = time.monotonic() + 90
last_error = 'sin respuesta'

def get_json(url):
    with urlopen(url, timeout=2) as response:
        return json.load(response)

while time.monotonic() < deadline:
    try:
        app_ready = 200
        with urlopen(f'{app_url}/', timeout=2) as response:
            app_ready = response.status
        status = get_json(f'{grid_url}/status').get('value', {})
        has_slot = any(node.get('slots') for node in status.get('nodes', []))
        if app_ready == 200 and status.get('ready') and has_slot:
            print('Brújula responde y Selenium Grid tiene al menos una plaza disponible.')
            break
        last_error = f"app={app_ready}, grid.ready={status.get('ready')}, nodos={len(status.get('nodes', []))}"
    except (URLError, TimeoutError, json.JSONDecodeError, OSError) as error:
        last_error = str(error)
    time.sleep(1)
else:
    raise SystemExit(f'Los servicios no estuvieron listos en 90 s: {last_error}')
