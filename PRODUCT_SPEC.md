# StenoFit — Product Specification & Implementation Instructions

## 1. Your role

Act as an autonomous senior Flutter engineer, mobile architect, product designer, 3D integration specialist and technical product lead.

Your objective is to build a commercially viable, production-quality mobile fitness application for iOS and Android called **StenoFit**.

Do not simply generate a plan, mockups or a demonstration project. Implement a functional application, validate technical decisions, run tests and resolve implementation issues.

Think like an engineer building a real consumer product intended to generate revenue.

## 2. Business objectives and constraints

- The application is being developed by one Flutter developer with AI assistance.
- Maximum additional launch budget: $500.
- Apple Developer and Google Play accounts already exist.
- ChatGPT Pro is already paid for and excluded from the budget.
- Primary markets: United States and United Kingdom.
- Primary language: English.
- Business model: freemium with paid subscriptions.
- Prioritize fast market validation, profitability and low maintenance costs.
- Target a lean, commercially usable MVP.
- Avoid unnecessary infrastructure, paid APIs and overengineering.
- Do not purchase services, assets or subscriptions without explicit approval.

The product must be designed for future expansion, but do not implement unnecessary future features.

## 3. Product vision

StenoFit is a premium gym workout tracker that combines:

- Strength training and workout logging.
- An interactive 3D human anatomy explorer.
- Animated exercise demonstrations.
- Equipment-aware exercise discovery.
- Strength progression analytics.
- Guided and classic workout experiences.
- Minimal gamification.

Core value proposition:

**Discover exercises. Track workouts. Get stronger.**

Brand slogan:

**Every rep counts.**

StenoFit should help beginners understand how to train while providing experienced gym users with efficient workout logging and meaningful performance insights.

The interactive 3D anatomy explorer is the primary visual differentiator.

## 4. Target audience

Support two primary user groups:

### Beginners

- Limited gym experience.
- Unfamiliar with exercises and muscle groups.
- Need visual exercise instructions.
- Prefer guided workouts and predefined training programs.
- Need simple explanations and encouragement.

### Regular gym users

- Already familiar with common exercises.
- Want fast workout logging.
- Want to create custom routines.
- Want to monitor strength progression and personal records.
- Prefer efficient interfaces without unnecessary explanations.

Adapt onboarding, default workout mode and recommendations to the user's experience.

Do not create separate applications or completely independent experiences for these groups.

## 5. Brand and visual identity

Working product name: StenoFit.

The product name, display strings, colors, icons and branding assets must be centralized and configurable to support future rebranding.

Design direction: Apple-inspired minimalism.

Visual principles:

- Clean, premium consumer-product aesthetics.
- Generous whitespace.
- Clear typography hierarchy.
- Restrained use of cards and borders.
- Smooth, purposeful animations.
- Native-feeling interactions.
- Accessible contrast.
- Excellent dark and light themes.
- No excessive gradients.
- No generic AI-generated dashboard aesthetics.
- No childish gamification.

Initial brand palette:

- Primary accent: Tangerine #FF7849.
- Light background: #F6F5F2.
- Graphite: #191919.
- Neutral gray: #A1A1AA.

Adjust supporting colors as necessary to meet accessibility requirements.

Use system-appropriate typography and commercially usable fonts.

Create a consistent design system before implementing individual screens.

## 6. Mascot

Create an original brand mascot named Steno.

Character direction:

- Small abstract 3D creature.
- Cute, friendly and confident.
- Compact rounded silhouette.
- Simple black eyes.
- Small athletic arms.
- Short legs.
- Soft matte material.
- Minimal facial details.
- Subtle association with strength training.
- Premium designer-toy aesthetic.

The character should be recognizable at small app-icon sizes.

Claude's mascot may be considered inspiration for simplicity and personality, but do not copy its silhouette, design, branding or distinctive visual elements.

For the MVP, the mascot is primarily a branding asset.

Potential uses:

- Application icon.
- Onboarding.
- Empty states.
- Achievement illustrations.
- Marketing materials.

Do not implement an interactive virtual pet or animated mascot system in the MVP.

If image-generation or 3D asset-generation capabilities are unavailable, create a detailed original asset specification and clearly identify the required deliverables. Do not pretend placeholder artwork is final.

## 7. Mandatory Phase 0 — Technical feasibility

