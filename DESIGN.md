# StenoFit design review
## Audit
- Welcome used a boxed orange icon, weak title and a loose button. Group decisions into six steps with a persistent action, tactile selection and full-bleed cutout.
- Today had a row of empty bars, four competing tool icons, a small body, unrelated rows and a tinted Material bar. Use one weekly arc, date, centered body stage, clear start action and four quiet destinations.
- Anatomy and demos looked like disconnected beads. Retain the projected 3D rig, refine the silhouette, add a grounding shadow, move tools to one strip and support reduced motion.
- Search lost vertical space to wrapped chips. Use a single filter line, a dedicated sheet and cropped muscle studies. Give instructions and previous sets separate rows.
- Equipment exposed machine inventories everywhere. Summarize profiles and keep save visible while editing.
- Train and session screens used anonymous lists and nested cards. Separate programs from user routines. Align numeric inputs, actions, previous values and rest status.
- Progress lacked a headline metric and comparisons. Use six zero-baseline columns and a comparison with the previous period, highlight PRs and add achievement and completion views.
- Settings and Pro read like text dumps. Group preferences by intent, surface benefits first, and isolate development actions.

## System
Use graphite typography on warm paper or charcoal. Reserve tangerine for action, focus, progress and records. Base spacing 8, half-step 4, page inset 24. Compact display type, tabular figures and caption labels. Flat surfaces, 12–16 corners, no elevation except platform overlays. Use icons for recognizable actions with tooltips. Tab selection retains each destination. Detail screens push and short-lived choices use sheets. Respect system text scaling, contrast, safe areas and reduced motion. Show explicit empty, loading and retry states. Review light and dark screenshots with synthetic data isolated from production storage.

## Review method
The fixture in integration_test/review_test.dart builds an in-memory journal. It covers the welcome screen, active and empty histories, a long display name, the anatomy stage, exercise search and detail, equipment, training plans, two logging modes, a recap, progress, achievements, settings and the subscription screen. The screenshots in review/redesign are app-layer captures. The Android launch capture is a separate cold start. These screens use sample workouts only during tests.

## Changes after inspection
- The equipment editor and preferences needed stronger selected-label contrast. Labels now use the foreground token for their actual surface. Seven weekly goal choices share a row.
- The previous body silhouette read as separate shapes. The explorer and target previews now share contoured cross sections. Selecting a region uses the same projected geometry as rendering.
- Added numerical labels to the trend bars and muted the zero baseline. Identical performances show a short comparison. A matched performance preserves the original record.
- Completed inputs retain readable numbers. Expand a history row to revisit its recap. Greetings use the first word of the saved display name while settings preserve the entire name.

## Second pass
Reviewed the 17 light and 17 dark views side by side. The chosen values stand out in both preference screens. Weekly controls fit on one row, the first-name variant fits the dashboard, locked sets are legible, and the charts label previous and current periods. The body remains a simplified procedural model. The five looping demonstrations use a separate articulated rig. Human review should focus on movement quality, stylized muscle boundaries, touch accuracy and physical-device performance.

## Calendar dashboard
Reviewed the Today, Pro, upcoming and past states in light and dark on iPhone 17e. The profile and achievement controls flank the subscription action. Local date keys keep plans on their intended day. Filled and outlined dots distinguish exercise history from scheduled sessions. The single rotating figure now uses curved chest contours, greater muscle definition, a softer silhouette and graphite training shorts. The geometry is stylized and approximate. The gallery uses a synthetic profile and simulated Pro status.

## Exercise library
The model sits between the filter controls and results. Its horizontal gesture rotates the figure while vertical movement scrolls the page. The full-screen explorer provides zoom. The app bar retains the visibility control after scrolling. The muscle menu, body highlights and results share the route's selection. While the model is hidden, the menu still indicates the active muscle.

The Exercises screen lists accessible matches first. A Pro heading counts the blurred rows below. The first row shows Unlock with Pro and the rest show lock icons. Tapping any locked row opens the same offer. A search with no results offers to clear filters.
