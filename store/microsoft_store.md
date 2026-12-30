# Microsoft Store listing

| Field in Partner Center | Value |
| --- | --- |
| Product type | MSIX or PWA app |
| Name | EventPics Folder Uploader |
| Category | Photo & video |
| Price | Free |
| Website | https://event.pics/en/folder-uploader.html |
| Privacy policy | https://event.pics/en/privacy.html |
| Accesses, collects or transmits personal information | Yes |
| Device family | Windows Desktop |
| Copyright | © 2026 Aigner Software e. U. |
| Additional license terms | none, the standard Microsoft terms apply |
| Store logo 1:1 (300 x 300) | `store/microsoft_store_logo_300.png` |

Every language needs a description and at least one screenshot (PNG, 1366 x 768 or larger). The
workflow "Store screenshots" on GitHub creates three for each language.

## First release

1. Reserve the name in Partner Center ("Apps and games", "New product").
2. Copy the three values under "Product identity" into `msix_config` in `pubspec.yaml`:
   `Package/Identity/Name` to `identity_name`, `Package/Identity/Publisher` to `publisher`,
   `Package/Properties/PublisherDisplayName` to `publisher_display_name`.
3. Push. GitHub builds the package, it is the file `microsoft-store` of that run under "Actions".
4. Upload the `.msix` file. It is unsigned on purpose, Microsoft signs it.

Every update needs a higher version in `pubspec.yaml`. The number behind the `+` does not count, the
Store wants a 0 as the fourth part.

## Why the app needs runFullTrust

> The app is a desktop app (Win32, built with Flutter). It watches a folder the user has chosen and uploads new photos and videos from it to the user's own EventPics event. runFullTrust is needed to run as a desktop app. The app needs no administrator rights and installs no drivers or services.

## Notes for certification

> The app needs an EventPics account. Test API key: [KEY], test event: [EVENT]. Steps: open Settings and the upload setup, choose a folder, paste the API key, click "Load events", choose the test event, save and click "Start". Then copy a JPG file into the folder. It is uploaded after a few seconds and shown in the status.

## English (en-us)

**Short description**

Uploads new photos and videos from a folder on your PC to your EventPics event. Made for photo booths and photographers: start it once and every new picture appears in the gallery by itself.

**Description**

EventPics Folder Uploader watches a folder on your PC and uploads new photos and videos to your EventPics event. It works with any photo booth software, camera tool or export that saves its files into a folder.

You need an EventPics account and its API key. You will find the key in the EventPics app or web app under "Settings", "API Key Management".

**Product features** (one field each)

- Choose a folder, with or without its subfolders
- Choose the event and, if you like, an album
- New files are uploaded as soon as they are completely written
- Files added while the app was closed or paused are uploaded once you start watching again
- Watching continues by itself after you open the app, which can also start with your PC
- Your PC stays awake while the app is watching
- Every file is uploaded only once per event
- JPG, PNG, HEIC, WebP, MP4 and MOV, up to 95 MB per file
- The date is taken from the photo itself

**Search terms**

photo booth, photobooth upload, watch folder, hot folder, auto upload, event photos, wedding photographer

## Deutsch (de-de)

**Short description**

Lädt neue Fotos und Videos aus einem Ordner auf deinem PC in dein EventPics-Event. Gemacht für Fotoboxen und Fotografen: einmal starten, und jedes neue Bild erscheint von selbst in der Galerie.

**Description**

EventPics Folder Uploader überwacht einen Ordner auf deinem PC und lädt neue Fotos und Videos in dein EventPics-Event hoch. Das funktioniert mit jeder Fotobox-Software, jedem Kameraprogramm und jedem Export, der seine Dateien in einen Ordner speichert.

Du brauchst ein EventPics-Konto und den API-Schlüssel dazu. Du findest ihn in der EventPics-App oder in der Web-App unter „Einstellungen“, „API-Schlüssel-Verwaltung“.

**Product features** (one field each)

- Ordner auswählen, mit oder ohne Unterordner
- Event und auf Wunsch ein Album auswählen
- Neue Dateien werden hochgeladen, sobald sie vollständig geschrieben sind
- Dateien, die bei geschlossener oder pausierter App dazugekommen sind, folgen beim nächsten Start der Überwachung
- Nach dem Öffnen läuft die Überwachung von selbst weiter, auf Wunsch startet die App mit dem PC
- Dein PC bleibt wach, solange die Überwachung läuft
- Jede Datei wird pro Event nur einmal hochgeladen
- JPG, PNG, HEIC, WebP, MP4 und MOV, bis 95 MB pro Datei
- Das Aufnahmedatum kommt aus dem Foto selbst

**Search terms**

Fotobox, Photobooth, Ordner überwachen, automatisch hochladen, Eventfotos, Hochzeitsfotos, Fotograf

## Español (es-es)

**Short description**

Sube las fotos y los vídeos nuevos de una carpeta de tu PC a tu evento de EventPics. Pensada para fotomatones y fotógrafos: iníciala una vez y cada foto nueva aparece sola en la galería.

**Description**

EventPics Folder Uploader vigila una carpeta de tu PC y sube las fotos y los vídeos nuevos a tu evento de EventPics. Funciona con cualquier software de fotomatón, programa de cámara o exportación que guarde sus archivos en una carpeta.

