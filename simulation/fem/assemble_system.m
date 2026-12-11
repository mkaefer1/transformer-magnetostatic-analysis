function [K, f] = assemble_system(msh, par)
    % Global FEM system K*Az = f of -div(nu grad A_z) = J_z (before boundary conditions).
    % Each triangle adds its 3x3 element matrix ae and element vector be at its corner nodes.

    K=sparse(msh.Nn,msh.Nn);    % Sparse system matrix
    f=zeros(msh.Nn,1);          % RHS

    for ie=1:msh.Ne

        % Reluctivity nu = 1/(mu_0*mu_r) and current density Jz of this triangle's material
        if (msh.mat(ie) == par.domIron)
            nu=1. / (par.mu0 * par.muIron);
            Jz=0.;
        elseif (msh.mat(ie) == par.domAir)
            nu=1. / (par.mu0 * par.muAir);
            Jz=0.;
        elseif (msh.mat(ie) == par.domCoilL)
            nu=1. / (par.mu0 * par.muCopper);
            Jz=-par.J0;
        elseif (msh.mat(ie) == par.domCoilR)
            nu=1. / (par.mu0 * par.muCopper);
            Jz=par.J0;
        else
            error('Unknown domain %d in element %d', msh.mat(ie), ie);
        end

        [x1, y1, x2, y2, x3, y3] = corner_coords(msh, ie);
        Se=triangle_area(msh, ie);

        % Element matrix: ae(k,l) = nu/(4*Se) * (b_k*b_l + c_k*c_l)
        ae=zeros(3,3);

        ae(1,1)=(y3-y2)^2+(x3-x2)^2;
        ae(2,2)=(y3-y1)^2+(x3-x1)^2;
        ae(3,3)=(y2-y1)^2+(x2-x1)^2;

        ae(1,2)=(y3-y2)*(y1-y3)+(x3-x2)*(x1-x3);
        ae(2,1)=ae(1,2);
        ae(1,3)=(y2-y1)*(y3-y2)+(x2-x1)*(x3-x2);
        ae(3,1)=ae(1,3);
        ae(2,3)=(y1-y3)*(y2-y1)+(x1-x3)*(x2-x1);
        ae(3,2)=ae(2,3);

        for i=1:3
            for j=1:3
                ae(i,j) = nu*ae(i,j) / (4*Se);
            end
        end

        % Element load vector (current density): integral of Jz*N_k over the triangle = Jz*Se/3
        be=[1 1 1]*Jz*Se/3;   % same value for all 3 corners

        % ---------------- Add to the global system ----------------

        for k=1:3
            for l=1:3
                K(msh.el(ie,k),msh.el(ie,l)) = K(msh.el(ie,k),msh.el(ie,l)) + ae(k,l);
            end

            f(msh.el(ie,k)) = f(msh.el(ie,k)) + be(k);
        end

    end
end
