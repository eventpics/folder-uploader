# EventPics Folder Uploader

A small desktop app for Windows and macOS that watches a folder and uploads new
photos and videos to an [EventPics](https://event.pics) event. It works with any
photo booth software, camera tool or export that saves its files into a folder.

*Diese Datei auf Deutsch: [README.de.md](README.de.md).*

Download and setup guide: <https://event.pics/en/folder-uploader.html>

## What it does

- Watches one folder, with or without its subfolders.
- Uploads JPG, PNG, HEIC, HEIF, WebP and other common photo and video files up to 95 MB.
- Waits until a file is completely written before it uploads it.
- Catches up on files that were added while the app was closed or paused.
- Continues by itself after an app start and can start with the computer.
- Keeps the computer awake while it is watching.
- Uploads a file only once per event, and tries again after a failure.
- Shows the free storage of the event. When it is full, files wait until there is room again.
- Takes the date from the photo itself (EXIF).

You need an EventPics account and its API key: in the app or the web app under
"Settings", "API Key Management". Keep the key to yourself.

## What is stored and sent

The app talks to the EventPics API and to the upload address the API returns.
There is no tracking. The API key is stored in the keychain of the system. Only if
the system refuses that, for example in a macOS build without a signature, is it
kept in the settings file instead. The list of files already uploaded stays on
your computer.

## Development

You need [Flutter](https://docs.flutter.dev/get-started/install) (the version is
in [build.yml](.github/workflows/build.yml)), plus Xcode on macOS or Visual
Studio with "Desktop development with C++" on Windows.

```bash
flutter pub get
flutter test
flutter run -d macos    # or: -d windows
```

| Folder | Content |
| --- | --- |
| `lib/app` | App shell and `AppController`, which connects all parts |
| `lib/core/scanner`, `readiness` | Finds files and waits until they are complete |
| `lib/core/queue`, `history` | Upload queue and the list of uploaded files |
| `lib/core/uploader` | EventPics API, described in [openapi.yaml](openapi.yaml) |
| `lib/features` | Setup, status and settings screens |
| `lib/l10n` | Texts in English and German |

GitHub builds the Windows version for every change. The macOS version is built
with the scripts in `tool/`, which need an Apple developer account.

## Contributing

Bug reports and pull requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). The license covers the code. "EventPics" is a registered EU
trademark, so please publish changed versions under a different name and icon.
