# StenoFit development log
2026-12-13 • New mobile project, stable Flutter 3.50.2. Phase 0 testing procedural orthographic 3D with projected ellipsoid picking and articulated motion. No spending.

Phase 0 passed picking and loop smoke checks. See FEASIBILITY.md. Phase 1 generated Riverpod provider and Drift journal passed persistence test, analyzer clean, Android debug rebuilt with compileSdk 37. Phase 2 catalog and discovery in progress.
iOS Simulator build succeeded after the provider was generated. Phase 2 implemented 50 original exercise records, compound filters, profile editing, anatomy and detail views. Exercise-to-session connection continues in Phase 3.
Phase 3 completed shared set editor, session persistence, seven routines, custom templates, timers and records. Six tests, analysis and Android debug passed. Phase 4 wired onboarding, dashboard and progress.
2026-12-14 • Phase 4 analyzer, simulator build and full journal widget journey passed. Test now checks selected equipment. Phase 5 Firebase manual record sync, opt-in telemetry, notifications, Adapty flow and debug restore being integrated. No live credentials.

Phase 5 adapters compiled. Real Firebase, Apple and Google auth, Firestore, Crashlytics, telemetry, Adapty and store restoration require staging configuration. Sync is manual. No hosted resources, spending, paid assets or release submission.

Phase 6 review • 13 host tests passed and static analysis was clean before extra layout coverage. SQLite file reopen, conflict resolution, invalid catalog reference rejection, simulated Pro lapse and restore covered. Contact sheet exposed press clipping and push-up drift. Reframed camera and anchored the feet, then re-rendered. Early iOS integration run missed the equipment action on narrow screens. Moved Save and activate to a persistent footer. Checking the small-screen layout and rerunning native tests.

### Review checkpoint • 14 December 2026
- Host suite passed 14 tests. Added a 320 × 640 dark layout at 1.35 text scale and fixed a menu overflow. Format and analyzer clean.
- The five integration cases passed on iPhone 17 Pro Simulator (iOS 26.4) and Pixel 10 Pro emulator (Android API 37.2). These include the workout journey and UI restart, in-process merge, cached expiry, simulated purchase restoration and actual native SQLite startup. Live service calls were not exercised. The final menu width adjustment was covered in the host suite.
- Android normal debug build installed and cold-launched on the temporary emulator. Saved onboarding and Today captures under review/. The emulator was then closed. No personal phone was used.
- Next session should start with README.md and RELEASE_CHECKLIST.md. Priorities are expert fitness and anatomy review, physical-device profiling, staging configuration, two-account rules tests, notifications, store sandbox and privacy checks. Five demos are implemented. The other 45 records show target images and text. The schematic body and English UI copy remain review material. No production release or purchase was made.
- Final standard iOS Simulator debug build installed and launched to onboarding. Screenshot in review/ios-review.png. Builds in build/app/outputs/flutter-apk/app-debug.apk and build/ios/iphonesimulator/Runner.app. No signed distribution archive.

### Redesign • 14 December 2026
- Applied the Flutter architecture and Dart readability skills. Added generated Riverpod view models, repository injection, Freezed snapshots, feature directories and provider tests. Preserved schema v1, storage keys, catalog IDs, account and store adapters, old import paths and the existing tests.
- Reworked both themes and navigation, replaced mascot and launcher art, and added a contoured anatomy mesh with matching picking. Reworked setup, discovery, workout modes, completion, history, charts, rewards, settings and Pro.
- First screenshot pass led to explicit selection colors, a single-row goal control, readable locked workout fields, first-name greeting and bar labels. Added separate filter state per library route. Generator and analyzer passed. All 19 host tests passed, including surface coverage for 16 muscle groups on each model.
- Both native flow suites passed five cases on the iPhone 17e simulator and Pixel 10 Pro emulator. The Android debug APK was cold-launched on the temporary emulator. See review/redesign/android-launch.png. Closed the emulator after verification.
- Added Recap under each history entry. Shared personal-best calculations with workout completion and corrected singular labels. New widget regression checks tied sessions and historical volume. All 20 host tests passed and analysis was clean. Run the iOS capture script independently from any other integration suite because Flutter shares its generated integration entry point.
- Visually inspected 17 app views in each theme on iPhone 17e. The capture helper hit an incompatible find invocation on macOS during the second pass. Copied fresh images from the simulator while the fixture ran, replaced the invocation with cp -Rp, and verified all 34 timestamps and images. The repaired script passed shell syntax and its freshness check independently. Review notes and links are in DESIGN.md and review/redesign/README.md. Real store transactions, staging cloud access, physical-device measurements and professional anatomy review remain release checks.
- Final standard iOS Simulator debug build installed and launched on iPhone 17e. Verified welcome art in review/redesign/ios-launch.png. Left this simulator running for review. The Android APK and iOS Runner.app are normal debug builds.

