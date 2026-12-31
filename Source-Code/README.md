# Carrear Specific Applications

The Dart and Flutter application lives here. Its package name is
`carrear_specific_applications`. Run all Flutter commands from this folder.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Branding

The app uses a green-and-white Material 3 theme. Its custom open-book-and-leaf logo
is shown in the welcome screen and Android launcher icon; the reusable SVG source is
`assets/branding/carrear_career_logo.svg`.

The bottom navigation includes Home, Certificates, Explore, Profile, and Settings.
The Profile tab links to validated registration and login forms with demo
authentication. Demo accounts are held in memory only and are cleared when the
app closes; do not use real credentials.

Home shows certificate totals, all certificates expiring within 30 days
(nearest expiry first), and the three most recently added records. It starts
with sample data. The Certificates tab can add entries with issue and expiry
dates, edit saved entries, and delete them after confirmation. Saved entries
are stored locally with shared preferences, show their expiry status, can be
searched by name or issuer and filtered by status, and update the dashboard; no
cloud sync is configured.
