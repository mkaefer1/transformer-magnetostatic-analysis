% 2D BEM electrostatic analysis
% Direct formulation with electric charge

% Load ASCII data: mesh, boundary nodes, domains (COMSOL is used as a mesh
% generator)

load_data_simple;

global xi yi x1 y1 x2 y2 nxi nyi

% Parameters definition
% *****************************************************************************************
Nmat=2;                             % Number of different materials
U=1;                                % Voltage between the electrodes
eps0=8.85e-12;                      % Diel. permittivity of vacuum
mu0=4*pi*1e-7;                      % Mag. permeability of vacuum
eps1=1.;                            % Permittivity of air
eps2=4.;                            % Permittivity of epoxi     
sig1=0.;                            % Conductivity of the air (S/m)
sig2=0.;                            % Conductivity of the air (S/m)     
mu1=1.;                             % Permeability of the air
mu2=1.;                             % Permeability of the air     
solver=2;                           % 1 - direct matrix solver; 2 - GMRES iterative solver
Px1=100;Px2=600;Py1=100;Py2=620;    % Size of figures
% *****************************************************************************************

[x_min_bc,y_min_bc,y_max_bc,x_max_bc]=find_boundaries(Nn,x_no,y_no);

% Initial domain mesh (generated in Comsol)
if 1
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
geometry_plot;
mesh_plot;
title('Domain mesh','FontSize',14);
end

boundary_elements_p; % Generatig boundary mesh for the domain mesh

% Geometry of the problem
if 1
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
geometry_plot;
end

% return;

% Boundary mesh and normal vectors
if 1
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
plot_boundary_elements;
quiver(be_centres_x,be_centres_y,be_nx,be_ny,1.0,'k');
title('Boundary mesh and n-Vectors','FontSize',14);
end

bem_2d_es_matrix_assembly;

if 1
% Original Matrix and Residual
Ao=K;R1=norm(abs(b));
fprintf('\n');
fprintf('Residual1 = %14.6e\n',R1);
fprintf('Number of Unknkwns %i\n',Nbe);
end

% Visualisation of the obtained matrix
if 1
    fig1=figure('Position',[100 100 700 720],'Color',[1 1 1]);
    ax1=axes('Parent',fig1,'YDir','reverse');
    contourf(log(abs(K)));
    title('System Matrix','FontSize',14);
    colorbar;
    axis equal;
    set(ax1,'YDir','reverse');
    grid on;
end

% return;

switch solver
            % ***************************
    case 1  % direct sparse matrix solver
            % ***************************
        
            V=K\b; % Direct solution
            
            % **********************
    case 2  % GMRES iterative solver
            % **********************
        if 1 % Diagonal Preconditioner
            M1=sparse(Nbe,Nbe);
            M=diag(K);
            for p=1:Nbe
                M1(p,p)=M(p); 
            end
            
            [V,flag,relres,iter,resvec]=gmres(K,b,[],1e-7,Nbe,M1);
            figure('Color',[1,1,1]);
            semilogy(0:iter(2),resvec/norm(b),'-o');
            xlabel('Iteration Number');
            ylabel('Relative Residual');
        end
        
end

% Solution of the overdetermined system by using QR-factorisation

% return;

Charge=V;
fprintf('Norm(Charge Vector) %14.6e\n',norm(Charge));

R2=norm(abs(Ao*V-b));
fprintf('Residual2 = %14.6e\n',R2);
fprintf('Relative Residual %14.6e\n',R2/R1);

% Charge visualisation
if 1
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
% geometry_plot;
% mesh_plot;
plot_boundary_elements;

Charge_x=zeros(1,Nbe);
Charge_y=zeros(1,Nbe);

for i=1:Nbe
    Charge_x(i)=Charge(i)*be_nx(i);
    Charge_y(i)=Charge(i)*be_ny(i);
end

quiver(be_centres_x,be_centres_y,Charge_x,Charge_y,1.0,'k');
title('Charge densities','FontSize',14);

end

% return;

% clear V;

bem_electric_potential;

% return;

% post_submesh;

if 1
clear V;    
V=Potential;
% Visualization of the electric potential
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);

set_figure_1;
find_min_max;
% field_plot;
% plot_boundary_elements;
field_plot_filled;
geometry_plot;
title('Electric Potential (V)','FontSize',14);

end

if 1
clear V;    
V=Potential;
% Visualization of the electric potential
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);

set_figure_1;
find_min_max;
field_plot;
plot_boundary_elements;
% field_plot_filled;
geometry_plot;
title('Electric Potential (V)','FontSize',14);

end

% return;

fem_electric_field;

if 1

clear V;    
V=E_field_n;
% Visualization of the magnetic field
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
find_min_max;
% max_field=0.000001;
% min_field=0.;
field_plot_filled;
geometry_plot;
quiver(x_no,y_no,E_field_x',E_field_y',0.5,'k');
title('Electric Field (V/m)','FontSize',14);

end

return;

