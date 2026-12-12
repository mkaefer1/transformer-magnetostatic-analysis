# Transformer magnetostatics

## Overview

The simulation uses finite elements to estimate transformer stray impedance from a 2-D solution for the out-of-plane magnetic vector potential $A_z$ ([README.md:1](../README.md#L1), [project-description.pdf](../project-description.pdf) p. 6, Figure 1). The mesh covers the upper half of the transformer. Opposite winding current densities drive the solution. The left, right and top edges have fixed zero potential. The bottom interior carries the natural homogeneous Neumann condition ([docs/figure-variables.md:6–15](figure-variables.md#L6-L15), [simulation/main.m:18–35](../simulation/main.m#L18-L35), [preprocessing/dirichlet_nodes.m:4–11](../simulation/preprocessing/dirichlet_nodes.m#L4-L11), [fem/assemble_system.m:11–25](../simulation/fem/assemble_system.m#L11-L25), [51–61](../simulation/fem/assemble_system.m#L51-L61)).

The script reports stray inductance and its reactive contribution at the specified frequency ([main.m:102–117](../simulation/main.m#L102-L117), [137–144](../simulation/main.m#L137-L144)). Paths below are relative to simulation/ unless a different root is given.

| Repository path | Contents |
|---|---|
| [./](../) | [README.md](../README.md) and the assignment in [project-description.pdf](../project-description.pdf) |
| [docs/](./) | Figure 1 notation and this architecture guide |
| [simulation/](../simulation/) | [main.m](../simulation/main.m) sets parameters and coordinates the solve |
| [simulation/mesh/](../simulation/mesh/) | Four numeric input tables |
| [simulation/preprocessing/](../simulation/preprocessing/) | Mesh loading and node masks |
| [simulation/meshUtils/](../simulation/meshUtils/) | Triangle connectivity, coordinates and areas |
| [simulation/fem/](../simulation/fem/) | Assembly, constraints, field recovery, averaging and energy |
| [simulation/plotting/](../simulation/plotting/) | Figures, geometry, mesh, markers and contours |
| [PMS_ex5_FEM_Electrostatic/](../PMS_ex5_FEM_Electrostatic/) | Course reference project (TAs' electrostatic FEM example); basis for simulation/, not documented here |

## Method (how the code works)

**Governing equation.** The assembled system represents

$$
-\nabla\cdot(\nu\nabla A_z)=J_z,
$$

with magnetic reluctivity $\nu=1/(\mu_0\mu_r)$. Each triangle takes its relative permeability from its domain. The source is zero in iron and air, $-J_0$ in the left winding and $+J_0$ in the right winding ([fem/assemble_system.m:11–25](../simulation/fem/assemble_system.m#L11-L25)).

**Linear triangles (P1).** On a triangle of area $S_e$, each nodal basis function has constant gradient $\frac{(b_i,c_i)}{2S_e}$, where $b_i=y_j-y_k$ and $c_i=x_k-x_j$ for cyclic vertex indices $(i,j,k)$. The element matrix entries are

$$
K_{e,ij}=\frac{\nu_e}{4S_e}(b_i b_j+c_i c_j).
$$

Each of the three load entries is

$$
f_{e,i}=\frac{J_{z,e}S_e}{3}.
$$

The assembler adds these contributions to global rows and columns using the triangle’s node IDs ([fem/assemble_system.m:27–61](../simulation/fem/assemble_system.m#L27-L61), [fem/element_field.m:18–19](../simulation/fem/element_field.m#L18-L19)).

**Boundary conditions.** For each listed edge endpoint, a sum of incident triangle corner angles within `angleTol` of $2\pi$ identifies a fully surrounded interface node and removes it from the outer boundary ([preprocessing/outer_boundary_nodes.m:10–38](../simulation/preprocessing/outer_boundary_nodes.m#L10-L38)). Along $y=y_{\min}$, the bottom edge interior is left free, giving the natural condition $\nu\nabla A_z\cdot\mathbf n=0$ because assembly adds no boundary load. The bottom corners remain constrained ([preprocessing/dirichlet_nodes.m:4–11](../simulation/preprocessing/dirichlet_nodes.m#L4-L11), [fem/assemble_system.m:51–64](../simulation/fem/assemble_system.m#L51-L64)). Each constrained row becomes an identity row with zero right-hand side, enforcing $A_z=0$ ([main.m:33](../simulation/main.m#L33), [65–72](../simulation/main.m#L65-L72), [fem/apply_dirichlet.m:5–13](../simulation/fem/apply_dirichlet.m#L5-L13)).

**Field recovery.** Linear interpolation gives constant

$$
\mathbf B=\left(\frac{\partial A_z}{\partial y},-\frac{\partial A_z}{\partial x}\right)
$$

on each triangle ([fem/element_field.m:9–23](../simulation/fem/element_field.m#L9-L23)). For plotting, each node receives $\frac{\sum_e S_e\mathbf B_e}{\sum_e S_e}$ over its incident triangles. The code takes the magnitude after averaging the components ([fem/nodal_average.m:9–33](../simulation/fem/nodal_average.m#L9-L33), [main.m:78–95](../simulation/main.m#L78-L95)).

**Energy and reactance.** The element fields give energy per metre of the upper half,

$$
W'_{\mathrm{half}}=\frac12\sum_e \nu_e\lvert\mathbf B_e\rvert^2 S_e
$$

([fem/magnetic_energy.m:6–23](../simulation/fem/magnetic_energy.m#L6-L23), [main.m:101–102](../simulation/main.m#L101-L102)). With $A_{\mathrm{coil,mesh}}$ the meshed right winding area, $N$ the turns per coil and $f$ the frequency, the script computes the following quantities in order ([main.m:25–30](../simulation/main.m#L25-L30), [105–117](../simulation/main.m#L105-L117)).

1. Current per turn

   $$
   I=\frac{2J_0 A_{\mathrm{coil,mesh}}}{N}
   $$

2. Full transformer energy

   $$
   W=2W'_{\mathrm{half}}\ell
   $$

3. Stray inductance

   $$
   L_\sigma=\frac{2W}{I^2}
   $$

4. Stray reactance

   $$
   X_\sigma=2\pi f L_\sigma
   $$


## Execution order

Numbers refer to [main.m](../simulation/main.m). Energy uses the element fields directly. The plots use nodal values.

```mermaid
flowchart TD
    A["1–41 · Set paths, parameters and figure options"]
    B["47 · load_mesh"]
    C["49 · outer_boundary_nodes"]
    D["50 · dirichlet_nodes"]
    E["53–59 · new_figure + plot_geometry, then new_figure + plot_mesh + plot_nodes"]
    F["65 · assemble_system returns K and f"]
    G["66 · apply_dirichlet replaces constrained rows"]
    H["72 · Solve K Az = f by MATLAB left division"]
    I["78 · element_field returns BxE and ByE"]
    J["79 · nodal_average returns Bx, By and Babs"]
    K["83–86 · new_figure + field_plot(Az, msh) + plot_geometry"]
    L["89–95 · new_figure + field_plot_filled(Babs, msh) + plot_geometry + quiver"]
    M["102 · magnetic_energy returns W_half in J/m"]
    N["105–108 · domain_area for right winding, then current I"]
    O["111–117 · Scale energy to both halves and depth, derive L_sigma and X_sigma"]
    P["123–145 · fprintf assumptions and results"]
    A --> B --> C --> D --> E --> F --> G --> H
    H --> I --> J --> K --> L --> M --> N --> O --> P
```

## Simulation dependencies

Solid arrows show direct project calls. Dotted arrows connect inputs to their reader. All 19 functions are reachable from the entry script, so none carry the “(unused)” marker.

```mermaid
flowchart TD
    subgraph sg_root["simulation/"]
        main["main.m"]
    end
    subgraph sg_fem["fem/"]
        apply_dirichlet["apply_dirichlet"]
        assemble_system["assemble_system"]
        element_field["element_field"]
        magnetic_energy["magnetic_energy"]
        nodal_average["nodal_average"]
    end
    subgraph sg_meshUtils["meshUtils/"]
        corner_coords["corner_coords"]
        domain_area["domain_area"]
        node_indices["node_indices"]
        triangle_area["triangle_area"]
    end
    subgraph sg_plotting["plotting/"]
        field_plot["field_plot"]
        field_plot_filled["field_plot_filled"]
        line_plot["line_plot"]
        new_figure["new_figure"]
        plot_geometry["plot_geometry"]
        plot_mesh["plot_mesh"]
        plot_nodes["plot_nodes"]
    end
    subgraph sg_preprocessing["preprocessing/"]
        dirichlet_nodes["dirichlet_nodes"]
        load_mesh["load_mesh"]
        outer_boundary_nodes["outer_boundary_nodes"]
    end
    subgraph sg_mesh["mesh/"]
        data_bcs["bcs.txt"]
        data_domains["domains.txt"]
        data_elements["elements.txt"]
        data_nodes["nodes.txt"]
    end
    data_bcs -.-> load_mesh
    data_domains -.-> load_mesh
    data_elements -.-> load_mesh
    data_nodes -.-> load_mesh
    main --> apply_dirichlet
    main --> assemble_system
    main --> element_field
    main --> magnetic_energy
    main --> nodal_average
    main --> domain_area
    main --> field_plot
    main --> field_plot_filled
    main --> new_figure
    main --> plot_geometry
    main --> plot_mesh
    main --> plot_nodes
    main --> dirichlet_nodes
    main --> load_mesh
    main --> outer_boundary_nodes
    assemble_system --> corner_coords
    assemble_system --> triangle_area
    element_field --> corner_coords
    element_field --> node_indices
    element_field --> triangle_area
    magnetic_energy --> triangle_area
    nodal_average --> node_indices
    nodal_average --> triangle_area
    corner_coords --> node_indices
    domain_area --> triangle_area
    triangle_area --> corner_coords
    field_plot --> line_plot
    outer_boundary_nodes --> corner_coords
    outer_boundary_nodes --> node_indices
```

## Simulation file reference

Each signature comes from line 1 of its file. A dash indicates no return value or no direct project dependency. MATLAB built-ins are omitted.

| File | Inputs → outputs | Purpose | Called by | Calls |
|---|---|---|---|---|
| [main.m](../simulation/main.m) | `script` | Coordinate solve, plots and printed results | — | apply_dirichlet, assemble_system, element_field, magnetic_energy, nodal_average, domain_area, field_plot, field_plot_filled, new_figure, plot_geometry, plot_mesh, plot_nodes, dirichlet_nodes, load_mesh, outer_boundary_nodes |
| [fem/apply_dirichlet.m](../simulation/fem/apply_dirichlet.m) | `(K, f, isDirichlet, aDirichlet) → [K, f]` | Set constrained rows to identity and prescribe the RHS | main | — |
| [fem/assemble_system.m](../simulation/fem/assemble_system.m) | `(msh, par) → [K, f]` | Accumulate sparse reluctivity matrix and winding loads | main | corner_coords, triangle_area |
| [fem/element_field.m](../simulation/fem/element_field.m) | `(Az, msh) → [BxE, ByE]` | Compute $\left(\frac{\partial A_z}{\partial y},-\frac{\partial A_z}{\partial x}\right)$ per triangle | main | corner_coords, node_indices, triangle_area |
| [fem/magnetic_energy.m](../simulation/fem/magnetic_energy.m) | `(BxE, ByE, msh, par) → W_half` | Integrate half the reluctivity times squared flux density over the mesh | main | triangle_area |
| [fem/nodal_average.m](../simulation/fem/nodal_average.m) | `(BxE, ByE, msh) → [Bx, By, Babs]` | Area-average incident vectors before taking their magnitude | main | node_indices, triangle_area |
| [meshUtils/corner_coords.m](../simulation/meshUtils/corner_coords.m) | `(msh, ie) → [x1, y1, x2, y2, x3, y3]` | Fetch three coordinate pairs | assemble_system, element_field, triangle_area, outer_boundary_nodes | node_indices |
| [meshUtils/domain_area.m](../simulation/meshUtils/domain_area.m) | `(msh, dom) → A` | Sum triangle areas for one domain | main | triangle_area |
| [meshUtils/node_indices.m](../simulation/meshUtils/node_indices.m) | `(msh, ie) → [in1, in2, in3]` | Read a connectivity row | element_field, nodal_average, corner_coords, outer_boundary_nodes | — |
| [meshUtils/triangle_area.m](../simulation/meshUtils/triangle_area.m) | `(msh, ie) → Se` | Compute signed area and reject nonpositive values | assemble_system, element_field, magnetic_energy, nodal_average, domain_area | corner_coords |
| [plotting/field_plot.m](../simulation/plotting/field_plot.m) | `(F, msh) → —` | Interpolate contour segments | main | line_plot |
| [plotting/field_plot_filled.m](../simulation/plotting/field_plot_filled.m) | `(F, msh) → —` | Fill contour bands with polygons | main | — |
| [plotting/line_plot.m](../simulation/plotting/line_plot.m) | `(x1,y1,x2,y2,line_color,line_width) → —` | Draw one styled segment | field_plot | — |
| [plotting/new_figure.m](../simulation/plotting/new_figure.m) | `(msh, figPos) → fig` | Create equal-scale axes spanning the mesh | main | — |
| [plotting/plot_geometry.m](../simulation/plotting/plot_geometry.m) | `(msh) → —` | Draw all listed edges | main | — |
| [plotting/plot_mesh.m](../simulation/plotting/plot_mesh.m) | `(msh) → —` | Draw triangle outlines | main | — |
| [plotting/plot_nodes.m](../simulation/plotting/plot_nodes.m) | `(msh, mask) → —` | Mark selected nodes in red | main | — |
| [preprocessing/dirichlet_nodes.m](../simulation/preprocessing/dirichlet_nodes.m) | `(msh, isBoundary, bcTol) → isDirichlet` | Remove bottom-edge interior nodes from the boundary mask | main | — |
| [preprocessing/load_mesh.m](../simulation/preprocessing/load_mesh.m) | `(meshDir) → msh` | Read tables and derive counts and bounds | main | — |
| [preprocessing/outer_boundary_nodes.m](../simulation/preprocessing/outer_boundary_nodes.m) | `(msh, angleTol) → isBoundary` | Exclude edge endpoints with incident angles summing to $2\pi$ within tolerance | main | corner_coords, node_indices |

## Mesh tables

The files in simulation/mesh/ are headerless, whitespace-separated numeric tables. Examples use the first row of each file. The loader adds one only to node references, so file index 0 selects the first row of [nodes.txt](../simulation/mesh/nodes.txt) ([preprocessing/load_mesh.m:3–21](../simulation/preprocessing/load_mesh.m#L3-L21)).

| File | Rows | Columns in file order | Example | Interpretation |
|---|---:|---|---|---|
| [nodes.txt](../simulation/mesh/nodes.txt) | 1,352 | $x$, $y$ | `0 0.5` | Coordinates in metres, inferred from [docs/figure-variables.md:6–8](figure-variables.md#L6-L8) and [main.m:25–29](../simulation/main.m#L25-L29). Row order defines node IDs. |
| [elements.txt](../simulation/mesh/elements.txt) | 2,572 | n1, n2, n3 | `2 1 0` | Dimensionless zero-based triangle vertices. Counterclockwise order gives the required positive area ([meshUtils/triangle_area.m:4–8](../simulation/meshUtils/triangle_area.m#L4-L8)). |
| [domains.txt](../simulation/mesh/domains.txt) | 2,572 | domain ID | `1` | Dimensionless tag for the corresponding element row. 1 iron, 2 air, 3 left coil ($-J_0$), 4 right coil ($+J_0$) ([main.m:18–21](../simulation/main.m#L18-L21), [fem/assemble_system.m:8–24](../simulation/fem/assemble_system.m#L8-L24)). |
| [bcs.txt](../simulation/mesh/bcs.txt) | 276 | n1, n2 | `0 1` | Dimensionless zero-based edge endpoints. No prescribed values. Geometry uses every pair, while boundary detection filters endpoints by angle ([plotting/plot_geometry.m:6–10](../simulation/plotting/plot_geometry.m#L6-L10), [preprocessing/outer_boundary_nodes.m:22–40](../simulation/preprocessing/outer_boundary_nodes.m#L22-L40)). |

## From the TA reference code to simulation/

The course TAs provided `PMS_ex5_FEM_Electrostatic/` as a reference electrostatic FEM project. The team reworked and restructured it in `simulation/` for the 2-D magnetostatic transformer problem. The reference folder remains solely for provenance and plays no part in the simulation. Below, TA paths are relative to the reference folder and new paths to `simulation/`.

### At a glance

- **Split:** def_bcs → dirichlet_nodes + apply_dirichlet · electric_field → element_field + nodal_average + magnetic_energy · fem2d_electrostatic → main + new_figure · int_cont_es / boundary_nodes / electric_field geometry → meshUtils/{node_indices, corner_coords, triangle_area}
- **Merged:** asm_matrix_es + int_cont_es → assemble_system · load_data + find_boundaries → load_mesh · set_figure_1 + driver figure() calls → new_figure · find_min_max → field_plot / field_plot_filled (inlined)
- **Script → function (renamed/rewritten):** boundary_nodes → outer_boundary_nodes · geometry_plot → plot_geometry · mesh_plot → plot_mesh · bcs_plot → plot_nodes · field_plot · field_plot_filled
- **Kept unchanged:** line_plot (apart from CRLF line endings)
- **New:** domain_area
- **Dropped:** [test_1.m](../PMS_ex5_FEM_Electrostatic/test_1.m) (PDE Tool model) · [FilesGen.exe](../PMS_ex5_FEM_Electrostatic/FilesGen.exe) · [Model_2.mph](../PMS_ex5_FEM_Electrostatic/Model_2.mph) · [mesh1.mphtxt](../PMS_ex5_FEM_Electrostatic/mesh1.mphtxt) · TA mesh text files → transformer mesh in simulation/mesh/ · solver switch (diagonally preconditioned GMRES, colamd renumbering, spy plots) → `K \ f` · capacitance calculation

### Physics changes

- **Unknown and material law.** The TA solver computes scalar voltage $V$ using relative permittivity in the stiffness matrix and recovers $\mathbf E=-\nabla V$ (TA [fem2d_electrostatic.m:10–15](../PMS_ex5_FEM_Electrostatic/fem2d_electrostatic.m#L10-L15), [48–59](../PMS_ex5_FEM_Electrostatic/fem2d_electrostatic.m#L48-L59), [int_cont_es.m:22–44](../PMS_ex5_FEM_Electrostatic/int_cont_es.m#L22-L44), [electric_field.m:42–46](../PMS_ex5_FEM_Electrostatic/electric_field.m#L42-L46)). The transformer solver uses domain reluctivity $\nu=1/(\mu_0\mu_r)$, solves for $A_z$ and recovers $\mathbf B=\left(\frac{\partial A_z}{\partial y},-\frac{\partial A_z}{\partial x}\right)$ ([main.m:12–21](../simulation/main.m#L12-L21), [65–78](../simulation/main.m#L65-L78), [fem/assemble_system.m:11–46](../simulation/fem/assemble_system.m#L11-L46), [fem/element_field.m:18–23](../simulation/fem/element_field.m#L18-L23)).
- **Excitation and boundaries.** The TA assembly starts with zero load and adds no volume charge. Electrode and ground rows prescribe $+0.5$, $-0.5$ and $0\,\mathrm V$ (TA [asm_matrix_es.m:3–21](../PMS_ex5_FEM_Electrostatic/asm_matrix_es.m#L3-L21), [fem2d_electrostatic.m:13–15](../PMS_ex5_FEM_Electrostatic/fem2d_electrostatic.m#L13-L15), [def_bcs.m:5–23](../PMS_ex5_FEM_Electrostatic/def_bcs.m#L5-L23)). The windings now contribute opposite current densities through $\frac{J_{z,e}S_e}{3}$ per vertex. The sides and top fix $A_z$ to zero, leaving the bottom interior under the natural homogeneous Neumann condition ([fem/assemble_system.m:11–25](../simulation/fem/assemble_system.m#L11-L25), [51–61](../simulation/fem/assemble_system.m#L51-L61), [main.m:33–36](../simulation/main.m#L33-L36), [preprocessing/dirichlet_nodes.m:4–11](../simulation/preprocessing/dirichlet_nodes.m#L4-L11), [fem/apply_dirichlet.m:5–13](../simulation/fem/apply_dirichlet.m#L5-L13)).
- **Energy and output.** The TA script converts electric energy per metre to capacitance per metre using $C=\frac{2W'_{\mathrm{electric}}}{U^2}$ (TA [electric_field.m:40–46](../PMS_ex5_FEM_Electrostatic/electric_field.m#L40-L46), [fem2d_electrostatic.m:92–93](../PMS_ex5_FEM_Electrostatic/fem2d_electrostatic.m#L92-L93)). Magnetic energy now uses element flux density and reluctivity. The driver scales the half model to full depth and both halves, then computes $L_\sigma=\frac{2W}{I^2}$ and $X_\sigma=2\pi f L_\sigma$ ([fem/magnetic_energy.m:9–21](../simulation/fem/magnetic_energy.m#L9-L21), [main.m:102–117](../simulation/main.m#L102-L117)).

### Structural changes

Arrows trace responsibilities across versions. Each TA tag describes the primary change. Arrows to meshUtils group the shared geometry helpers. Only int_cont_es and electric_field computed triangle area (TA [int_cont_es.m:17](../PMS_ex5_FEM_Electrostatic/int_cont_es.m#L17), [electric_field.m:40](../PMS_ex5_FEM_Electrostatic/electric_field.m#L40), [boundary_nodes.m:7–31](../PMS_ex5_FEM_Electrostatic/boundary_nodes.m#L7-L31)).

```mermaid
flowchart LR
    subgraph sg_ta["TA reference"]
        ta_fem2d_electrostatic["fem2d_electrostatic.m · SPLIT"]
        ta_load_data["load_data.m · MERGED"]
        ta_find_boundaries["find_boundaries.m · MERGED"]
        ta_boundary_nodes["boundary_nodes.m · REWRITTEN"]
        ta_def_bcs["def_bcs.m · SPLIT"]
        ta_asm_matrix_es["asm_matrix_es.m · MERGED"]
        ta_int_cont_es["int_cont_es.m · MERGED"]
        ta_electric_field["electric_field.m · SPLIT"]
        ta_set_figure_1["set_figure_1.m · MERGED"]
        ta_find_min_max["find_min_max.m · MERGED (inlined)"]
        ta_field_plot["field_plot.m · REWRITTEN"]
        ta_field_plot_filled["field_plot_filled.m · REWRITTEN"]
        ta_geometry_plot["geometry_plot.m · REWRITTEN"]
        ta_mesh_plot["mesh_plot.m · REWRITTEN"]
        ta_bcs_plot["bcs_plot.m · REWRITTEN"]
        ta_line_plot["line_plot.m · KEPT"]
        ta_test_1["test_1.m · DROPPED"]
        ta_model["Model_2.mph · DROPPED"]
        ta_mesh["mesh1.mphtxt · DROPPED"]
        ta_exe["FilesGen.exe · DROPPED"]
    end
    subgraph sg_sim["simulation/"]
            sim_main["main.m"]
        subgraph sg_new_preprocessing["preprocessing/"]
            sim_dirichlet_nodes["dirichlet_nodes.m"]
            sim_load_mesh["load_mesh.m"]
            sim_outer_boundary_nodes["outer_boundary_nodes.m"]
        end
        subgraph sg_new_meshUtils["meshUtils/"]
            sim_corner_coords["corner_coords.m"]
            sim_domain_area["domain_area.m · NEW"]
            sim_node_indices["node_indices.m"]
            sim_triangle_area["triangle_area.m"]
        end
        subgraph sg_new_fem["fem/"]
            sim_apply_dirichlet["apply_dirichlet.m"]
            sim_assemble_system["assemble_system.m"]
            sim_element_field["element_field.m"]
            sim_magnetic_energy["magnetic_energy.m"]
            sim_nodal_average["nodal_average.m"]
        end
        subgraph sg_new_plotting["plotting/"]
            sim_field_plot["field_plot.m"]
            sim_field_plot_filled["field_plot_filled.m"]
            sim_line_plot["line_plot.m"]
            sim_new_figure["new_figure.m"]
            sim_plot_geometry["plot_geometry.m"]
            sim_plot_mesh["plot_mesh.m"]
            sim_plot_nodes["plot_nodes.m"]
        end
        subgraph sg_new_mesh["mesh/"]
            sim_inputs["nodes.txt, elements.txt, domains.txt, bcs.txt"]
        end
    end
    ta_fem2d_electrostatic --> sim_main
    ta_fem2d_electrostatic --> sim_new_figure
    ta_load_data --> sim_load_mesh
    ta_load_data --> sim_outer_boundary_nodes
    ta_find_boundaries --> sim_load_mesh
    ta_boundary_nodes --> sim_outer_boundary_nodes
    ta_boundary_nodes --> sg_new_meshUtils
    ta_def_bcs --> sim_dirichlet_nodes
    ta_def_bcs --> sim_apply_dirichlet
    ta_asm_matrix_es --> sim_assemble_system
    ta_int_cont_es --> sim_assemble_system
    ta_int_cont_es --> sg_new_meshUtils
    ta_electric_field --> sim_element_field
    ta_electric_field --> sim_nodal_average
    ta_electric_field --> sim_magnetic_energy
    ta_electric_field --> sg_new_meshUtils
    ta_set_figure_1 --> sim_new_figure
    ta_find_min_max --> sim_field_plot
    ta_find_min_max --> sim_field_plot_filled
    ta_field_plot --> sim_field_plot
    ta_field_plot_filled --> sim_field_plot_filled
    ta_geometry_plot --> sim_plot_geometry
    ta_mesh_plot --> sim_plot_mesh
    ta_bcs_plot --> sim_plot_nodes
    ta_line_plot --> sim_line_plot
```

The new [domain_area.m](../simulation/meshUtils/domain_area.m) sums the right winding’s triangle areas for the current calculation ([meshUtils/domain_area.m:4–10](../simulation/meshUtils/domain_area.m#L4-L10), [main.m:105–108](../simulation/main.m#L105-L108)). The mesh files are shown for context.

| TA file | Change type | New file(s) | What changed and why |
|---|---|---|---|
| [fem2d_electrostatic.m:6–23](../PMS_ex5_FEM_Electrostatic/fem2d_electrostatic.m#L6-L23), [36–75](../PMS_ex5_FEM_Electrostatic/fem2d_electrostatic.m#L36-L75), [81–103](../PMS_ex5_FEM_Electrostatic/fem2d_electrostatic.m#L81-L103) | split, rewritten | [main.m:47–117](../simulation/main.m#L47-L117), [plotting/new_figure.m:8–12](../simulation/plotting/new_figure.m#L8-L12) | The driver drops the solver/renumb flags, diagonally preconditioned GMRES, colamd renumbering and spy plots in favor of `Az = K \ f` ([main.m:72](../simulation/main.m#L72)). It delegates figure creation and replaces capacitance with $L_\sigma$ and $X_\sigma$ ([main.m:114–117](../simulation/main.m#L114-L117), [142–143](../simulation/main.m#L142-L143)). |
| [load_data.m:5–34](../PMS_ex5_FEM_Electrostatic/load_data.m#L5-L34) | split, merged | [preprocessing/load_mesh.m:3–21](../simulation/preprocessing/load_mesh.m#L3-L21), [preprocessing/outer_boundary_nodes.m:22–38](../simulation/preprocessing/outer_boundary_nodes.m#L22-L38) | Reading and indexing stay together. Endpoint marking moves beside interface filtering. |
| [find_boundaries.m:3–20](../PMS_ex5_FEM_Electrostatic/find_boundaries.m#L3-L20) | merged | [preprocessing/load_mesh.m:18–21](../simulation/preprocessing/load_mesh.m#L18-L21) | Coordinate extrema become mesh fields computed with min and max. |
| [boundary_nodes.m:7–48](../PMS_ex5_FEM_Electrostatic/boundary_nodes.m#L7-L48) | split, renamed | [preprocessing/outer_boundary_nodes.m:5–38](../simulation/preprocessing/outer_boundary_nodes.m#L5-L38), [meshUtils/node_indices.m:4–6](../simulation/meshUtils/node_indices.m#L4-L6), [meshUtils/corner_coords.m:4–11](../simulation/meshUtils/corner_coords.m#L4-L11) | The angle test remains. Shared helpers supply connectivity and positions. |
| [def_bcs.m:3–23](../PMS_ex5_FEM_Electrostatic/def_bcs.m#L3-L23) | split, rewritten | [preprocessing/dirichlet_nodes.m:4–11](../simulation/preprocessing/dirichlet_nodes.m#L4-L11), [fem/apply_dirichlet.m:5–13](../simulation/fem/apply_dirichlet.m#L5-L13) | Separate transformer edge selection from row replacement so the latter needs only a mask and value. |
| [asm_matrix_es.m:3–21](../PMS_ex5_FEM_Electrostatic/asm_matrix_es.m#L3-L21) | merged, rewritten | [fem/assemble_system.m:5–61](../simulation/fem/assemble_system.m#L5-L61) | Accumulate both the stiffness matrix and winding load in the element loop. |
| [int_cont_es.m:5–44](../PMS_ex5_FEM_Electrostatic/int_cont_es.m#L5-L44) | split, merged | [fem/assemble_system.m:11–51](../simulation/fem/assemble_system.m#L11-L51), [meshUtils/node_indices.m:4–6](../simulation/meshUtils/node_indices.m#L4-L6), [meshUtils/corner_coords.m:4–11](../simulation/meshUtils/corner_coords.m#L4-L11), [meshUtils/triangle_area.m:4–8](../simulation/meshUtils/triangle_area.m#L4-L8) | The local matrix joins assembly. Shared geometry routines supply its vertices and signed area. |
| [electric_field.m:18–66](../PMS_ex5_FEM_Electrostatic/electric_field.m#L18-L66) | split, rewritten | [fem/element_field.m:7–25](../simulation/fem/element_field.m#L7-L25), [fem/nodal_average.m:9–33](../simulation/fem/nodal_average.m#L9-L33), [fem/magnetic_energy.m:6–23](../simulation/fem/magnetic_energy.m#L6-L23), [meshUtils/node_indices.m:4–6](../simulation/meshUtils/node_indices.m#L4-L6), [meshUtils/corner_coords.m:4–11](../simulation/meshUtils/corner_coords.m#L4-L11), [meshUtils/triangle_area.m:4–8](../simulation/meshUtils/triangle_area.m#L4-L8) | Separate field recovery, display averaging and energy integration. All use the same triangle geometry. |
| [set_figure_1.m:7–10](../PMS_ex5_FEM_Electrostatic/set_figure_1.m#L7-L10) | merged, renamed | [plotting/new_figure.m:8–12](../simulation/plotting/new_figure.m#L8-L12) | Combine axis setup with figure creation from the driver. |
| [find_min_max.m:1–12](../PMS_ex5_FEM_Electrostatic/find_min_max.m#L1-L12) | dropped, split, merged | [plotting/field_plot.m:10–11](../simulation/plotting/field_plot.m#L10-L11), [plotting/field_plot_filled.m:10–11](../simulation/plotting/field_plot_filled.m#L10-L11) | The separate scan disappears. Each plot computes its own range. |
| [field_plot.m:21–91](../PMS_ex5_FEM_Electrostatic/field_plot.m#L21-L91), [109](../PMS_ex5_FEM_Electrostatic/field_plot.m#L109) | rewritten | [plotting/field_plot.m:1–11](../simulation/plotting/field_plot.m#L1-L11), [33–105](../simulation/plotting/field_plot.m#L33-L105), [123–124](../simulation/plotting/field_plot.m#L123-L124) | Preserve contour interpolation while accepting a scalar field and mesh and setting the color axis from the data. |
| [field_plot_filled.m:29–115](../PMS_ex5_FEM_Electrostatic/field_plot_filled.m#L29-L115) | rewritten | [plotting/field_plot_filled.m:1–11](../simulation/plotting/field_plot_filled.m#L1-L11), [43–125](../simulation/plotting/field_plot_filled.m#L43-L125) | Keep polygon fills and pass the field explicitly so the driver can supply flux magnitude. |
| [geometry_plot.m:3–9](../PMS_ex5_FEM_Electrostatic/geometry_plot.m#L3-L9) | renamed, rewritten | [plotting/plot_geometry.m:6–10](../simulation/plotting/plot_geometry.m#L6-L10) | Draw all edge pairs with one plot call. |
| [mesh_plot.m:3–11](../PMS_ex5_FEM_Electrostatic/mesh_plot.m#L3-L11) | renamed, rewritten | [plotting/plot_mesh.m:6–7](../simulation/plotting/plot_mesh.m#L6-L7) | Use triangle faces in a patch instead of three segment calls per triangle. |
| [bcs_plot.m:1–8](../PMS_ex5_FEM_Electrostatic/bcs_plot.m#L1-L8) | renamed, rewritten | [plotting/plot_nodes.m:1–8](../simulation/plotting/plot_nodes.m#L1-L8) | A logical mask selects the nodes to mark in one call. |
| [line_plot.m:1–6](../PMS_ex5_FEM_Electrostatic/line_plot.m#L1-L6) | kept | [plotting/line_plot.m:1–6](../simulation/plotting/line_plot.m#L1-L6) | The styled segment function is unchanged apart from line endings. |
| [test_1.m:8–36](../PMS_ex5_FEM_Electrostatic/test_1.m#L8-L36), [62–67](../PMS_ex5_FEM_Electrostatic/test_1.m#L62-L67) | dropped | — | The separate PDE Tool model has no successor. The driver loads an existing mesh ([main.m:47](../simulation/main.m#L47)). |