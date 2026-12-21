import json
import sys

GRAVES = {"Critical", "High"}
graves = 0
for ruta in sys.argv[1:]:
    with open(ruta, encoding="utf-8") as f:
        informe = json.load(f)
    for hallazgo in informe["vulnerabilities"]:
        lugar = hallazgo["location"]
        print(f"{hallazgo['severity']:<9} {lugar['file']}:{lugar['start_line']}  {hallazgo['name']}")
        if hallazgo["severity"] in GRAVES:
            graves += 1
print(f"Hallazgos graves: {graves}")
sys.exit(1 if graves else 0)