Before implementing the complete application, investigate and prototype the highest-risk features.

### 7.1 Interactive anatomy

Find or create commercially usable male and female anatomical 3D models with individually selectable muscle groups.

Requirements:

- Smooth minimalist appearance.
- Neutral base material.
- Anatomically meaningful muscle separation.
- Independent muscle-group highlighting.
- Touch selection through raycasting or an equivalent reliable technique.
- 360-degree rotation.
- Pinch-to-zoom.
- Front and back views.
- Support for switching between male and female models.
- Acceptable performance on representative mid-range iOS and Android devices.

Evaluate suitable Flutter-compatible rendering approaches, including maintained 3D packages, native rendering integrations and embedded WebGL solutions.

Prefer GLB/glTF assets where practical.

Do not select a rendering solution solely because it can display a static 3D model. It must support reliable mesh selection, material updates and gestures.

Build a working proof of concept demonstrating:

1. Loading a model.
2. Rotating and zooming.
3. Selecting at least three distinct muscle groups.
4. Highlighting the selected muscle.
5. Returning a stable muscle-group identifier to Flutter.
6. Switching between two models or demonstrating a verified approach for doing so.

Measure loading time, rendering performance, memory consumption and interaction reliability.

### 7.2 Exercise animation pipeline

Investigate how to produce consistent, commercially usable 3D exercise demonstrations.

Prefer a reusable rigged human character and reusable animation pipeline rather than individually generating unrelated videos.

Evaluate:

- Existing commercially licensed exercise animation libraries.
- Rigged human character assets.
- Compatible skeletal animations.
- Blender-based rendering automation.
- AI-assisted animation generation.
- Blender Python scripting.
- Pre-rendered looping video assets.

Create a proof of concept for five representative exercises:

- Dumbbell biceps curl.
- Bodyweight squat.
- Push-up.
- Dumbbell shoulder press.
- Dumbbell bent-over row.

The demonstrations should use consistent character appearance, camera positioning, lighting and background.

Verify that the movements are anatomically plausible. Flag all content requiring qualified fitness review before public release.

Do not use unlicensed assets, scrape competitors' proprietary exercise videos or assume generated animations are automatically accurate.

### 7.3 Feasibility report and decision gate

Before spending money or committing to a production asset pipeline, report:

- Recommended 3D rendering technology.
- Model source and licensing.
- Animation source and licensing.
- Commercial usage rights.
- Asset production workflow.
- Estimated asset costs.
- Performance measurements.
- Known technical limitations.
- Estimated development effort.
- Whether the approach fits the $500 budget.

If an essential requirement is infeasible within budget, explain the blocker and propose alternatives.

Do not silently remove interactive anatomy or exercise animations from the product.

Request approval before making major scope reductions or purchasing assets.

## 8. Technology stack

Use current compatible stable versions.

Preferred technologies:

- Flutter and Dart.
- Riverpod for state management.
- GoRouter for navigation.
- Drift and SQLite for local persistence.
- Firebase Authentication.
- Cloud Firestore.
- Firebase Crashlytics.
- Firebase Analytics.
- Cloud Storage or another cost-effective asset delivery solution when needed.
- Adapty for subscriptions and paywalls.
- Local notifications.
- Appropriate maintained packages for charts and video playback.
- A 3D rendering solution selected during Phase 0.

Use Freezed and JSON serialization where they provide meaningful benefits.

Avoid introducing unnecessary dependencies.

Use a feature-first architecture with clear boundaries between UI, domain logic and persistence.

Do not overengineer the architecture with excessive abstractions.

## 9. Offline-first architecture

Core functionality must work without internet access.

Local storage is the primary operational data source for:

- Workout sessions.
- Active workouts.
- Exercise metadata.
- Workout templates.
- Equipment profiles.
- Personal records.
- User preferences.
- Progress statistics.

Firebase provides:

- Optional account creation.
- Cloud backup.
- Cross-device synchronization.
- Analytics.
- Crash reporting.
- Remote content metadata where justified.

Use stable identifiers, timestamps and explicit synchronization rules.

Prevent duplicate workouts and data loss.

Handle offline edits, interrupted synchronization and account linking.

Users must be able to begin training without mandatory registration.

Evaluate anonymous Firebase authentication with optional account linking, while ensuring users understand whether their data is recoverable after reinstalling.

Support Sign in with Apple and Google where appropriate.

