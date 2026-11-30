# FUNCTION_CONTRACT.md
## Slider-Crank Motion Project â€” MATLAB R2024

**Purpose:** Agreed function interfaces for the five-person team before implementation.

**Scope:** In-line slider-crank only: crank, connecting rod, horizontal slider. This is not a general multi-linkage or Fourier-drawing simulator.

## 1. Conventions and assumptions

- `r`: crank radius (mm), `L`: connecting-rod length (mm), `theta`: crank angle (rad), counterclockwise from +X.
- `omega`: crank angular velocity (rad/s); `alpha`: crank angular acceleration (rad/s^2).
- `x`: slider coordinate measured from crank center O along +X (mm).
- Time in seconds; position in mm; velocity in mm/s; acceleration in mm/s^2.
- O=(0,0), A=(r cos(theta), r sin(theta)), B=(x,0).
- Rigid links, ideal joints, no friction/clearance, straight horizontal guide, prescribed crank motion. Kinematic analysis only.

### Input structure

```matlab
params.r = 50;                 % mm, > 0
params.L = 150;                % mm, > r
params.RPM = 300;              % rev/min, > 0
params.alpha = 0;              % rad/s^2; 0 means constant speed
params.initialAngle = 0;       % radians
params.duration = 0.2;         % seconds
params.sampleRate = 100;        % samples/second
```

### Output structure

```matlab
results.time
results.theta
results.omega
results.alpha
results.crankPinX
results.crankPinY
results.sliderX
results.sliderY
results.rodAngle
results.position
results.velocity
results.acceleration
results.stroke
results.minPosition
results.maxPosition
results.minVelocity
results.maxVelocity
results.minAcceleration
results.maxAcceleration
```

All arrays must have matching lengths. Keep calculations in radians; convert to degrees only for display.

## 2. Mathematical model

Define:

\[
q(\theta)=\sqrt{L^2-r^2\sin^2\theta}.
\]

### Position

\[
x_A=r\cos\theta,\quad y_A=r\sin\theta
\]

\[
x(\theta)=r\cos\theta+q(\theta),\quad y_B=0
\]

The positive root selects the in-line assembly branch with the slider to the right of O.

Connecting-rod angle, for drawing:

\[
\phi(\theta)=\operatorname{atan2}(-r\sin\theta,q(\theta)).
\]

This follows from the rod-length constraint
\((x-r\cos\theta)^2+(r\sin\theta)^2=L^2\).

### Crank input

For constant RPM:

\[
\omega=\frac{2\pi RPM}{60},\quad
\theta(t)=\theta_0+\omega t,\quad \alpha=0.
\]

If supporting constant angular acceleration:

\[
\theta(t)=\theta_0+\omega_0t+\frac12\alpha t^2,\quad
\omega(t)=\omega_0+\alpha t.
\]

### Slider velocity

\[
\frac{dx}{d\theta}
=-r\sin\theta-\frac{r^2\sin\theta\cos\theta}{q}.
\]

\[
v=\dot{x}=\frac{dx}{d\theta}\omega.
\]

### Slider acceleration

\[
\frac{d^2x}{d\theta^2}
=-r\cos\theta
-\frac{r^2(\cos^2\theta-\sin^2\theta)}{q}
-\frac{r^4\sin^2\theta\cos^2\theta}{q^3}.
\]

\[
a=\ddot{x}=\frac{d^2x}{d\theta^2}\omega^2+
\frac{dx}{d\theta}\alpha.
\]

For constant RPM, alpha=0. Stroke for an in-line slider-crank:

\[
S=2r,\quad x_{max}=L+r,\quad x_{min}=L-r.
\]

## 3. Function contracts

Use separate `.m` files for reusable calculations and plotting. UI callbacks stay in `MainApp.mlapp`; do not create a separate file for every tiny callback.

### Backend â€” Member 2

