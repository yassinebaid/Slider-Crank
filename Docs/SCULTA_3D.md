# Sculta 3D integration

The 3D view uses separate Sculta-generated STL meshes and the same MATLAB
kinematics and playback clock as the 2D simulation. STL coordinates are in mm.
The assembly preview is a static pose at 0 degrees; it is not an animation.

The studio uses the emerald palette defined in `Visualization/StudioTheme.m`.
The 3D assembly includes a bearing pedestal, crank plate, tubular connecting
rod, joint eyes, slider, guide rails and fasteners. The 3D window displays
the assembly and camera controls. Numerical values remain in the studio.

## Use

From the project root in MATLAB, run `app = launchMotionStudio;`. Press
**Run Simulation**, then **Open Sculta 3D View**. Play, pause, step and scrub
in the Simulation tab to move the 3D assembly. In the 3D window select
**Rotate**, **Pan**, or **Zoom**, then drag over the model. Rotate is active
when the window opens. **Reset view** restores the initial camera and limits.
The MATLAB figure toolbar is also available. Close the 3D window or the studio to release the view.
After applying new parameters, run the simulation again. An open 3D view is
rebuilt when the crank radius or rod length changes.

Default meshes are in `Models3D/precision/`. For other dimensions the viewer
builds a temporary set using Node.js and the local Sculta runtime. The 3D
assembly currently requires r >= 30 mm, L >= 80 mm and L > r; the 2D model
retains its own validation rules. The model is educational geometry with ideal
pins and guides, not a manufacturing drawing or a contact simulation.

## Files and rebuilding

`Models3D/generatePrecision.mjs` writes dimensioned Sculta source for each part.
`Models3D/buildPrecision.mjs` exports individual STL files, `assembly.glb` and
`preview.png` using Sculta 0.4.7. `assembly.sculta` records the static assembly.
`Visualization/SliderCrankViewer.m` loads meshes once and updates rigid transforms
using the backend's crank pin, position and rod angle functions.

To rebuild from PowerShell in the project root:

```powershell
node Models3D/buildPrecision.mjs
```

For a separate output directory: `node Models3D/buildPrecision.mjs 50 150 <directory>`.
The build writes files in the chosen directory, so choose a new directory to
preserve existing exports. Sculta is distributed under GPL-3.0-or-later; its
license is included with the local package. The runtime is excluded from Git.

## Validation

Sculta exported the precision assembly and MATLAB R2026b batch constructed the
viewer, updated poses, invoked all four camera controls and closed the viewer.
Manual mouse interaction and physical clearances were not verified in batch.