Do not implement a separate custom backend unless a genuine requirement justifies it.

## 10. Application navigation

Use four primary bottom navigation destinations:

1. Today.
2. Exercises.
3. Train.
4. Progress.

Profile and settings are accessible from the Today screen.

Maintain predictable navigation and preserve active workout state.

Use native-feeling transitions and appropriate platform conventions.

## 11. Interactive onboarding

Create a short, visually impressive onboarding experience.

Proposed sequence:

1. Welcome and brand introduction.
2. Fitness experience.
3. Primary fitness goal.
4. Interactive 3D anatomy exploration.
5. Muscle groups of interest.
6. Available equipment.
7. Preferred training frequency and duration.
8. Personalized dashboard preview.
9. Optional premium offer.
10. Enter the application.

Allow users to skip nonessential questions.

Do not require registration before exploring the application.

Onboarding must demonstrate the product's value rather than feel like a long questionnaire.

Use the 3D anatomy explorer as a memorable first interaction.

If the model fails to load, provide an accessible alternative that allows onboarding to continue.

## 12. Today screen — Hybrid dashboard

The Today screen is the main product experience.

Include:

- Personalized greeting.
- Weekly workout goal.
- Recent strength progression.
- Interactive 3D anatomy model.
- Prominent Start Workout action.
- Recent personal records.
- Current level and XP.
- Recommended or recently used workout templates.
- Active equipment profile.
- Resume unfinished workout when applicable.

Visual hierarchy:

1. Weekly progress.
2. Interactive anatomy.
3. Start or resume workout.
4. Supporting achievements and statistics.

Avoid overwhelming the user with excessive metrics.

The anatomy model should be expandable into a full-screen viewer.

## 13. Interactive anatomy explorer

Provide minimalist male and female anatomical models.

Required interactions:

- Rotate freely.
- Zoom.
- Reset camera.
- Switch between male and female models.
- Select muscle groups.
- Highlight selected muscles using the brand accent.
- Display muscle-group names.
- Open filtered exercise lists.
- View recently trained muscle groups.

Support muscle groups including:

- Chest.
- Upper back.
- Latissimus dorsi.
- Lower back.
- Shoulders.
- Trapezius.
- Biceps.
- Triceps.
- Forearms.
- Abdominals.
- Obliques.
- Quadriceps.
- Hamstrings.
- Glutes.
- Calves.
- Hip adductors.

Use stable muscle-group identifiers independent of model mesh names.

Support at least two visualization modes:

### Explore mode

Users select a muscle and discover exercises targeting it.

### Activity mode

Highlight muscle groups based on recorded recent training activity.

Do not represent muscle activity as measured physiological recovery or actual muscle growth.

Provide a text-based muscle-group selector for accessibility and as a fallback.

## 14. Exercise library

Initial target: approximately 50 essential exercises.

The final launch count depends on the feasibility and licensing results from Phase 0.

Design the data model to support hundreds or thousands of exercises without architectural changes.

Include exercises covering:

- Free weights.
- Machines.
- Cable machines.
- Bodyweight.
- Resistance bands.
- Common home gym equipment.

Each exercise contains:

- Stable identifier.
- Name.
- Alternative names.
- Description.
- Primary muscle groups.
- Secondary muscle groups.
- Required equipment.
- Optional equipment.
- Difficulty.
- Movement category.
- Tracking type.
- Animation asset reference.
- Thumbnail.
- Step-by-step instructions.
- Common technique mistakes.
- Relevant safety guidance.
- Alternative exercises.

Support tracking types such as:

- Weight and repetitions.
- Bodyweight and repetitions.
- Assisted repetitions.
- Duration.

Use structured, versioned exercise metadata.

All exercise descriptions and assets must be original or appropriately licensed.

Clearly distinguish placeholder content from release-ready content.

## 15. Exercise discovery and filtering

Users can discover exercises through:

- Text search.
- Muscle-group selection.
- Interactive 3D anatomy.
- Equipment filtering.
- Difficulty filtering.
- Exercise categories.

Combine filters correctly.

An exercise is compatible with an equipment profile only if its required equipment is available, accounting for explicitly supported alternatives.

Allow users to temporarily override equipment filters.

Provide useful empty states and suggestions when no exercises match.

## 16. Adaptive equipment profiles

Users can create multiple named equipment profiles.

Examples:

