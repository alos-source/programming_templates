# Erläuterung der Best Practices

## Struktur und Lesbarkeit

- Kommentare (rem): Verwenden Sie das rem-Kommando (oder ::) um den Code zu kommentieren. Wichtige Abschnitte wie Kopfzeilen und Beschreibungen sollten klar kommentiert sein. Kommentare sollen auf englisch formuliert werden.

- Variablen: Definieren Sie Variablen mit set um wiederkehrende Werte wie Pfade oder Dateinamen zentral zu verwalten. Variablen sollen auf englisch benannt werden.

- setlocal: Der Befehl setlocal enableextensions enabledelayedexpansion ist essenziell.

- setlocal stellt sicher, dass Variablen nur innerhalb des Skripts gültig sind.

- enabledelayedexpansion ermöglicht die verzögerte Variablenauflösung, was besonders in Schleifen (for) wichtig ist, um Variablen zu nutzen, die sich innerhalb der Schleife ändern.

## Fehlerbehandlung und Logging

- @echo off: Die erste Zeile unterdrückt das Echo jedes ausgeführten Befehls, was die Ausgabe sauberer macht.

- %errorlevel%: Überprüfen Sie nach jedem Befehl mit %errorlevel% den Rückgabewert. Ein Wert von 0 bedeutet Erfolg, jeder andere Wert einen Fehler.

- Subroutinen (: und goto): Batch unterstützt keine Funktionen im herkömmlichen Sinne, aber Sie können mit :label und goto :label oder call :label Subroutinen erstellen, um wiederkehrende Logik auszulagern (z.B. eine Logging-Funktion).

- Logging: Anstatt einfache echo-Befehle zu verwenden, ist es eine gute Praxis, eine Subroutine zu erstellen, die sowohl auf dem Bildschirm ausgibt als auch in eine Log-Datei schreibt. Die Umleitung >> hängt die Ausgabe an die Datei an.

## Allgemeine Hinweise

- Relative Pfade: Verwenden Sie %~dp0 um den Pfad zum aktuellen Skript zu referenzieren. %~nx0 gibt den Dateinamen des Skripts zurück. Dies macht das Skript unabhängig vom Ausführungsverzeichnis.

- Exit-Codes: Verwenden Sie exit /b 0 für einen erfolgreichen Abschluss und exit /b 1 für einen Fehler. Dies ist wichtig, wenn das Skript von anderen Programmen oder Automatisierungs-Tools aufgerufen wird.

- Quotes: Verwenden Sie Anführungszeichen um Pfade und Dateinamen, die Leerzeichen enthalten könnten, z.B. "C:\Program Files".