### Floating tab navigation • 14 December 2026
- The shared tab shell overlays the scrollable page. Forward reading collapses the labeled bar into four icons. Scrolling back or selecting a tab restores the labels. Bottom padding stays fixed so the last row can clear the expanded controls. Each tab retains its scroll position and accessible label.
- Analyzer clean, 21 host tests passed, including a 320 × 640 navigation regression. Android debug build passed.
- iPhone 17e simulator scroll reversal passed in both themes. Verified 36 captures, including compact states. See review/redesign/navigation.png. Standard iOS debug build installed and launched.

### Calendar dashboard • 14 December 2026
- Applied the supplied phone image as layout direction. Kept the tangerine identity, single interactive model and floating navigation. Replaced the header with an account photo or fallback, first name, trophy count and subscription control.
- Added a weekly calendar, date picker and date-specific history. Future and current dates accept multiple independent workout plans. The editor supports exercise choice, order and set targets. The existing journal stores the plans locally, preserves them through restart, and retires a started plan when its workout is completed.
- Refined the procedural body profiles, muscle shading, chest contours, training shorts and picking. Checked front, rear and angled poses using tool/body_preview.dart.
- Fixed a small-phone header overflow using a compact subscription icon. All 23 host tests passed, including scheduling, editing, removing, reopening and completion. Analyzer clean. Android debug build passed.
- The iPhone 17e simulator review passed with 42 fresh captures. Inspected Today and both scheduled and logged sessions in both themes. Preview in review/redesign/calendar.png. Rebuilt, installed and launched the normal iOS Simulator app. Live account photos and production entitlements require external configuration.

### Exercise discovery and Pro preview • 14 December 2026
- Exercises now shows a collapsible anatomy viewer under the filters. Horizontal drag rotates, vertical drag scrolls, and muscle taps toggle the shared filter. The exercise picker starts collapsed. Selection survives hiding and reopening the model.
- Generated libraryAccess controls the stable preview for each muscle and equipment selection. Free users can open up to three eligible exercises. Other matching rows are blurred, excluded from keyboard focus and exposed as unlock actions to screen readers. Exact search preserves access. Selecting a locked row opens the existing library placement.
- Refined head, ears, hands, knees, lower legs, shorts and muscle contours. Surface illumination uses the slope of adjacent cross sections. Verified projected hit regions and inspected four model views. Flutter analysis clean. All 25 host tests passed, including live preview state, selection, blur and simulated Pro unlock. Android debug build succeeded.
- The iOS review suite passed and verified 48 fresh captures. Inspected the new library states in both themes and saved review/redesign/exercises.png. Standard iOS debug build installed and launched on iPhone 17e. No live purchase performed.

### Single anatomy model • 14 December 2026
- Removed the alternate body geometry, body selector and turn button from the shared viewer. Kept drag rotation, automatic orientation for selected muscles, selection and camera reset.
- Tested the compact, inline and full layouts. All 26 host tests and both preview renders passed. Flutter analysis clean. Android debug build succeeded.
- Built, installed and launched the updated iOS debug app on the iPhone 17e simulator.

### Fixed exercise access • 14 December 2026
- Catalog v2 assigns 16 free movements by stable ID and reserves the other 34 for Pro. Every muscle group, the five demos and all four starter routines have free coverage. The library and picker show accessible results and one upgrade card with the hidden count.
- Search, equipment and muscle filters preserve tiers. Details and new sessions check membership. Saved routines remain editable and history is preserved. After a lapse users can finish an active session.
- Regenerated Riverpod code. All 28 host tests passed, including upgrade, expiry and picker coverage. Flutter analysis clean. Android debug build passed.
- iOS review suite passed with 48 fresh captures. Inspected both themes, free and simulated Pro results. Rebuilt and launched the normal debug app on iPhone 17e Simulator.

### Restored blurred exercise previews • 14 December 2026
- Kept the fixed 16 free and 34 Pro exercises. Restored a blurred preview for each matching Pro exercise in the library and picker. The first preview shows Unlock with Pro and the rest show lock icons. The header counts all matching exercises.
- Updated tests to check blur, accessible labels and simulated unlocking. All 28 host tests passed. Flutter analysis clean. Android debug build passed.
- Verified 48 iOS captures and inspected the restored rows in both themes. Rebuilt and launched the normal app on iPhone 17e Simulator.
