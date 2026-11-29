---
name: python-testing-strategy
description: Erstellt und prüft Tests für Python-Projekte mit pytest als Standard und Robot Framework nur bei größeren End-to-End-, System- oder Akzeptanzszenarien. Verwenden beim Erstellen, Erweitern oder Überprüfen von Unit-, Integrations- oder Akzeptanztests, Fixtures und Test-Konfigurationen sowie vor Commits.
---

# Python Testing Strategy Skill

Verwende diesen Skill beim Erstellen, Erweitern oder Überprüfen von automatisierten Tests für Python-Skripte und -Projekte.

## Wann anwenden

- Neue Funktionen, Module, Parser, API-Clients oder Workflows implementiert oder geändert werden.
- Test-Suites (`tests/unit`, `tests/acceptance`), Fixtures oder Test-Runner-Konfigurationen eingerichtet werden.
- Vor Commits zur Prüfung, ob Logik und kritische Pfade durch Tests abgedeckt sind.

## Entscheidungsregel: pytest vs. Robot Framework

- **Standard (`pytest`):** Immer nutzen für Unit-Tests, Geschäftslogik, Daten-Parsing, Fehler-/Edge-Cases und gemockte externe Aufrufe. Bei kleineren Projekten oder Einzel-Skripten ausschließlich `pytest` verwenden.
- **Robot Framework (Nur bei Eignung):** Nur einsetzen, wenn das Projekt ausreichend groß/komplex ist und End-to-End-, System- oder Akzeptanzszenarien über Modulgrenzen oder reale Schnittstellen/UIs abgebildet werden sollen. Nicht für kleine Skripte oder reine Unit-Logik einsetzen.
- **Gemeinsame Basis:** Wiederverwendbare Python-Helper und Testdaten sauber trennen, statt Testlogik in `.robot`-Dateien zu duplizieren.

## Prüfregeln (Must / Must-Not)

### 1. Teststruktur & Isolation

- **Keine echten Seiteneffekte im Unit-Test:** Netzwerkcalls, echte Datenbanken, produktive APIs oder Systemverzeichnisse in Unit-Tests isolieren (`pytest` `tmp_path`, `monkeypatch` oder Mocks).
- **Deterministische & unabhängige Tests:** Jeder Test muss isoliert in beliebiger Reihenfolge laufen und ohne manuelle Vorbedingungen funktionieren.
- **Grenz- und Fehlerfälle abdecken:** Nicht nur den Happy Path testen, sondern auch ungültige Eingaben, fehlende Dateien, Timeouts und erwartete Exceptions.

### 2. Konformität zu `python-project-standards`

- **Sprache & Stil:** Test-Code, Kommentare, Fixtures und Keyword-Namen konsistent auf Englisch halten; Type Hints und `:param`/`:return`-Docstrings bei Test-Hilfsfunktionen/Keywords beachten.
- **Abhängigkeiten über `uv`:** Test-Dependencies (`pytest`, ggf. `robotframework` und benötigte Libraries) über `pyproject.toml` bzw. PEP-723-Metadaten verwalten und über `uv` ausführen (`uv run pytest`).

### 3. Robot-Framework-Leitplanken (falls eingesetzt)

- **Schlanke Testfälle:** `.robot`-Testfälle als lesbare Schritte formulieren; komplexe Logik in Python-Keyword-Libraries oder `.resource`-Dateien kapseln.
- **Sauberes Setup/Teardown:** Testdaten und temporäre Artefakte über `Suite Setup`/`Suite Teardown` bzw. `Test Setup`/`Test Teardown` reproduzierbar anlegen und aufräumen.
- **Artefakte aus dem Repo halten:** Generierte Robot-Reports (`output.xml`, `log.html`, `report.html`) in `.gitignore` ausschließen.

## Wiederverwendbare Vorlagen

- **pytest `conftest.py`-Starter (Isolations-Fixtures):** [conftest-template.py](./resources/conftest-template.py)
- **Robot-Framework-Suite-Vorlage (nur für größere E2E-/Akzeptanzszenarien):** [suite-template.robot](./resources/suite-template.robot)

## Prüfablauf (Workflow)

1. **Projektumfang & Testziel bestimmen:** Prüfen, ob das Vorhaben klein/modulnah ist (`pytest`) oder ob ein größerer End-to-End-/System-Scope Robot Framework rechtfertigt.
2. **Testplan & Lücken ermitteln:** Kritische Pfade, Randfälle und externe Abhängigkeiten identifizieren.
3. **Tests erstellen & ausführen:** Tests anlegen und direkt per `uv run pytest` (bzw. `uv run robot ...` bei Robot-Suites) ausführen.
4. **Kurzbericht ausgeben:** Angelegte/aktualisierte Tests, Testergebnis und bewusst nicht mit Robot Framework abgedeckte Bereiche zusammenfassen.
