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
Explore lets users select IT, Cloud, Cyber Security, and Data Science career
interests to see relevant certificate recommendations. Selections last for the
current app session; recommendations are informational and are not saved
certificates. Tapping a recommendation opens details about the credential,
skills covered, and potential career benefits.
The Profile tab links to validated registration and login forms with demo
authentication. Signed-in users can share a portable credential profile with a
random unique ID and their saved certificate details; email is excluded. The ID
lasts for the current demo session and is not a hosted lookup or proof of issuer
verification. Demo accounts are held in memory only and are cleared when the
app closes; do not use real credentials.
Signed-in users can edit their display name without changing their email or
credential profile ID. Settings includes a saved renewal-reminder toggle; turning
it off cancels scheduled reminders, and turning it on syncs reminders for saved
certificates. Settings also provides a confirmed sign-out action.
The app bar opens a recruiter demo directory with searchable sample profiles.
Its candidate and credential data is fictional and is not verified.

Home shows certificate totals, all certificates expiring within 30 days
(nearest expiry first), and the three most recently added records. It starts
with sample data. The Certificates tab can add entries with issue and expiry
dates, edit saved entries, and delete them after confirmation. Saved entries
are stored locally with shared preferences, show their expiry status, can be
searched by name or issuer and filtered by status, and update the dashboard.
On Android, saved certificates more than 30 days from expiry can receive one
local notification around 9 AM, 30 days before expiry; notification permission
is required. Demo sample certificates are not scheduled. The reminder service
also supports iOS when an iOS runner target is added. Certificates already
within the 30-day window are shown on the dashboard but do not get a past-due
reminder scheduled. Scheduled notifications are not available in the web app,
and no cloud sync is configured.
