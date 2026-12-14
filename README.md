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

## Source layout

- `lib/app.dart` configures the app and its theme.
- `lib/core/` contains shared constants, theme configuration, utilities, and
  services.
- `lib/features/` organizes feature screens and widgets.
- `lib/shared/widgets/` contains reusable interface foundations.
