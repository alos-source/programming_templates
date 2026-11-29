# Erläuterung der Best Practices

## Struktur und Organisation
Modul-Docstring: Am Anfang jeder Datei sollte ein kurzer Docstring den Zweck des Moduls erklären.
Die Abhängigkeiten von Paketen sollen mit UV verwaltet werden, und in jedem Skript im PEP 723 Format eingeschlossen werden.

Imports: Imports sollten in einer bestimmten Reihenfolge gruppiert werden:
1. Standard-Bibliotheken
1. Drittanbieter-Bibliotheken
1. Lokale, eigene Module

Konstanten: Verwenden Sie GROSSBUCHSTABEN für Konstanten, die sich während der Laufzeit nicht ändern.

Kommentare, Bezeichner und Variablennamen sollen auf englisch formuliert werden.

## Konfigurationsdateien

Passwörter und Nutzerspezifische Daten können in einer separaten Konfigurationsdatei(.env) gespeichert werden, die nicht in die Versionskontrolle aufgenommen wird (über .gitignore).

## Funktionen und Klassen

Docstrings: Jede Funktion, Klasse und Methode sollte einen Docstring haben, der ihre Funktionsweise, Parameter (mit :param) und Rückgabewerte (mit :return) beschreibt.

Type Hints: Verwenden Sie Type Hints (def my_function(param: str) -> bool:) um die erwarteten Datentypen von Parametern und Rückgabewerten anzugeben. Dies verbessert die Lesbarkeit und ermöglicht statische Code-Analysen.

Klassen-Design:
   - Private Methoden/Variablen: Konventionell werden private (nur intern verwendete) Methoden und Attribute mit einem führenden Unterstrich (_) gekennzeichnet (z.B. _my_private_variable).
   - Konstruktor (__init__): Initialisieren Sie alle Instanzvariablen im Konstruktor.

## Fehlerbehandlung und Logging
Logging: Nutzen Sie das logging-Modul anstelle von print() für die Ausgabe von Informationen, Warnungen oder Fehlern. Das logging-Modul bietet mehr Kontrolle über die Ausgabe und ist ideal für die Fehlerverfolgung in größeren Anwendungen.

Exceptions: Verwenden Sie try...except Blöcke, um potenzielle Fehler elegant abzufangen und zu behandeln. Spezifische Exceptions zu fangen (z.B. requests.exceptions.RequestException) ist besser als eine generische Exception (except Exception).

## Ausführung

- if __name__ == "__main__":: Dieser Block stellt sicher, dass der Code nur ausgeführt wird, wenn das Skript direkt gestartet wird, nicht aber, wenn es als Modul in ein anderes Skript importiert wird. Dies ist essenziell für die Wiederverwendbarkeit von Code.