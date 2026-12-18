# Git Workflow

## Current state
This directory has no .git metadata. Branches, commits, status, and configured remotes cannot be inspected. The supplied URL https://github.com/yassinebaid/Slider-Crank.git is not configured locally. No init, clone, commit, or push was performed.

## Intended branches
- main: reviewed integrated baseline
- backend: kinematics, geometry, validation
- gui: App Designer and parameters
- animation: drawing and playback
- analysis: summaries, comparisons, graphs
- documentation: project documentation

Preserve branches/remotes; never force-push. Confirm repository identity and status before Git changes.

Each member works on an agreed branch and owns corresponding folders. Agree on shared interfaces first; avoid concurrent edits to the same .mlapp. Review focused diffs and run documented checks in MATLAB R2024 before merging. Project lead coordinates integration and final validation. Record the actual remote, branches, and commit history after the real checkout is available.
