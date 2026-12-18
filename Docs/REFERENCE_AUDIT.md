# Reference Audit

## SliderCrankAnimation
Likely upstream: https://github.com/taochenshh/Slider-Crank-Animation. Its public page lists README.md, slider.m, and slider_crank.m, and describes a two-file MATLAB animation launched from slider.m. The local root-level files were copied unchanged into References/SliderCrankAnimation for separation; byte-level identity with upstream was not verified. The README is summarized in Upstream_README.md. No LICENSE file was visible in the repository listing, so no upstream source code is reused by the new implementation.

The scripts illustrate crank-pin trigonometry, rod-closure position, velocity/acceleration constraint solving, plots, and frame capture. The legacy implementation also handles offset e; this application uses the independently derived inline positive-X model in Docs/Mathematical_Model.md. The legacy animation recreates figures and captures frames, so it is inspiration only and not used in the nonblocking UI. Runtime compatibility was not tested.

## App Designer
Existing root Wiper_Mechanism.mlapp and Report.pdf are copied unchanged into this folder; originals remain. The .mlapp archive includes an App Designer model, MATLAB document, metadata, and screenshot. Metadata title is Wiper Mechanism, creator Pranav, description says a wiper based on a slider mechanism. PDF metadata says WIPER MECHANISM, 18 pages. The embedded screenshot shows execution-time and angle sliders, link-length inputs, graph-selection checkboxes, save/load controls, an output area, a validity indicator, and Evaluate/Run/Clear buttons. No standalone README/license found. Use GUI organization as inspiration; do not copy the whole app. Interactive controls/callbacks and MATLAB release could not be audited because startup failed.

## Repository
Supplied URL: https://github.com/yassinebaid/Slider-Crank.git. Local folder has no Git metadata. Online inspection was inaccessible, so remote branches, README, and license are unverified.