| Function / file | Inputs | Outputs | Responsibility |
|---|---|---|---|
| `validateInputs(params)` | params struct | `isValid, message` | Validate fields, finite numeric values, r>0, L>r, RPM>0, duration>0, sampleRate>0 and sensible sample count. |
| `calculateAngularVelocity(RPM)` | RPM | omega | Convert rev/min to rad/s. |
| `generateTimeVector(duration,sampleRate)` | duration, sample rate | time | Generate samples including start and end. |
| `generateCrankMotion(params,time)` | params, time | theta, omega, alpha | Generate crank motion arrays. |
| `calculatePosition(r,L,theta)` | r,L,theta array | position | Slider coordinate; use MATLAB element-wise operators. |
| `calculateVelocity(r,L,theta,omega)` | r,L,theta,omega | velocity | Slider velocity. |
| `calculateAcceleration(r,L,theta,omega,alpha)` | r,L,theta,omega,alpha | acceleration | Slider acceleration. |
| `calculateCrankPin(r,theta)` | r, theta | xA,yA | Crank-pin coordinates. |
| `calculateRodAngle(r,L,theta)` | r,L,theta | phi | Rod angle for drawing. |
| `calculateStroke(r)` | r | stroke | Return 2*r. |
| `calculateSimulation(params)` | params | results struct | Orchestrate validation, time, crank motion, position, velocity, acceleration and summary values. |

`calculateAngularVelocity` may return a scalar for constant RPM. If nonzero alpha is supported, `generateCrankMotion` returns arrays and all downstream array dimensions must match. Avoid duplicating equations in the GUI.

### Visualization â€” Members 3 and 4 coordinate

| Function / file | Inputs | Outputs | Responsibility |
|---|---|---|---|
| `drawMechanism(ax,r,L,theta)` | UIAxes, geometry, angle | graphics handles | Draw ground, crank, rod, slider and joints once. |
| `updateMechanism(handles,r,L,theta)` | handles, geometry, angle | updated handles or none | Update existing graphics object coordinates each frame. |
| `plotMotionGraphs(axP,axV,axA,results)` | three UIAxes, results | none | Plot position, velocity, acceleration versus time. |
| `displayResults(uiHandles,results)` | UI handles, results | none | Display stroke and extrema. |

### Animation â€” Member 4

| Function / file | Inputs | Outputs | Responsibility |
|---|---|---|---|
| `initializeAnimation(ax,r,L,theta0)` | UIAxes, geometry, start angle | handles | Create graphics objects once. |
| `animateMechanism(handles,r,L,results,playbackSpeed)` | handles, geometry, results, playback factor | none/status | Step through precomputed theta and call updateMechanism. |
| `resetAnimation(handles,r,L,theta0)` | handles, geometry, start angle | none | Restore initial configuration. |

Do not put the kinematic equations inside the animation loop.

### Analysis / export â€” Member 5

| Function / file | Inputs | Outputs | Responsibility |
|---|---|---|---|
| `calculateMotionSummary(results)` | results | summary struct | Calculate useful extrema and summary values. |
| `compareParameters(baseParams,changedParams)` | two parameter structs | comparison data | Run two simulations for comparison plots. |
| `exportResults(results,filePath)` | results, path | file/status | Optional CSV export. |
| `exportReport(results,params,filePath)` | results, params, path | file/status | Optional report export after core requirements work. |

## 4. App Designer integration

`MainApp.mlapp` owns controls and callbacks. Simulate callback should:
1. Read UI values into `params`.
2. Call `calculateSimulation(params)`.
3. Call graph and result-display functions.
4. Initialize/update mechanism graphics.
5. Start animation only when Run is pressed.

Illustrative callback (replace component names with actual App Designer names):