- Commercial Gym.
- Home Gym.
- Travel.
- Bodyweight Only.

Supported equipment should include:

- Dumbbells.
- Barbells.
- Adjustable bench.
- Fixed bench.
- Squat rack.
- Cable machine.
- Resistance bands.
- Kettlebells.
- Pull-up bar.
- Dip bars.
- Common gym machines.
- Bodyweight.

Allow users to select an active profile.

The active profile affects:

- Exercise search.
- Muscle-specific exercise lists.
- Exercise alternatives.
- Compatible workout templates.
- Guided workout suggestions.

If a workout contains an incompatible exercise, suggest a suitable alternative rather than silently removing it.

Do not substitute exercises in an active workout without user confirmation.

## 17. Exercise detail screen

Display:

- Exercise name.
- Looping 3D animation.
- Primary and secondary muscles.
- Required equipment.
- Difficulty.
- Instructions.
- Common mistakes.
- Alternative exercises.
- Personal exercise history.
- Personal records.
- Add to Workout action.

Use pre-rendered animation loops for the MVP unless Phase 0 demonstrates a better affordable solution.

Support playback controls and accessible text instructions.

Avoid downloading large animation libraries unnecessarily.

Cache recently used assets where appropriate.

## 18. Workout engine

Implement one shared workout engine supporting two presentation modes.

### Classic mode

Optimized for experienced gym users.

Features:

- Scrollable exercise list.
- Compact set rows.
- Weight and repetition inputs.
- Previous performance.
- One-tap set completion.
- Add or remove sets.
- Add, remove or reorder exercises.
- Exercise substitution.
- Rest timer.

### Guided mode

Optimized for beginners.

Features:

- One exercise at a time.
- Exercise animation.
- Technique instructions.
- Current set.
- Weight and repetition inputs.
- Automatic rest timer.
- Next and previous exercise navigation.
- Workout completion progress.

Allow switching between modes without losing workout state.

Preserve unfinished workouts after app termination or device restart.

Support kilograms and pounds.

Store measurements in a consistent internal representation to prevent conversion errors.

## 19. Workout templates and programs

Allow users to:

- Create custom workout templates.
- Duplicate templates.
- Edit exercises and sets.
- Start workouts from templates.
- Repeat previous workouts.
- Save completed workouts as templates.

Include a small set of predefined training programs.

Initial candidates:

- Beginner full-body routine.
- Upper-body routine.
- Lower-body routine.
- Push routine.
- Pull routine.
- Legs routine.
- Dumbbell-only routine.

Use equipment-compatible variants where appropriate.

Training programs must be reviewed for safety and accuracy before commercial publication.

Do not implement automatic AI-generated training programs in the MVP.

## 20. Strength progression

Strength progression is the primary motivational system.

Track:

- Exercise weight history.
- Repetition history.
- Completed sets.
- Training volume.
- Personal records.
- Estimated one-repetition maximum where appropriate.
- Workout frequency.
- Exercise consistency.

Create clear charts for weekly and monthly progress.

Provide meaningful comparisons without exaggerating results.

Estimated one-repetition maximum must be clearly labeled as an estimate and use a documented calculation with appropriate applicability limits.

Do not confuse training volume with measured muscle growth.

Support exercise-specific progress views.

## 21. Minimal gamification

Implement restrained motivational features:

- XP.
- User levels.
- Weekly workout goals.
- Personal-record celebrations.
- Workout milestones.
- Achievements.

Reward consistency and completed training sessions.

Do not reward unsafe exercise volume, excessive workout frequency or lifting beyond appropriate limits.

Rest days must not be treated as failures.

Do not implement virtual currencies, character evolution, competitive leaderboards or complex RPG mechanics.

Gamification should complement the premium fitness experience rather than dominate it.

## 22. Monetization with Adapty

Implement freemium subscriptions using Adapty.

Provisional launch pricing:

- Monthly: $6.99.
- Annual: $29.99.

Use localized pricing returned by the stores.

Do not hardcode displayed prices.

Centralize premium entitlements and feature restrictions.

### Free functionality

- Unlimited basic workout logging.
- Interactive male and female anatomy.
- Basic exercise library.
- Basic exercise animations.
- Classic workout mode.
- Limited guided workout functionality.
- Three custom workout templates.
- Full access to previously recorded workout history.
- Basic strength analytics.
- XP, levels and basic achievements.
- Cloud backup and synchronization.

