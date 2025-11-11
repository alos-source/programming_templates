# Erläuterung der Best Practices

## Dokumentation und Metadaten

   - Comment-Based Help (<# ... #>): Am Anfang des Skripts sollte eine umfassende, kommentierte Hilfe stehen. Diese wird mit Get-Help .\MeinSkript.ps1 angezeigt. Sie sollte die Abschnitte .SYNOPSIS, .DESCRIPTION, .PARAMETER und .EXAMPLE enthalten, um das Skript gut dokumentiert und einfach zu verwenden zu machen. Als Sprache für Kommentare soll englisch verwendet werden.

## Skript-Struktur und Parameter

   - [CmdletBinding()]: Die erste Zeile eines Skripts sollte [CmdletBinding()] sein, um erweiterte Funktionen wie -Verbose, -Debug, try/catch-Blöcke und die Pipeline-Verarbeitung zu aktivieren.

   - param()-Block: Verwenden Sie einen param-Block, um Parameter für das Skript zu definieren. Nutzen Sie Attribute wie [Parameter(Mandatory=$true)] und [string] um die Nutzung zu steuern und die Lesbarkeit zu erhöhen.

   - Standards und Benennung: Befolgen Sie die PowerShell-Nomenklatur von Verb-Substantiv (z.B. Get-Process, Write-Log) für Ihre Funktionen. Dies macht den Code intuitiver für andere PowerShell-Entwickler. Dabei ist als Referenz die Liste der empfohlenen Verben (Get-Verb) zu berücksichtigen.

## Fehlerbehandlung und Logging

   - try...catch Blöcke: Verwenden Sie diese, um Fehler (Exceptions) abzufangen.

       - Ein try Block enthält den Code, der fehlschlagen könnte.

       - Ein catch Block fängt den Fehler ab und führt eine Fehlerbehandlungslogik aus.

   - Write-Log Funktion: Anstelle von einfachen Write-Host Befehlen, die nur auf die Konsole schreiben, ist eine spezielle Logging-Funktion eine Best Practice. Diese kann die Ausgabe sowohl in die Konsole als auch in eine Log-Datei schreiben, was bei der Fehlersuche sehr hilfreich ist.

   - Exit-Codes: Verwenden Sie Exit 1 oder Exit 0, um den Status der Skriptausführung an die aufrufende Umgebung (z.B. ein Automatisierungssystem) zurückzugeben. 0 steht für Erfolg, alles andere für einen Fehler.

## Allgemeine Hinweise

   - Vollständige Pfade: Verwenden Sie stets vollständige Pfade in Skripten (z.B. mit Join-Path), um unbeabsichtigte Probleme durch unterschiedliche Arbeitsverzeichnisse zu vermeiden.

   - Kommentieren: Kommentieren Sie komplexe Abschnitte des Codes, um die Absicht zu erklären.

   - Kommentare und Benamungen sollen ausschließlich auf englisch formuliert werden.


