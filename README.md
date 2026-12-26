# indiscipleship_admin

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# InDiscipleship-Admin

## Firebase Storage image loading on Flutter Web

If Firebase Storage images fail to load in the web app with an HTTP
`statusCode: 0`, configure CORS on the Firebase Storage bucket. This project
uses the bucket `indiscipleship-cb71a.firebasestorage.app`.

Install and authenticate the Google Cloud CLI, then run this command from the
project root:

```powershell
gcloud auth login
gcloud storage buckets update gs://indiscipleship-cb71a.firebasestorage.app --cors-file=storage-cors.json --project=indiscipleship-cb71a
```

The policy only permits browser image reads (`GET` and `HEAD`). Firebase
Storage security rules still control access to the files.