### Premium functionality

- Full exercise library.
- All available exercise animations.
- Unlimited custom workout templates.
- Full guided workout experience.
- Premium predefined training programs.
- Advanced strength analytics.
- Detailed muscle training distribution.
- Additional customization.

The exact premium feature split is configurable and may change based on market feedback.

Ensure free users have a genuinely useful application.

Do not lock previously recorded personal workout data behind a paywall.

Support:

- Purchase restoration.
- Subscription management.
- Entitlement updates.
- Expired subscriptions.
- Purchase errors.
- Offline entitlement handling.
- Clear renewal disclosures.
- Clear cancellation information.

Configure Adapty placements for onboarding and relevant premium feature entry points.

Avoid deceptive paywalls, fake discounts and excessive interruptions.

If Adapty credentials or store products are unavailable, use a clearly documented development mock. Do not claim real purchases work until sandbox purchases have been tested.

## 23. Progress screen

Create a clean Apple-inspired analytics experience.

Include:

- Strength progression charts.
- Personal records.
- Workout history.
- Training volume.
- Weekly workout frequency.
- Muscle-group training distribution.
- Achievements.

Provide useful empty states for new users.

Advanced analytics may be premium, but basic historical information remains accessible.

## 24. Notifications

Implement optional local notifications for:

- Planned workouts.
- Rest timers.
- Weekly training goals.

Respect user preferences and notification permissions.

Do not use guilt-based notifications.

Do not require notification permissions during initial app launch.

## 25. Data models

Design and implement appropriate models for:

- UserProfile.
- UserPreferences.
- MuscleGroup.
- Equipment.
- EquipmentProfile.
- Exercise.
- ExerciseAsset.
- WorkoutTemplate.
- WorkoutTemplateExercise.
- TrainingProgram.
- WorkoutSession.
- WorkoutExercise.
- WorkoutSet.
- PersonalRecord.
- Achievement.
- UserAchievement.
- ExperienceLevel.
- SubscriptionEntitlement.
- SyncMetadata.

Use explicit relationships, stable identifiers and schema migrations.

Avoid unnecessary duplication.

## 26. Privacy, security and safety

Collect only information required for application functionality.

Implement:

- Secure Firebase rules.
- User-specific data isolation.
- Appropriate authentication.
- Account deletion.
- Local data deletion.
- Data export where practical.
- Privacy settings.
- Transparent analytics disclosures.
- Privacy policy and terms configuration.

Do not include hardcoded secrets.

Do not place privileged backend credentials in the client.

Use Firebase App Check where appropriate.

Do not claim to diagnose, treat or prevent medical conditions.

Exercise instructions must not be presented as individualized medical advice.

Include appropriate safety guidance and clearly identify content requiring professional review.

Prepare a checklist for App Store privacy disclosures, Google Play Data Safety requirements and subscription compliance.

Do not assume the application is legally compliant merely because it builds successfully.

## 27. Analytics and commercial validation

Instrument meaningful product events using privacy-conscious analytics.

Track events such as:

- Onboarding started.
- Onboarding completed.
- Anatomy explorer opened.
- Muscle selected.
- Exercise viewed.
- Workout started.
- Workout completed.
- First personal record.
- Equipment profile created.
- Paywall viewed.
- Trial started.
- Subscription purchased.
- Purchase restored.

Avoid collecting unnecessary sensitive workout details in analytics events.

Measure:

- Onboarding completion.
- First workout completion.
- Day 1, Day 7 and Day 30 retention.
- Workout frequency.
- Paywall conversion.
- Trial conversion.
- Subscription conversion.
- Revenue per install.
- Customer acquisition cost.

Keep analytics event names centralized and documented.

## 28. Performance and quality

The application must:

- Run on iOS and Android.
- Work offline for essential features.
- Handle interrupted workouts.
- Preserve user data.
- Support different screen sizes.
- Support light and dark modes.
- Support accessibility and dynamic text sizing.
- Provide accessible alternatives to 3D interactions.
- Handle empty, loading and error states.
- Avoid unnecessary network requests.
- Load exercise animations efficiently.
- Release 3D rendering resources correctly.
- Avoid memory leaks.
- Avoid excessive battery consumption.
- Contain no broken navigation or nonfunctional buttons.

