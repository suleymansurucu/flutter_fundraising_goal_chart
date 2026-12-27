# Charity Progress

A free web app that shows a fundraiser's progress towards its goal, live.
Organizers record donations; everyone else watches the chart on a big screen or
through a link. It does not process payments.

Live site: https://charityprogress.com

## How it fits together

| Part | Where | Notes |
| --- | --- | --- |
| App (Flutter web) | `lib/` | Sign-in, campaigns, live chart |
| Public pages (HTML) | `site/`, `scripts/build_site.py` | Flutter draws to a canvas that search engines cannot read, so these are plain HTML |
| Security rules | `firestore.rules` | Tested in `firebase_tests/` |
| Hosting | `firebase.json` | Routes, redirects and headers |

Inside `lib/`: `models` hold the data, `services` talk to Firestore,
`controllers` hold the session, `views` are pages and `widgets` are shared parts.

### Data

- `users/{uid}`: profile, private to its owner
- `users/{uid}/fundraiser/{id}`: campaign, private
- `users/{uid}/fundraiser/{id}/donations/{id}`: donation, private
- `publicCharts/{id}`: what link viewers see. It exists only while sharing is on, and names are masked unless the organizer shows them.

## Development

You need Flutter 3.35 or newer, Node.js, Java and the Firebase CLI.
Create `lib/firebase_options.dart` with `flutterfire configure`.

```bash
firebase emulators:start --only auth,firestore
flutter run -d chrome --dart-define=USE_EMULATORS=true
```

With the emulators, reloading the page signs you out. This does not happen in
production.

### Tests

```bash
flutter test
cd firebase_tests && npm install && npm test
```

### Build and deploy

```bash
scripts/build.sh            # checks, tests and builds into build/web
scripts/build.sh --deploy   # and publishes hosting, rules and indexes
```

Do not deploy the output of `flutter build web` alone: the public pages and
versioned file names are added by the script.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## License

See [LICENSE](LICENSE).
