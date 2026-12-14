# StenoFit
Offline strength journal and muscle explorer for Android and iOS. This repository is a review build. No account, payment or hosted assets are needed to try it.

## Run
Use Flutter stable 3.50.2 with Dart 3.14.2, JDK 17, Android SDK 37 and Xcode with an iOS 16+ target. Dependencies are locked. The first build needs internet for pub, native assets, Gradle and Swift Package Manager.

```sh
flutter pub get
flutter run
flutter analyze
flutter test
flutter test integration_test/flow_test.dart -d <simulator-id>
flutter test tool/preview.dart
flutter build apk --debug
flutter build ios --simulator
```

The preview command renders build/contact.png. Regenerate Riverpod providers and Freezed models with `dart run build_runner build` after editing their annotated sources. Run `dart format lib test integration_test tool` before review.

## Design review

See the [screen gallery](review/redesign/README.md) and [design notes](DESIGN.md). Run `bash tool/review.sh <booted-ios-simulator-udid>` on a disposable simulator to recapture the gallery with synthetic data. Flutter integration tests install test builds. Rebuild the app for normal use afterward.

## Explore exercises

In Exercises, swipe across the body to rotate or use the turn button. Select a muscle on the body or in the Muscle menu. Tap it again on the body to clear it. Hide model keeps the current selection. The workout picker starts with the model collapsed. Expand anatomy opens the larger pinch-to-zoom viewer.

Free access includes 16 exercises spanning every muscle group, all five animations and four starter programs. Pro adds 34 more exercises. The library and picker show every accessible match for the current filters. Matching Pro exercises appear as blurred rows with an unlock action. In the debug simulation, choose Simulate Pro and close the offer to see the same results unlocked.

## Plan and review workouts

Open Today. Tap your avatar for settings, the trophy for achievements, or Go Pro for subscription options. A premium badge replaces Go Pro while access is active. The app uses the signed-in account photo when available, then a profile initial or Steno.

Tap a date, use the arrows to change weeks or tap the month for the date picker. A filled dot marks completed workouts and an outlined dot marks a scheduled workout. Select a future day and tap Plan workout. Add exercises, set targets, and save. Use the pencil to edit a plan or the trash icon to remove it. Select a previous day and expand a workout to see the recorded sets and recap.

Plans stay on the device and appear in the JSON export. When the scheduled day arrives, start a plan from Today. Discarding an active session leaves the plan available. Finishing replaces it with the logged workout on its actual completion date.

## Five-minute walkthrough
1. Choose Guided and a commercial gym or skip onboarding. Tap the torso, turn the body and try the muscle menu. Expand the model and use the flame for the past seven days.
2. Open Exercises and search for curl. Inspect the looping guide. Add it, enter weight and reps, check the set and change modes. Leave the screen and resume on Today. Finish and tap View on the save confirmation for the recap. In Progress, expand a history entry and tap Recap to revisit it.
3. Save a previous workout as a routine. Switch to bodyweight equipment to review substitutions. Try the Pro preview from Settings. Simulate an entitlement, lapse and restore. These controls are debug only with no SDK key.
4. Export the journal before erasing local data. Export is readable JSON, not encrypted. It contains training history and preferences. There is no import UI.

## External setup
- Identifiers currently use fit.steno.stenofit. Reserve or replace these and configure signing before release. Replace the Android debug signing fallback. No store upload is part of development.
- Create dedicated staging and production Firebase apps. Run FlutterFire configuration for both platforms. Include the native Firebase files in the right targets and enable Android Google Services and Crashlytics plugins plus iOS symbol upload. Preserve the opt-out defaults. Set up Google OAuth clients, Android signing fingerprints, iOS reversed client URL scheme and Apple sign-in capability and provider. Register App Check providers, configure staging tokens separately, test rules in the emulator and deploy firestore.rules before enabling writes. Start with `--dart-define=FIREBASE=true`. No privileged keys belong in the app.
- In Settings sign in, verify or link the second provider and press Sync now. The first successful authentication binds this journal to one UID. Sign-out preserves local history and binding. Export and erase locally before switching users. Guest sessions have no remote identity. Manual sync requires connectivity. Retry after an interruption. Reverify a provider immediately before deleting an account.
- Configure Adapty access level pro and placements onboarding, settings, templates, programs, insights, guided and library. Attach monthly and yearly auto-renewing products. Suggested US prices are $6.99 and $29.99. Store titles, periods and prices are localized. Use standard subscriptions without offers until introductory pricing disclosures are tested. Supply public ADAPTY_KEY, PRIVACY_URL and TERMS_URL via --dart-define-from-file=config.private.json. Use HTTPS. Never embed a private API token. With no key release builds cannot purchase. Test real restoration and expiry with store sandboxes.
- Review [architecture](ARCHITECTURE.md), [feasibility](FEASIBILITY.md), [progress](PROGRESS.md), [asset provenance](ASSET_LICENSES.md) and [release gates](RELEASE_CHECKLIST.md).
