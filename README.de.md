# EventPics Folder Uploader

Ein kleines Programm für Windows und macOS, das einen Ordner überwacht und neue
Fotos und Videos in ein [EventPics](https://event.pics)-Event hochlädt. Es
funktioniert mit jeder Fotobox-Software, jedem Kameraprogramm und jedem Export,
der seine Dateien in einen Ordner speichert.

*This file in English: [README.md](README.md).*

Download und Anleitung: <https://event.pics/de/folder-uploader.html>

## Was es macht

- Überwacht einen Ordner, mit oder ohne Unterordner.
- Lädt JPG, PNG, HEIC, HEIF, WebP und andere gängige Foto- und Videodateien bis 95 MB hoch.
- Wartet, bis eine Datei vollständig geschrieben ist.
- Holt Dateien nach, die bei geschlossener oder pausierter App dazugekommen sind.
- Läuft nach dem Öffnen von selbst weiter und startet auf Wunsch mit dem Computer.
- Hält den Computer wach, solange die Überwachung läuft.
- Lädt jede Datei pro Event nur einmal hoch und versucht es nach einem Fehler erneut.
- Zeigt den freien Speicher des Events an. Ist er voll, warten die Dateien, bis wieder Platz ist.
- Übernimmt das Aufnahmedatum aus dem Foto (EXIF).

Du brauchst ein EventPics-Konto und den API-Schlüssel dazu: in der App oder der
Web-App unter „Einstellungen“, „API-Schlüssel-Verwaltung“. Gib den Schlüssel
nicht weiter.

## Was gespeichert und übertragen wird

Das Programm spricht nur mit der EventPics-API und der Upload-Adresse, die sie
zurückgibt. Es gibt kein Tracking. Der API-Schlüssel liegt im Schlüsselspeicher
des Systems. Nur wenn das System das ablehnt, zum Beispiel bei einer macOS-Version
ohne Signatur, steht er stattdessen in der Einstellungsdatei. Die Liste der schon
hochgeladenen Dateien bleibt auf deinem Computer.

## Mitmachen und Lizenz

Wie du das Programm selbst baust, steht in der [englischen README](README.md#development).
Fehlermeldungen und Pull Requests sind willkommen, siehe [CONTRIBUTING.md](CONTRIBUTING.md).

Der Code steht unter der [MIT-Lizenz](LICENSE). „EventPics“ ist eine eingetragene
EU-Marke. Bitte veröffentliche geänderte Versionen unter einem anderen Namen und
mit einem anderen Symbol.
