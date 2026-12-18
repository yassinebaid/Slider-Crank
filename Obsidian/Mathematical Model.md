# Mathematical Model

Inline geometry: O=(0,0), slider on +X, theta measured counterclockwise from +X. Crank pin A=(r cos(theta), r sin(theta)); slider pin B=(xB,0).

Rigid rod closure gives (xB-r cos(theta))^2+r^2 sin(theta)^2=L^2. The right-hand branch is:
q=sqrt(L^2-r^2 sin(theta)^2), xB=r cos(theta)+q.
Because L>r, q is real and positive. Rod vector A-to-B is (q,-r sin(theta)), so phi=atan2(-r sin(theta),q).

Differentiating position:
dx/dtheta=-r sin(theta)-r^2 sin(theta)cos(theta)/q.
d2x/dtheta2=-r cos(theta)-r^2(cos(theta)^2-sin(theta)^2)/q-r^4 sin(theta)^2 cos(theta)^2/q^3.
Then v=omega*dx/dtheta and a=omega^2*d2x/dtheta2+alpha*dx/dtheta.
theta(t)=theta0+omega0*t+0.5*alpha*t^2; omega(t)=omega0+alpha*t; omega0=2*pi*RPM/60.

Stroke is 2r. Dead centers are theta=0 and pi; velocity is zero there and acceleration is generally nonzero. Units: mm, s, rad, rad/s, rad/s^2, mm/s, mm/s^2. No forces or friction are modeled. See repository Docs/Mathematical_Model.md for full derivation.

Additional plots derive crank-pin velocity and acceleration components from A=(r cos(theta),r sin(theta)): vAx=-r*omega*sin(theta), vAy=r*omega*cos(theta), aAx=-r*(alpha*sin(theta)+omega^2*cos(theta)), aAy=r*(alpha*cos(theta)-omega^2*sin(theta)). Crank-pin speed is r*abs(omega). Rod angular velocity is -r*omega*cos(theta)/q. Connecting-rod center speed uses the geometric midpoint velocity, the mean of endpoint A and slider B velocities. These remain kinematic quantities only.
