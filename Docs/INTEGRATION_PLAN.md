# Integration Plan

## Interfaces
Use ../FUNCTION_CONTRACT.md as source for shared units and boundaries. Backend APIs accept explicit inputs and return documented values. Graphics/animation consume computed coordinates and histories. Exact signatures and result structures need team agreement.

## Folder ownership
- Backend/Kinematics, Geometry, Validation: Member 2; equations reviewed by Member 1.
- MainApp: Member 3.
- Visualization and Animation: Member 4.
- Analysis, Tests, documentation: Member 5.
- Project lead coordinates shared interfaces and integration.

## Sequence
Approve model and contract; implement backend; integrate drawing/plots; integrate animation; connect App Designer; define pump use case; run MATLAB R2024 checks; review diffs/docs before merge. Each merge requires documented inputs, outputs, edge cases, and actual verification evidence.