```matlab
function SimulateButtonPushed(app, event)
    params.r = app.RadiusEditField.Value;
    params.L = app.RodLengthEditField.Value;
    params.RPM = app.RPMEditField.Value;
    params.alpha = 0;
    params.initialAngle = deg2rad(app.InitialAngleEditField.Value);
    params.duration = app.DurationEditField.Value;
    params.sampleRate = app.SampleRateEditField.Value;

    [isValid, message] = validateInputs(params);
    if ~isValid
        uialert(app.UIFigure, message, 'Invalid Input');
        return;
    end

    results = calculateSimulation(params);
    plotMotionGraphs(app.PositionAxes, app.VelocityAxes, ...
                     app.AccelerationAxes, results);
    displayResults(app, results);
    % Initialize/update mechanism graphics using agreed handles.
end
```

GUI and visualization members must agree the exact UI component names and handle-passing convention before coding.

## 5. Validation and test cases

### Input rules
- r>0, L>r, RPM>0, duration>0, sampleRate>0.
- Reject missing, nonnumeric, NaN and Inf values.
- Check q(theta) is real and positive.

### Geometry checks: r=50 mm, L=150 mm

| Crank angle | Expected slider position |
|---:|---:|
| 0 deg | 200 mm |
| 90 deg | 141.421356 mm |
| 180 deg | 100 mm |
| 270 deg | 141.421356 mm |
| 360 deg | 200 mm |

Stroke = 100 mm. At 300 RPM, one revolution takes 0.2 s. At dead centers (0 and 180 degrees), slider velocity is zero; acceleration is generally not zero. Compare analytical velocity/acceleration against numerical finite differences as a secondary check with tolerance.

## 6. Team ownership and integration rules

| Member | Ownership |
|---|---|
| 1 | Derive/check equations, notation, worked examples and references. |
| 2 | Backend functions in `Backend/`. |
| 3 | `MainApp.mlapp` and UI components. |
| 4 | Mechanism drawing and animation. |
| 5 | Tests, summaries/comparisons, report and integration checklist. |

- Only Member 3 edits `MainApp.mlapp` during main integration.
- Agree signatures in this file before coding.
- Each member supplies a usage example and a test for each delivered function.
- Use separate Git branches and review before merging.
- Do not create unnecessary one-line functions; combine closely related operations when clearer.
- Core Slider-Crank must work and pass tests before optional features.

## 7. References for the equations

Use these as the team's primary mathematical references. Textbooks may use different angle directions, origins or slider-coordinate signs; reconcile conventions before comparing formulas.

1. **Penn State University, ME 481 â€” â€œGeometric Kinematics for Slider Crank.â€** Contains position, velocity, acceleration and jerk derivations. Recommended primary source for this project.  
   https://www.me.psu.edu/sommer/me481/notes_03_01.pdf (see â€œGeometric Kinematics for Slider Crankâ€, around PDF page 9).

2. **Middle East Technical University (METU), ME 301 â€” â€œKinematic Analysis: Velocity and Acceleration Analyses, Influence Coefficients.â€** University lecture slides specifically covering slider-crank velocity and acceleration.  
   https://ocw.metu.edu.tr/pluginfile.php/136909/mod_resource/content/1/Week%206.pdf

3. **University of Alicante â€” Machine and Mechanism Theory, â€œExample 2.2: Kinematic analysis of a slider-crank mechanism.â€** Worked vector-loop and analytical position analysis.  
   https://ingmec.ual.es/tmm/L02_06_example2.html

4. **Machines and Mechanisms: Applied Kinematic Analysis.** Textbook reference with slider-crank position, velocity and acceleration equations in its relevant chapters.  
   https://mathphyche.wordpress.com/wp-content/uploads/2020/01/machines-and-mechanisms.pdf

Recommended workflow: derive the equations from Penn State ME 481, cross-check velocity and acceleration with METU ME 301, then cite the exact page/equation numbers from the copies actually consulted in the final report.

## 8. Scope warning

These equations apply to the in-line slider-crank and the stated coordinate convention. An offset slider-crank, non-constant input motion, or force/dynamic analysis requires an extended/different model. Do not mix formulas from different sign conventions without deriving the transformation.
