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


