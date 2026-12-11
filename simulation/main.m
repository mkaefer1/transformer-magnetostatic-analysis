clear;
clc;

rootDir = fileparts(mfilename('fullpath'));
addpath(fullfile(rootDir, 'preprocessing'), fullfile(rootDir, 'meshUtils'), fullfile(rootDir, 'fem'), fullfile(rootDir, 'plotting'));

% ====================================================================================================
% Parameters
% ====================================================================================================

% Materials
par.muAir    = 1.;           % Relative permeability of air
par.muCopper = 1.;           % Relative permeability of copper
par.muIron   = 1000.;        % Relative permeability of iron
par.mu0      = 4*pi*1e-7;    % Permeability of vacuum mu_0 in H/m (how easily mag flux forms in vacuum)

% Domain numbers in domains.txt (labels assigned by COMSOL, identified from the mesh coordinates)
par.domIron  = 1;            % iron core
par.domAir   = 2;            % air in the core window
par.domCoilL = 3;            % left coil, current into the screen  -> J_z = -J0
par.domCoilR = 4;            % right coil, current out of the screen -> J_z = +J0

% Excitation and transformer data
% ASSUMED values: not given in the project description
par.J0     = 1e6;   % Current density magnitude in the coils (A/m^2)
                    % Mesh = upper half only: full coil area is 2x the meshed one (0.08 x 0.68 m),
                    % so the current per coil is N*I = J0 * 2 * A_coil,mesh (not J0 * A_coil,mesh)
par.nTurns = 1;     % Number of turns N per coil (N=1 gives the inductance per turn^2; L scales with N^2)
par.depth  = 1.;    % Depth of the transformer in z / mean turn length (m); 1 m gives results per metre
par.freq   = 50.;   % Grid frequency (Hz), used for the stray reactance X = 2*pi*f*L

% Boundary conditions
par.aDirichlet = 0.;    % A_z on the Dirichlet boundary (x=0, x=0.8, y=1.0) in Wb/m
                        % Neumann boundary (y=0.5): dA_z/dn=0 is natural, no value needed
par.bcTol    = 1e-6;    % Tolerance (m) for matching node coordinates to boundary lines
par.angleTol = 1e-8;    % Tolerance (rad) for the 2*pi angle sum of interior nodes

% Plotting
figPos      = [100 100 600 620];   % Figure window [left bottom width height] in pixels
quiverStep  = 2;                   % Draw an arrow at every quiverStep-th node only (all nodes is too crowded)
quiverScale = 1;                   % Arrow length scale factor for quiver

% ====================================================================================================
% Mesh and boundary processing
% ====================================================================================================

msh = load_mesh(fullfile(rootDir, 'mesh'));

isBoundary  = outer_boundary_nodes(msh, par.angleTol);       % outer edge, interfaces excluded
isDirichlet = dirichlet_nodes(msh, isBoundary, par.bcTol);   % without the bottom (Neumann) edge

% Check plots: geometry, and mesh with the Dirichlet nodes
new_figure(msh, figPos);
plot_geometry(msh);

new_figure(msh, figPos);
plot_mesh(msh);
plot_nodes(msh, isDirichlet);
axis on;

% ====================================================================================================
% Matrix assembly and Dirichlet boundary conditions
% ====================================================================================================

[K, f]     = assemble_system(msh, par);
[K, f]     = apply_dirichlet(K, f, isDirichlet, par.aDirichlet);

% ====================================================================================================
% Solve
% ====================================================================================================

Az = K \ f;    % sparse direct solver: A_z at every node (Wb/m), column vector of length Nn

% ====================================================================================================
% Field distribution
% ====================================================================================================

[BxE, ByE]      = element_field(Az, msh);          % B per triangle (exact for linear elements)
[Bx, By, Babs]  = nodal_average(BxE, ByE, msh);    % B at the nodes (for plotting)

% Magnetic vector potential: contour lines of A_z are the magnetic field lines
% (equal flux between neighbouring lines -> dense lines = strong field)
new_figure(msh, figPos);
field_plot(Az, msh);
plot_geometry(msh);
title('Magnetic vector potential A_z (Wb/m)','FontSize',14);

% Magnetic flux density: |B| as filled colour bands, direction as arrows
idx = 1:quiverStep:msh.Nn;

new_figure(msh, figPos);
field_plot_filled(Babs, msh);
plot_geometry(msh);
quiver(msh.x(idx), msh.y(idx), Bx(idx), By(idx), quiverScale, 'k');
title('Magnetic flux density |B| (T)','FontSize',14);

% ====================================================================================================
% Magnetic energy and inductance
% ====================================================================================================

% energy of the meshed half model per metre depth (J/m)
W_half = magnetic_energy(BxE, ByE, msh, par);

% area of one coil in the mesh (half model)
coilArea = domain_area(msh, par.domCoilR);

% current through one winding
I = (par.J0 * coilArea * 2) / par.nTurns;

% energy of the full transformer: both halves (x2) times the depth in z
W = 2 * W_half * par.depth;

% stray inductance: W = 1/2 * L * I^2
L_sigma = (2 * W) / (I * I);

% stray impedance (reactive part only; the winding resistance is not part of a magnetostatic model)
X_sigma = 2 * pi * par.freq * L_sigma;

% ====================================================================================================
% Results
% ====================================================================================================

fprintf('Assumptions:\n\n');
fprintf('-------------------------------------------------------------\n');
fprintf('Property                      | Symbol   | Value             \n');
fprintf('-------------------------------------------------------------\n');
fprintf('Current density in the coils  | J0       | %.3e A/m^2\n', par.J0);
fprintf('Turns per coil                | N        | %d\n', par.nTurns);
fprintf('Depth in z                    | depth    | %g m\n', par.depth);
fprintf('Grid frequency                | f        | %g Hz\n', par.freq);
fprintf('-------------------------------------------------------------\n');
fprintf('\n');
fprintf('Results:\n\n');
fprintf('-------------------------------------------------------------\n');
fprintf('Property                      | Symbol   | Value             \n');
fprintf('-------------------------------------------------------------\n');
fprintf('Dirichlet nodes               |          | %d of %d\n', sum(isDirichlet), msh.Nn);
fprintf('Coil area (mesh, half model)  | A_coil   | %.4e m^2\n', coilArea);
fprintf('Current per turn              | I        | %.4e A\n', I);
fprintf('Energy, half model per metre  | W''_half  | %.4e J/m\n', W_half);
fprintf('Energy, full transformer      | W        | %.4e J\n', W);
fprintf('Stray inductance              | L_sigma  | %.4e H\n', L_sigma);
fprintf('Stray reactance               | X_sigma  | %.4e Ohm\n', X_sigma);
fprintf('Max. flux density (nodes)     | |B|max   | %.4f T\n', max(Babs));
fprintf('-------------------------------------------------------------\n');
