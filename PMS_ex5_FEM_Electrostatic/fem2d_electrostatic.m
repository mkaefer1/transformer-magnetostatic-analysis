% % 2D FEM electrostatic analysis of a microstrip line 

% Load ASCII data: mesh, boundary nodes, domains (COMSOL is used as a mesh
% generator)

load_data;

% Parameters definition
% *****************************************************************************************
eps1=1.;                            % Permittivity of the surrounding air
eps2=4.;                            % Permittivity of the epoxy insulator     
eps0=8.85e-12;                      % Diel. permittivity of vacuum
V1=0.5;                             % Potential of the boundary dOmega1
V3=-0.5;                            % Potential of the boundary dOmega3
V4=0.;                              % Potential of the boundary dOmega4
solver=1;                           % 1 - sparse matrix solver; 2 - GMRES iterative solver
renumb=2;                           % Only for sparse solver: 1 - no renumbering, 2 - with renumbering
Px1=100;Px2=600;Py1=100;Py2=620;    % Size of figures
% *****************************************************************************************

[x_min_bc,y_min_bc,y_max_bc,x_max_bc]=find_boundaries(Nn,x_no,y_no);

boundary_nodes;             % This function excludes the nodes between two different materials from the set of boundary nodes

% figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
% set_figure_1;
% geometry_plot;
% 
% figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
% set_figure_1;
% mesh_plot;
% bcs_plot;
% axis on;


asm_matrix_es;  % Matrix assembly

def_bcs;        % Definition of the PEC boundary conditions

switch solver
            % ***************************
    case 1  % direct sparse matrix solver
            % ***************************
        if renumb==1
            figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
            subplot(1,1,1),spy(A,3),title('Sparse matrix (before solution)'); % Matrix visulization (before renumbering)
            
            V = A  \ b; % Direct solution
            figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
            subplot(1,1,1),spy(lu(A),3),title('Sparse matrix (after solution)'); % Matrix visulization (before renumbering)
        else
            spparms('autoamd',0);
            permut=colamd(A); % Matrix reordering (bandwidth reduction)

            figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
            subplot(1,2,1),spy(A(permut,permut),3),title('Reordered sparse matrix (before solution)'); % Matrix visualization after renumbering)
        
            Vp = A (permut,permut) \ b(permut); % Direct solution
            V(permut)=Vp; % Mapping to the original numbering 
            subplot(1,2,2),spy(lu(A(permut,permut)),3),title('Reordred sparse matrix (after solution)'); % Matrix visulization (before renumbering)
        end
            % **********************
    case 2  % GMRES iterative solver
            % **********************
        M1=sparse(Nn,Nn);
        M=diag(A);
        for p=1:Nn
           M1(p,p)=M(p); 
        end
        [V,flag,relres,iter,resvec]=gmres(A,b,[],1e-7,Nn,M1);
        figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
        semilogy(0:iter(2),resvec/norm(b),'-o');
        xlabel('Iteration Number');
        ylabel('Relative Residual');
end

Potential=V;

if 1
% Electric field somputation: Ex, Ey
electric_field;
V=Eabs;
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
find_min_max;
field_plot;
field_plot_filled;
geometry_plot;
quiver(x_no,y_no,Ex,Ey,1,'k');
title('Scalar electric potential (lines) and electric field (arrows)');

U=1; % Voltage
C=2*Energy/U^2; % Capacitance of the micro-strip line per unit length

end

V=Potential;
figure('Position',[Px1 Py1 Px2 Py2],'Color',[1 1 1]);
set_figure_1;
find_min_max;
field_plot;
geometry_plot;
title('Scalar electric potential (V)');



return;

