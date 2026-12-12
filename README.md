# 2-D Magnetostatic Analysis of Transformer

## Introduction

We use the finite element method (FEM) to estimate the reactive part of a transformer's stray (leakage) impedance. In the idealised short-circuit condition, the two coils carry equal and opposite currents. Their main core fluxes cancel, leaving the stray field. From its stored magnetic energy we obtain the stray inductance $L_\sigma$ and the stray reactance $X_\sigma = 2\pi f L_\sigma$.

We adapted the course's 2-D electrostatic Laplace solver in `PMS_ex5_FEM_Electrostatic/` into the magnetostatic solver in `simulation/`.

## Theory: 2-D FEM magnetostatic problem ($A_z$ formulation)

### From Maxwell's equations to the potential equation

In magnetostatics, Ampère's law and Gauss's law for magnetism give

$$
\nabla\times\mathbf H=\mathbf J,
\qquad \nabla\cdot\mathbf B=0.
$$

We satisfy the divergence condition by writing $\mathbf B=\nabla\times\mathbf A$. For linear, isotropic materials, $\mathbf H=\nu\mathbf B$, where the reluctivity is $\nu=1/(\mu_0\mu_r)$.

The fields are independent of $z$ and the current density is $\mathbf J=J_z\mathbf e_z$. We choose $\mathbf A=A_z(x,y)\mathbf e_z$, which automatically satisfies the Coulomb gauge $\nabla\cdot\mathbf A=\partial A_z/\partial z=0$. Taking the curl gives

$$
B_x=\frac{\partial A_z}{\partial y},
\qquad B_y=-\frac{\partial A_z}{\partial x}.
$$

Since $\mathbf B\cdot\nabla A_z=0$, contours of $A_z$ trace magnetic field lines. Substitution into the $z$-component of Ampère's law gives

$$
-\nabla\cdot(\nu\nabla A_z)=J_z \quad \text{in }\Omega.
$$

### Boundary value problem

The domain $\Omega$ covers the upper half of the transformer. The iron core has $\mu_r=1000$, while air and copper have $\mu_r=1$. The left coil carries $J_z=-J_0$ into the plane and the right coil carries $J_z=+J_0$ out of the plane. In air and iron, $J_z=0$.

- **Dirichlet boundary** $\partial_D\Omega$ (left, right and top). We set $A_z=0$. The potential is constant along each edge, so $\mathbf B$ is tangential and no flux crosses the boundary.
- **Neumann boundary** $\partial_N\Omega$ (bottom symmetry line at $y=y_{\min}$). We impose $\nu\,\partial A_z/\partial n=0$. Hence $B_x=0$ and the field crosses the symmetry line perpendicularly.

### Weak formulation

We multiply the governing equation by a test function $w$ that vanishes on $\partial_D\Omega$ and integrate by parts. The boundary term vanishes because $w=0$ on the Dirichlet edges and $\nu\,\partial A_z/\partial n=0$ on the Neumann edge. We seek $A_z$ satisfying the prescribed boundary values and, for every such $w$,

$$
\int_\Omega \nu\,\nabla A_z\cdot\nabla w\,d\Omega
=\int_\Omega J_z w\,d\Omega.
$$

At material interfaces (iron/air/copper) the physical conditions are continuity of $B_n$ and of $H_t$, i.e. continuity of $A_z$ and of $\nu\,\partial A_z/\partial n$. Shared nodal values give the first; the weak form satisfies the second naturally, so no extra interface treatment is needed.

### FEM discretisation

On each first-order triangle $e$ of area $S_e$, we approximate $A_z$ by $\sum_{i=1}^3 N_i a_i$, where $a_i$ are nodal potentials. We use the same linear shape functions $N_i$ for testing. For cyclic permutations $(i,j,k)$ of $(1,2,3)$, define

$$
b_i=y_j-y_k,\qquad c_i=x_k-x_j,\qquad
\nabla N_i=\frac{(b_i,c_i)}{2S_e}.
$$

With constant reluctivity and current density on each triangle, the element stiffness and load entries are

