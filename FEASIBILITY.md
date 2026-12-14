# Anatomy and motion

## Current explorer

The explorer and library images project a procedural 3D surface with separate torso, arm and leg profiles. Vertices carry lighting and muscle colors. Hit testing checks the projected strips in reverse draw order. A tap follows rotation, translation and zoom. This is a stylized training aid. Limb overlap at side angles and approximate muscle boundaries need human review. The grid tests in test/surface_test.dart cover front and back views. The earlier speed measurements below apply only to the original rig. Profile the new mesh on physical devices before release.

## Original rig and exercise demonstrations


Original solids in 3D space share a procedural skeleton. Orthographic projection gives a rotated ellipse per spheroid. Draw in depth order and inverse-transform taps in reverse order. Flutter Canvas removes native surface lifecycle, JavaScript bridge and downloads. This is a stylized mannequin with approximate muscle regions. Depth sorting by centre can produce intersections, and it lacks the anatomy fidelity of a sculpted mesh. Evaluate GLB with [three_js](https://pub.dev/packages/three_js) and raycasting if reviewers require higher fidelity. Native Filament would require platform bindings and mesh mapping. Embedded Three.js would require a local WebGL page, gesture coordination and bridge validation. No head-to-head GPU benchmark.

On the development Mac, flutter test debug run, first construction 5.019 ms, mean 0.213 ms to project and record 300 frames, process RSS increase 26,591,232 bytes including JIT, test allocations and native pictures. Both variants returned 16/16 IDs on a front/back grid. No raster or device FPS inference. Profile cold load, thermal behaviour, peak RSS and touch errors on midrange phones before shipping.

Five four-second loops use angle functions and joint constraints. Curl flexes the elbow, squat flexes knees and hips, press elevates both arms, row keeps a fixed hinge, push-up uses anchored hands. Numeric checks only. Check ground contact, wrist alignment, range and equipment occlusion with a coach. Blender Python could bake reviewed poses to video, but adds runtime assets and render tooling. No Blender installed. AI motion lacks reliable joint constraints. [Setskit](https://setskit.com/) has rigs and Blender packs, with source above budget. Do not redistribute third-party clips or retarget without checking rights.

No paid dependencies or asset fees. Fits $500 excluding labour and unquoted professional review. Allow 2–5 developer days for device tuning and 0.5–1 day per additional validated motion. Continue with the original rig as a development asset. Defer production asset commitment until visual, device and safety review.

## Review pass
The contact sheet in review/contact.png compares both body variants and the two extreme poses of each motion. After adjusting press framing and push-up anchors, the final concurrent host suite observed 8.317 ms construction, 0.606 ms average display-list recording and 54,788,096 bytes RSS increase. Variance across runs was substantial. These are development diagnostics, not hardware acceptance benchmarks. Android and iOS emulation established startup, selection through the accessible list, persistence and navigation. They do not establish clinical validity, coaching accuracy or midrange device performance.
