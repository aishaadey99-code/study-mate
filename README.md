# Study Mate

Study Mate is a university study planner built with Flutter for Android and
the web.

## App foundation

The app uses a centralized Material 3 sage-and-cream theme, Firebase
Authentication, and a responsive dashboard with subject and assignment
management.

## Firestore data

Each signed-in user’s data is stored under their own document:

- `users/{uid}/subjects/{subjectId}`
- `users/{uid}/assignments/{assignmentId}`
- `users/{uid}/studyStreak/summary`
- `users/{uid}/studyDays/{yyyy-MM-dd}`

The root `firestore.rules` file is referenced by `firebase.json`. Review and
deploy these rules through Firebase when ready; they are not deployed
automatically by this project. The dashboard calculates overall and
subject-level assignment progress from the Firestore streams and records one
study check-in per user per local calendar day.

## Run locally

```sh
flutter pub get
flutter run
```

## Deploy to Vercel

Connect the repository to Vercel with the repository root as the project root.
The checked-in `vercel.json` runs `scripts/vercel-build.sh`, publishes
`build/web`, and routes SPA requests to the Flutter entry point. The script uses
an installed Flutter SDK when available; otherwise it obtains the stable SDK
before resolving packages and building the release web app.

The Firebase web options used by the app are in
`lib/firebase_options.dart`; keep that file available to the build. Do not put
private credentials in the repository. No Android or Firebase project settings
are changed by the Vercel build.

## Source layout

- `lib/app.dart` configures the app and its theme.
- `lib/core/` contains shared constants, theme configuration, utilities, and
  services.
- `lib/features/` organizes feature screens and widgets.
- `lib/shared/widgets/` contains reusable interface foundations.