$$
K_{e,ij}=\frac{\nu_e}{4S_e}(b_i b_j+c_i c_j),
\qquad f_{e,i}=\frac{J_{z,e}S_e}{3}.
$$

We assemble these contributions into the sparse system $K\mathbf a=\mathbf f$. For each Dirichlet node, we replace its row with the corresponding identity row and set its load entry to zero. MATLAB solves the resulting system directly with `Az = K \ f`.

### Post-processing

The gradient of the linear potential is constant on each triangle, so each element has one flux density vector $\mathbf B_e$. For plotting, we average the vectors at each node using incident triangle areas as weights. For energy, we use the element values directly. The upper half stores the following energy per metre of depth:

$$
W'_{\mathrm{half}}=\frac12\int_\Omega \nu\,|\mathbf B|^2\,d\Omega
=\frac12\sum_e \nu_e|\mathbf B_e|^2 S_e.
$$

Symmetry doubles both the energy per metre and the meshed cross-sectional area $A_{\mathrm{coil,mesh}}$ of the right coil. With depth $\ell$ and $N$ turns per coil, the full energy and winding current are

$$
W=2W'_{\mathrm{half}}\ell,
\qquad I=\frac{2J_0 A_{\mathrm{coil,mesh}}}{N}.
$$

Using $W=L_\sigma I^2/2$, we obtain

$$
L_\sigma=\frac{2W}{I^2},
\qquad X_\sigma=2\pi f L_\sigma.
$$

The assignment leaves four inputs unspecified. [The driver](https://github.com/mkaefer1/transformer-magnetostatic-analysis/blob/2a4f69ac00ea46a0e56708745e7bf1460c73dc5d/simulation/main.m#L23-L30) assumes $J_0=10^6\,\mathrm{A/m^2}$, $N=1$, $\ell=1\,\mathrm m$ and $f=50\,\mathrm{Hz}$.

## Running the simulation

Open [simulation/main.m](simulation/main.m) in MATLAB and run it. No toolboxes are required. The script [adds its subfolders to the MATLAB path](https://github.com/mkaefer1/transformer-magnetostatic-analysis/blob/2a4f69ac00ea46a0e56708745e7bf1460c73dc5d/simulation/main.m#L4-L5) and [loads the mesh](https://github.com/mkaefer1/transformer-magnetostatic-analysis/blob/2a4f69ac00ea46a0e56708745e7bf1460c73dc5d/simulation/main.m#L47) relative to its own location. Edit the `par.*` settings at the top of the script to change the model parameters.

The script opens four figures showing the geometry, the mesh with Dirichlet nodes, contours of $A_z$ and a filled plot of $\lvert\mathbf B\rvert$ with field arrows. It prints a [table of assumptions and results](https://github.com/mkaefer1/transformer-magnetostatic-analysis/blob/2a4f69ac00ea46a0e56708745e7bf1460c73dc5d/simulation/main.m#L123-L145) in the MATLAB console.

## Deliverables and results

| Deliverable | Where | Result |
|---|---|---|
| Theoretical description of the 2-D FEM magnetostatic problem (Az-field formulation) | [Theory](#theory-2-d-fem-magnetostatic-problem-a_z-formulation) | Derivation of the $A_z$ equation, weak form and triangular finite elements. |
| Simulation of potential and field distribution in the transformer | [Solve and field recovery](https://github.com/mkaefer1/transformer-magnetostatic-analysis/blob/2a4f69ac00ea46a0e56708745e7bf1460c73dc5d/simulation/main.m#L65-L79) | RESULT_PENDING |
| Computing the magnetic energy and inductance | [Post-processing](#post-processing) | RESULT_PENDING |
| Magnetic potential- and magnetic field plot | [Field plots](https://github.com/mkaefer1/transformer-magnetostatic-analysis/blob/2a4f69ac00ea46a0e56708745e7bf1460c73dc5d/simulation/main.m#L83-L95) | RESULT_PENDING |
| The corresponding Matlab code | [simulation/](simulation/) | MATLAB solver, mesh inputs and plotting functions. |

See [Code structure](docs/ARCHITECTURE.md) and [Figure 1 symbols](docs/figure-variables.md).
