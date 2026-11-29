---
name: python-project-standards
description: Setzt Python-Best-Practices für Abhängigkeiten (uv, PEP 723), Projektstruktur, englische Bezeichner/Kommentare, .env-Konfiguration, Type Hints, Docstrings, Klassen-Design, Logging und Ausführungsschutz um. Verwenden beim Erstellen, Refactoring oder Überprüfen von Python-Projekten und Einzel-Skripten sowie vor Commits.
---

# Python Project Standards Skill

Verwende diesen Skill beim Erstellen, Refactoring oder Überprüfen von Python-Projekten und Einzel-Skripten (CLI, Automatisierung, Services und Desktop-Apps).

## Wann anwenden

- Ein neues Python-Skript oder -Projekt wird angelegt oder erweitert.
- Abhängigkeiten, Imports, Konfigurationen (`.env`), Klassen, Funktionen oder Logging angepasst werden.
- Vor Commits als Prüfung auf Code-Stil, Reproduzierbarkeit und Secret-Hygiene.

## Prüfregeln (Must / Must-Not)

### 1. Struktur, Organisation & Namenskonventionen

- **Sprache im Code:** Kommentare, Bezeichner (Variablen, Funktionen, Klassen, Attribute) und Konstanten auf Englisch formulieren.
- **Modul-Docstring:** Jede Datei beginnt mit einem kurzen Modul-Docstring, der den Zweck des Moduls beschreibt.
- **Konstanten:** Laufzeitkonstanten in `UPPER_CASE` (Großbuchstaben) benennen.
- **Reihenfolge der Imports:** Imports strikt in drei Gruppen ordnen:
  1. Standard-Bibliotheken
  2. Drittanbieter-Bibliotheken
  3. Lokale, eigene Module
- **Pfade:** Immer `pathlib.Path` statt String-Konkatenation nutzen.
- **Ausführungsschutz:** Einstiegspunkt-Logik in `if __name__ == "__main__":` kapseln, damit Module gefahrlos importierbar bleiben.

### 2. Abhängigkeiten (`uv` & PEP 723)

- **Umgebung & Paketverwaltung:** Abhängigkeiten mit `uv` verwalten; isolierte Umgebungen nutzen und nicht in das System-Python installieren.
- **Einzel-Skripte (PEP 723):** Bei eigenständigen Skripten Abhängigkeiten im PEP-723-Format (`# /// script` Metadata-Block) direkt im Skript hinterlegen.
- **Projekte:** Bei Mehrdatei-/Paketprojekten `pyproject.toml` mit Lockfile (`uv.lock`) pflegen und Laufzeit- sowie Dev-Abhängigkeiten sauber trennen.

### 3. Konfiguration & `.env`-Handling

- **Kein Commit von Secrets:** `.env` (für Passwörter, API-Keys und nutzerspezifische Daten) zwingend in `.gitignore` ausschließen; stattdessen eine `.env.example` mit Platzhaltern bereitstellen.
- **Zentrale Settings:** Konfigurationen zentral über ein typisiertes Schema laden statt `os.getenv()` verstreut im Code aufzurufen.
- **Abgrenzung Desktop-Apps:** Bei Windows-Desktop-Tools keine `.env` im Programm-/Installationsverzeichnis voraussetzen; Nutzerdaten unter `%LocalAppData%\<AppName>\` und sensible Secrets im Windows Credential Manager (`keyring`) ablegen.

### 4. Funktionen, Type Hints & Klassen-Design

- **Type Hints:** Parameter und Rückgabewerte durchgängig mit Type Hints versehen (z. B. `def my_function(param: str) -> bool:`).
- **Docstrings:** Jede Funktion, Klasse und Methode mit einem Docstring versehen, der Funktionsweise, Parameter (`:param ...:`) und Rückgabewert (`:return:`) beschreibt.
- **Private Member:** Interne Attribute und Methoden mit führendem Unterstrich (`_`) kennzeichnen (z. B. `_private_value`).
- **Konstruktor (`__init__`):** Alle Instanzvariablen vollständig in `__init__` initialisieren.

### 5. Logging & Fehlerbehandlung

- **Logging statt `print()`:** Das `logging`-Modul anstelle von `print()` für Status-, Warn- und Fehlermeldungen verwenden.
- **Spezifische Exceptions:** Fehler gezielt über `try...except` mit möglichst spezifischen Exception-Typen abfangen (statt pauschalem `except Exception:` ohne Kontext) und nachvollziehbar loggen.
- **Keine Secrets in Logs:** Zugangsdaten, Tokens oder vollständige Auth-Header niemals in Logs oder Fehlermeldungen ausgeben.

## Wiederverwendbare Vorlagen

- **PEP-723 Einzel-Skript-Starter:** [pep723-script-template.py](./resources/pep723-script-template.py)
- **Typisierte Settings & Desktop-Persistenz (`%LocalAppData%`):** [settings-template.py](./resources/settings-template.py)

## Prüfablauf (Workflow)

1. **Datei- und Projektkontext prüfen:** Modul-Docstring, PEP-723-Block bzw. `pyproject.toml`, Import-Reihenfolge, `.gitignore`/`.env` und `if __name__ == "__main__":` kontrollieren.
2. **Code-Qualität prüfen:** Type Hints, `:param`/`:return`-Docstrings, `__init__`-Vollständigkeit, `_`-Präfixe, englische Bezeichner, `logging`-Nutzung und spezifische `try...except`-Blöcke abgleichen.
3. **Abweichungen beheben:** Gefundene Verstöße direkt im Code korrigieren und fehlende Strukturen ergänzen.
4. **Verifizieren:** Vorhandene Tests oder Linter über `uv run` (z. B. `uv run pytest`, `uv run ruff check`) ausführen, um sicherzustellen, dass keine Regressionen entstanden sind.
5. **Kurzbericht ausgeben:** Geprüfte Punkte, behobene Abweichungen und ggf. offene Hinweise knapp zusammenfassen.
