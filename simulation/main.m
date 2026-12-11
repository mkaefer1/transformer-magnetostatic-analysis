% Make the subfolders available and run relative to this file's folder
rootDir = fileparts(mfilename('fullpath'));          % folder that contains main.m
addpath(fullfile(rootDir, 'preprocessing'), fullfile(rootDir, 'fem'), fullfile(rootDir, 'plotting'));
cd(rootDir);                                         % so load_data finds mesh/*.txt

load_data;

% ====================================================================================================
% Parameters
% ====================================================================================================

mueAir=1.;             % Permeability of air
mueCopper=1.;          % Permeability of copper
mueIron=1000.;         % Permeability of iron
mueVacuum=4*pi*1e-7;   % Permeability of vacuum mu_0 in H/m (how easily mag flux forms in vacuum)

% Excitation and transformer data
% ASSUMED values: not given in the project description
J0=1e6;             % Current density magnitude in the coils (A/m^2): domain 3 -> -J0, domain 4 -> +J0
                    % Mesh = upper half only: full coil area is 2x the meshed one (0.08 x 0.68 m),
                    % so the current per coil is N*I = J0 * 2 * A_coil,mesh (not J0 * A_coil,mesh)
nTurns=1;           % Number of turns N per coil (N=1 gives the inductance per turn^2; L scales with N^2)
depth=1.;           % Depth of the transformer in z / mean turn length (m); 1 m gives results per metre
freq=50.;           % Grid frequency (Hz), used for the stray reactance X = 2*pi*f*L

aDirichlet=0.;      % A_z on the Dirichlet boundary (x=0, x=0.8, y=1.0) in Wb/m
                    % Neumann boundary (y=0.5): dA_z/dn=0 is natural, no value needed
bcTol=1e-6;         % Tolerance (m) for matching node coordinates to boundary lines

% Figure window placement (pixels), used as figure('Position',[Px1 Py1 Px2 Py2])
Px1=100;            % Left edge of the window
Py1=100;            % Bottom edge of the window
Px2=600;            % Window width
Py2=620;            % Window height

% ====================================================================================================
% Boundary Processing
% ====================================================================================================

[x_min_bc,y_min_bc,y_max_bc,x_max_bc]=find_boundaries(Nn,x_no,y_no);
boundary_nodes; % This function excludes the nodes between two different materials from the set of boundary nodes

% Remove dirichlet boundary condition (make it into Neumann) on the bottom edge
for i=1:Nn
    if abs(y_no(i) - y_min_bc) < bcTol && abs(x_no(i) - x_min_bc) > bcTol && abs(x_no(i) - x_max_bc) > bcTol
        st_no(i) = 0;
    end
end

figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
geometry_plot;

figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
mesh_plot;
bcs_plot;
axis on;

% ====================================================================================================
% Matrix assembly and Dirichlet boundary conditions
% ====================================================================================================

asm_matrix_es; % Matrix assembly
def_bcs; % fix dirichlet boundary conditions in matrix

% ====================================================================================================
% Solve
% ====================================================================================================

a = A \ b;    % sparse direct solver: A_z at every node (Wb/m), column vector of length Nn

% ====================================================================================================
% Field distribution
% ====================================================================================================

magnetic_field;   % B per triangle, averaged to nodes (Bx, By, Babs) and energy of the half model

% Magnetic vector potential: contour lines of A_z are the magnetic field lines
% (equal flux between neighbouring lines -> dense lines = strong field)
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
field_plot(a, el_no, x_no, y_no);
geometry_plot;
title('Magnetic vector potential A_z (Wb/m)','FontSize',14);

% Magnetic flux density: |B| as filled colour bands, direction as arrows
quiverStep=2;     % draw an arrow at every quiverStep-th node only (all nodes is too crowded)
quiverScale=1;  % arrow length scale factor for quiver
idx=1:quiverStep:Nn;

figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
field_plot_filled(Babs, el_no, x_no, y_no);
geometry_plot;
quiver(x_no(idx),y_no(idx),Bx(idx),By(idx),quiverScale,'k');
title('Magnetic flux density |B| (T)','FontSize',14);

% ====================================================================================================
% Magnetic energy and inductance
% ====================================================================================================

coil_area = 0.;
for i=1:Ne
    if (el_mat(i) == 4)
        in1=el_no(i,1);
        in2=el_no(i,2);
        in3=el_no(i,3);

        x1=x_no(in1);
        x2=x_no(in2);
        x3=x_no(in3);

        y1=y_no(in1);
        y2=y_no(in2);
        y3=y_no(in3);

        Se=((x2-x1)*(y3-y1)-(x3-x1)*(y2-y1))/2.;
        coil_area = coil_area + Se;
    end
end

% current through one winding
I = (J0 * coil_area * 2) / nTurns;

% energy of the full transformer: both halves (x2) times the depth in z
W = 2 * Energy * depth;

% stray inductance: W = 1/2 * L * I^2
L_sigma = (2 * W) / (I * I);

% stray impedance (reactive part only; the winding resistance is not part of a magnetostatic model)
X_sigma = 2 * pi * freq * L_sigma;

% ====================================================================================================
% Results
% ====================================================================================================

fprintf('\n===== Results =====\n');
fprintf('Assumptions: J0 = %.3e A/m^2, N = %d, depth = %g m, f = %g Hz\n', J0, nTurns, depth, freq);
fprintf('Coil area (mesh, half model)    A_coil  = %.4e m^2\n', coil_area);
fprintf('Current per turn                I       = %.4e A\n', I);
fprintf('Energy, half model per metre    W''_half = %.4e J/m\n', Energy);
fprintf('  check: 0.5*a''*b               = %.4e J/m (must match W''_half)\n', 0.5*(a'*b));
fprintf('Energy, full transformer        W       = %.4e J\n', W);
fprintf('Stray inductance                L_sigma = %.4e H\n', L_sigma);
fprintf('Stray reactance                 X_sigma = %.4e Ohm\n', X_sigma);
fprintf('Max. flux density (nodes)       |B|max  = %.4f T\n', max(Babs));