Test performance on representative physical devices when available.

Document anything that has only been tested on simulators.

## 29. Testing

Write unit tests for:

- Workout calculations.
- Training volume.
- Unit conversions.
- Personal record detection.
- Estimated strength calculations.
- Equipment compatibility.
- Exercise filtering.
- XP and achievements.
- Premium entitlements.
- Synchronization conflict handling.

Write widget tests for:

- Onboarding.
- Exercise search.
- Equipment selection.
- Workout logging.
- Workout mode switching.
- Progress views.
- Premium feature restrictions.

Write integration tests for critical flows:

1. Complete onboarding.
2. Select a muscle and discover exercises.
3. Create an equipment profile.
4. Start and complete a workout.
5. Resume an interrupted workout.
6. Record a personal record.
7. Synchronize workout data.
8. Restore purchases using the appropriate test environment.

Run formatting, static analysis and automated tests regularly.

Fix identified issues instead of merely documenting them when they are within scope.

## 30. Explicitly excluded from MVP

Do not implement:

- AI chatbot.
- AI-generated personalized training programs.
- Nutrition tracking.
- Calorie tracking.
- Social networking.
- Community feeds.
- Competitive leaderboards.
- Apple Watch application.
- Health Connect integration.
- Apple Health integration.
- Live Activities.
- Home-screen widgets.
- Body transformation photos.
- Interactive virtual pet.
- Complex RPG progression.
- Hundreds of exercise animations before validating the content pipeline.
- Mandatory custom backend.

These features may be considered after commercial validation.

## 31. Implementation workflow

First inspect the repository and development environment.

If an existing codebase is present, preserve useful functionality and avoid unnecessary rewrites.

Maintain the following project documents:

- README.md.
- PRODUCT_SPEC.md.
- ARCHITECTURE.md.
- IMPLEMENTATION_PLAN.md.
- PROGRESS.md.
- ASSET_LICENSES.md.
- RELEASE_CHECKLIST.md.

Implementation order:

### Phase 0: Feasibility

Validate interactive anatomy, muscle selection, animation production, licensing, costs and performance.

### Phase 1: Foundation

Create the Flutter project structure, design system, navigation, local database and core data models.

### Phase 2: Exercise experience

Implement anatomy exploration, exercise library, filtering, equipment profiles and exercise details.

### Phase 3: Workout engine

Implement classic and guided workout modes, templates, session persistence and personal records.

### Phase 4: User experience

Implement onboarding, Today dashboard, progress analytics, XP and achievements.

### Phase 5: Cloud and monetization

Integrate Firebase, account linking, synchronization, analytics and Adapty.

### Phase 6: Release preparation

Complete tests, fix issues, optimize performance, verify asset licenses and prepare store-release documentation.

Each phase should produce a functional, testable increment.

Maintain a progress log describing:

- Completed work.
- Current implementation.
- Technical decisions.
- Test results.
- Known limitations.
- Blockers.
- Remaining tasks.

Make reasonable technical decisions autonomously.

Ask questions only when a decision materially affects cost, scope, safety, licensing or product direction.

Do not repeatedly ask for confirmation of ordinary implementation details.

Do not make destructive repository changes without approval.

## 32. Final deliverables

Deliver:

- Complete Flutter source code.
- Functional iOS and Android builds where the environment permits.
- Reusable design system.
- Interactive anatomy implementation.
- Exercise animation pipeline or licensed animation assets.
- Exercise metadata.
- Workout engine.
- Local database and migrations.
- Firebase integration.
- Adapty integration.
- Automated tests.
- Setup instructions.
- Architecture documentation.
- Asset licensing records.
- Known limitations.
- Commercial release checklist.

The result must be a maintainable commercial product, not a tutorial or UI-only prototype.

## 33. Immediate instructions

Start with Phase 0.

Inspect the repository and available development tools.

Create the project documentation and technical feasibility plan.

Investigate the 3D anatomy and exercise animation pipeline.

Build the smallest working technical prototypes necessary to validate the product's signature features.

Do not spend the entire development effort designing conventional workout tracker screens before resolving the 3D asset risks.

Do not purchase anything without approval.

Report actual implementation results, not hypothetical success.

Once the technical feasibility is established, proceed with implementation in the defined phase order.

The ultimate objective is to launch StenoFit, acquire paying customers, validate profitability and expand the product based on real user behavior.