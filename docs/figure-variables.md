# Figure 1: Variables of the Boundary Value Problem

Explanation of every symbol in Figure 1 of the project description (transformer geometry and boundary value problem).

## Coordinates and the region

| Symbol | Meaning |
|---|---|
| $x,\ y$ | Position in the drawing plane: $x$ to the right, $y$ upwards, in metres. |
| $z$ (hidden in $A_z$, $J_z$) | The third direction, **perpendicular to the screen**. "2-D" means nothing changes along $z$; the transformer is treated as infinitely long in that direction, so results come out **per metre of depth**. |
| $\Omega$ | The **whole computational domain**: the grey, blue and red areas together. It is printed in the grey corner, but it means everything inside the outer rectangle. |
| $(x,y)\in\Omega$ | "for every point inside the domain". |

## Boundary symbols

| Symbol | Meaning |
|---|---|
| $\partial\Omega$ | The **boundary** (outer edge) of $\Omega$. The $\partial$ here means "edge of", not a derivative. |
| $\partial_D\Omega$ | The **Dirichlet boundary**: the left, right and top outer edges. There the *value* of $A_z$ is fixed. |
| $\partial_N\Omega$ | The **Neumann boundary**: the bottom edge (the curly brace). There the *slope* of $A_z$ across the edge is fixed. |
| $\vec n$ (red arrows) | The **outward unit normal**: an arrow of length 1, perpendicular to the boundary, pointing *out* of the domain. On the left edge $\vec n = (-1,0)$, on the right $(1,0)$, on top $(0,1)$, on the bottom $(0,-1)$. |

## Materials and sources

| Symbol | Meaning |
|---|---|
| Grey area | **Iron core**. |
| Blue area | **Air** inside the core window. |
| Red areas | The two **coils** (windings), primary and secondary. |
| $\mu_r$ | **Relative permeability**: how much more easily a material carries magnetic flux than vacuum. It has no unit. Iron: $\mu_r = 1000$. Air and copper: $\mu_r = 1$. |
| $\mu$ | **Absolute permeability**: $\mu = \mu_0\,\mu_r$, with $\mu_0 = 4\pi\times10^{-7}\ \text{H/m}$ (vacuum). The PDE uses $\dfrac{1}{\mu}$, which is called the reluctivity $\nu$. |
| $J_z$ | **Current density** along $z$, in $\text{A/m}^2$: the current flowing through each square metre of the coil cross-section. In a coil with $N$ turns carrying current $I$ it is $J_z = \dfrac{N I}{A_\text{coil}}$. It is $J_z = 0$ in the iron and the air, since no current flows there. |
| $\otimes$ | Current flowing **into** the screen ($-z$), like seeing the tail feathers of an arrow. So $J_z < 0$ in the left coil. |
| $\odot$ | Current flowing **out of** the screen ($+z$), like seeing the arrow's tip. So $J_z > 0$ in the right coil. |

The two coils carry equal and opposite currents. This is the loaded or short-circuit condition, where the main core flux cancels and only the **stray field** remains.

## The unknown and the equations

| Symbol | Meaning |
|---|---|
| $A_z(x,y)$ | The **magnetic vector potential**, $z$-component, in $\mathrm{Wb}/\mathrm{m}$ (equivalently $\mathrm{T}\cdot\mathrm{m}$). It's the quantity being solved for: one number per point. Its contour lines are the magnetic field lines. The flux density $\mathbf{B}$ (in tesla) is computed from it; see the formula below this table. |
| $\dfrac{\partial}{\partial x},\ \dfrac{\partial}{\partial y}$ | **Partial derivatives**: how fast something changes when you move only in $x$, or only in $y$. |
| $\dfrac{\partial A_z}{\partial n}$ | The **normal derivative**: how fast $A_z$ changes when you step straight out through the boundary, along $\vec n$. Formally $\dfrac{\partial A_z}{\partial n} = \vec n\cdot\nabla A_z$. On the bottom edge $\vec n = (0,-1)$, so it's just $-\dfrac{\partial A_z}{\partial y}$. |

The magnetic flux density follows from $A_z$:

$$
\mathbf{B} = \nabla\times\left(A_z\,\hat{\mathbf{z}}\right)
\qquad\Longrightarrow\qquad
B_x = \frac{\partial A_z}{\partial y},
\qquad
B_y = -\frac{\partial A_z}{\partial x}
$$

### What the three equations say

**1. The field equation, valid everywhere inside $\Omega$:**

$$
-\frac{\partial}{\partial x}\!\left(\frac{1}{\mu}\frac{\partial A_z}{\partial x}\right)
-\frac{\partial}{\partial y}\!\left(\frac{1}{\mu}\frac{\partial A_z}{\partial y}\right) = J_z
$$

Currents ($J_z$) create magnetic potential, and the material ($\mu$) decides how it spreads out. This is Ampère's law written in terms of $A_z$. It has the same form as the electrostatic equation in the example code, with $\varepsilon\to\frac1\mu$ and charge $\to J_z$.

**2. The Dirichlet condition on the left, right and top edges:**

$$
A_z = 0 \quad \text{on } \partial_D\Omega
$$

$A_z$ is constant along the edge, so the edge is itself a field line. **No flux leaves the core to the outside**; the field lines run along the outer edge.

**3. The Neumann condition on the bottom edge:**

$$
\frac{\partial A_z}{\partial n} = 0 \quad \text{on } \partial_N\Omega
$$

This means $B_x = 0$ there, so **field lines cross the bottom edge at right angles**. This is a **symmetry line**: the figure shows only the top half of the transformer, and the bottom half is its mirror image. Using the symmetry halves the computation. Remember to double the energy at the end.