Necesitas una cuenta de EventPics y su API key. La encontrarás en la app o en la web app de EventPics, en «Configuración», «Gestión de API Key».

**Product features** (one field each)

- Elige una carpeta, con o sin subcarpetas
- Elige el evento y, si quieres, un álbum
- Los archivos nuevos se suben en cuanto están escritos por completo
- Los archivos añadidos con la app cerrada o en pausa se suben cuando vuelves a iniciar la vigilancia
- Al abrir la app, la vigilancia continúa sola. Si quieres, la app se inicia con tu PC
- Tu PC no entra en reposo mientras la vigilancia está activa
- Cada archivo se sube una sola vez por evento
- JPG, PNG, HEIC, WebP, MP4 y MOV, hasta 95 MB por archivo
- La fecha se toma de la propia foto

**Search terms**

fotomatón, photobooth, cabina de fotos, vigilar carpeta, subir fotos, fotos de boda, fotógrafo

## Français (fr-fr)

**Short description**

Envoie les nouvelles photos et vidéos d’un dossier de votre PC dans votre événement EventPics. Pensée pour les photobooths et les photographes : démarrez-la une fois et chaque nouvelle photo apparaît toute seule dans la galerie.

**Description**

EventPics Folder Uploader surveille un dossier de votre PC et envoie les nouvelles photos et vidéos dans votre événement EventPics. L’application fonctionne avec tout logiciel de borne photo, outil de prise de vue ou export qui enregistre ses fichiers dans un dossier.

Il vous faut un compte EventPics et sa clé API. Vous la trouverez dans l’application ou la web app EventPics, sous « Paramètres », « Gestion de l'API Key ».

**Product features** (one field each)

- Choisissez un dossier, avec ou sans ses sous-dossiers
- Choisissez l’événement et, si vous le souhaitez, un album
- Les nouveaux fichiers sont envoyés dès qu’ils sont entièrement écrits
- Les fichiers ajoutés pendant que l’application était fermée ou en pause sont envoyés à la reprise de la surveillance
- À l’ouverture, la surveillance reprend toute seule. L’application peut aussi démarrer avec votre PC
- Votre PC reste actif tant que la surveillance est en cours
- Chaque fichier n’est envoyé qu’une seule fois par événement
- JPG, PNG, HEIC, WebP, MP4 et MOV, jusqu’à 95 Mo par fichier
- La date provient de la photo elle-même

**Search terms**

photobooth, borne photo, photomaton, dossier surveillé, envoi automatique, photos de mariage, photographe

## Italiano (it-it)

**Short description**

Carica le nuove foto e i nuovi video da una cartella del tuo PC nel tuo evento EventPics. Pensata per photobooth e fotografi: avviala una volta e ogni nuova foto appare da sola nella galleria.

**Description**

EventPics Folder Uploader monitora una cartella del tuo PC e carica le nuove foto e i nuovi video nel tuo evento EventPics. Funziona con qualsiasi software per cabine fotografiche, programma per fotocamere o esportazione che salva i file in una cartella.

Ti servono un account EventPics e la relativa API key. La trovi nell’app o nella web app EventPics, in «Impostazioni», «Gestione API Key».

**Product features** (one field each)

- Scegli una cartella, con o senza sottocartelle
- Scegli l’evento e, se vuoi, un album
- I nuovi file vengono caricati appena sono stati scritti per intero
- I file aggiunti con l’app chiusa o in pausa vengono caricati quando riavvii il monitoraggio
- All’apertura il monitoraggio riprende da solo. Se vuoi, l’app si avvia con il PC
- Il PC resta attivo finché il monitoraggio è in corso
- Ogni file viene caricato una sola volta per evento
- JPG, PNG, HEIC, WebP, MP4 e MOV, fino a 95 MB per file
- La data viene presa dalla foto stessa

**Search terms**

photobooth, cabina fotografica, cartella monitorata, caricare foto, foto matrimonio, fotografo, galleria eventi

## Português (pt-pt)

**Short description**

Envia as novas fotos e os novos vídeos de uma pasta do seu PC para o seu evento EventPics. Feita para cabines de fotos e fotógrafos: inicie-a uma vez e cada nova foto aparece sozinha na galeria.

**Description**

O EventPics Folder Uploader monitoriza uma pasta do seu PC e envia as novas fotos e os novos vídeos para o seu evento EventPics. Funciona com qualquer software de cabine de fotos, programa de câmara ou exportação que guarde os ficheiros numa pasta.

Precisa de uma conta EventPics e da respetiva API key. Encontra-a na app ou na web app do EventPics, em «Configurações», «Gerenciamento de API Key».

**Product features** (one field each)

- Escolha uma pasta, com ou sem subpastas
- Escolha o evento e, se quiser, um álbum
- Os ficheiros novos são enviados assim que estiverem totalmente escritos
- Os ficheiros adicionados com a app fechada ou em pausa são enviados quando reiniciar a monitorização
- Ao abrir a app, a monitorização continua sozinha. Se quiser, a app inicia com o PC
- O seu PC não entra em repouso enquanto a monitorização estiver ativa
- Cada ficheiro é enviado apenas uma vez por evento
- JPG, PNG, HEIC, WebP, MP4 e MOV, até 95 MB por ficheiro
- A data é retirada da própria foto

**Search terms**

photobooth, cabine de fotos, monitorizar pasta, enviar fotos, fotos de casamento, fotógrafo, galeria de eventos
