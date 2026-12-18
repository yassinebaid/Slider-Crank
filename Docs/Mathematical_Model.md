# Mathematical Model

## Geometry and coordinate convention

The mechanism is inline. The crank center is O=(0,0), the slider travels on the X axis, and positive slider motion is +X. The crank pin A is at radius r and crank angle theta measured counterclockwise from +X. The connecting rod has length L and the slider pin B is selected on the positive-X branch. Lengths use mm, time uses seconds, and internal angles use radians.

Crank-pin coordinates:

\[
x_A=r\cos\theta,\qquad y_A=r\sin\theta.
\]

The rigid-rod closure is

\[
(x_B-x_A)^2+(0-y_A)^2=L^2.
\]

Choose the right-hand slider solution:

\[
q=x_B-x_A=\sqrt{L^2-r^2\sin^2\theta},\qquad
x_B=r\cos\theta+q.
\]

Because L>r, q is real and bounded below by sqrt(L^2-r^2)>0 for every angle. The rod vector from A to B is (q,-r sin(theta)), so

\[
\phi=\operatorname{atan2}(-r\sin\theta,q).
\]

The two dead centers occur at theta=0 and pi: xB,max=L+r and xB,min=L-r. Therefore the theoretical stroke is 2r.

## Velocity derivation

Let s=sin(theta), c=cos(theta). Differentiating q with respect to theta gives q'=-r^2 s c/q. Thus

\[
\frac{dx_B}{d\theta}=-r s-\frac{r^2 s c}{q}.
\]

For theta-dot=omega:

\[
v=\dot{x}_B=\omega\left(-r\sin\theta-\frac{r^2\sin\theta\cos\theta}{q}\right).
\]

## Acceleration derivation

Differentiating the position derivative again:

\[
\frac{d^2x_B}{d\theta^2}
=-r c-\frac{r^2(c^2-s^2)}{q}-\frac{r^4s^2c^2}{q^3}.
\]

Using the chain rule with theta-double-dot=alpha:

\[
a=\ddot{x}_B=\omega^2\frac{d^2x_B}{d\theta^2}
+\alpha\frac{dx_B}{d\theta}.
\]

This is the implementation formula in Backend/Kinematics/calculateAcceleration.m. It agrees with differentiating the implemented position/velocity relationships; automated finite-difference tests are supplied in Tests/.

## Input motion and units

RPM converts to angular velocity by omega0=2*pi*RPM/60. Under constant angular acceleration alpha:

\[
\theta(t)=\theta_0+\omega_0t+\frac{1}{2}\alpha t^2,\qquad
\omega(t)=\omega_0+\alpha t.
\]

The GUI accepts the initial angle in degrees and converts at the backend boundary. Angular velocity is rad/s, angular acceleration rad/s^2, slider position mm, velocity mm/s, and acceleration mm/s^2.

## Assumptions and limits

Links are rigid, joints ideal, and the guide straight. Friction, clearance, forces, torque, pressure, valve dynamics, fluid losses, and efficiency are not modeled. RPM must be initially positive. The pump visualization illustrates suction/delivery direction from piston velocity only; its geometric indicators are not predictions of actual delivered flow. When alpha is nonzero, 60/RPM is a nominal cycle time based on initial speed, not an exact changing-speed period.

## Additional plotted kinematics

Differentiating A=(r cos(theta), r sin(theta)) gives crank-pin velocity and acceleration:

\[
v_{Ax}=-r\omega\sin\theta,\qquad v_{Ay}=r\omega\cos\theta,
\]
\[
a_{Ax}=-r(\alpha\sin\theta+\omega^2\cos\theta),\qquad
 a_{Ay}=r(\alpha\cos\theta-\omega^2\sin\theta).
\]
Crank-pin speed is r|omega|. Differentiating phi=atan2(-r sin(theta),q) gives rod angular velocity \(\dot{\phi}=-r\omega\cos\theta/q\). The connecting-rod center is its geometric midpoint, whose velocity is the mean of the endpoint velocities. These are kinematic quantities only.
