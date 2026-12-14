# Release gates
This is a review build. Do not publish with development entitlements, default signing, unreviewed content or untested live services.

## Content and product
- [ ] Obtain qualified coach review for every instruction, record formula, program and animation. Verify wrist and shoulder motion, range, breathing cues, knee tracking and contact with the floor. Confirm that assistance and total load conventions are clear.
- [ ] Review the procedural body for anatomical fidelity, visibility, selection and accessibility. Confirm whether stylized geometry meets the launch bar. Review written-only exercises before promoting video coverage.
- [ ] Review generated mascot rights, app name, icon safe areas, font and package notices. Verify contrast and touch targets with VoiceOver, TalkBack, large text, reduced motion and both themes.
- [ ] Check small phones, notches, orientation, long names, daylight saving changes, cold starts, process kills while typing, low storage and long histories. Measure UI and raster timings on physical midrange iOS and Android devices. Verify rest alerts after backgrounding, notification denial and reboot. Android delivery is inexact.

## Privacy and accounts
- [ ] Publish approved HTTPS privacy, support, retention, terms and deletion pages. Audit the current [Apple review guidelines](https://developer.apple.com/app-store/review/guidelines/) and [Google account deletion guidance](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en) with counsel for US and UK launch.
- [ ] Complete Apple privacy labels and privacy manifests, Google Play Data Safety and health app declarations based on actual production SDK traffic. Inventory fitness data, identifiers, purchase history, diagnostics, usage events, authentication, backup retention, encryption, third-party access and tracking. Review OS-level backup behavior. Confirm consent defaults and opt-out on a clean install.
- [ ] Verify owner-only Firestore rules with authenticated and unauthenticated emulator tests. Deny cross-user reads and writes. Check App Check enforcement, sign in, provider collision, unlink/re-authentication, Apple authorization revocation, sign out, deletion during network interruption and account recreation. Verify in-app and web deletion paths including any vendor data retention.
- [ ] Test two devices offline, replayed sync, tombstones, equal timestamps and a failed upload. Verify local-only active sessions remain untouched and exported JSON is accurate. Add schema compatibility checks before deploying new catalog versions.

## Commerce and distribution
- [ ] Configure Adapty, placements, localized monthly and annual products, access level and store review credentials. Verify no real purchase or simulated access in the wrong environment. Test success, pending, cancellation, refunds, grace, billing retry, account changes, restore, renewal, offline expiry and access to old history. Confirm localized renewal and cancellation disclosures for each offer.
- [ ] Verify consented event counts against sandbox store reports. Validate crash symbols, retention cohorts, spend attribution and onboarding measurement limitations before relying on conversion metrics.
- [ ] Configure production bundle IDs, signing, release schemes, version/build numbers and Android upload key. Check iOS distribution archive, Android release bundle, native symbols and 16 KB support. Run TestFlight and Play internal testing with real devices. Confirm screenshots accurately show available features, age rating, review notes and support contacts. Publish only after independent human approval.
