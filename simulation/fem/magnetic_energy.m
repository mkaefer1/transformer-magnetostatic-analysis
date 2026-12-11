function W_half = magnetic_energy(BxE, ByE, msh, par)
    % Magnetic energy per metre depth of the meshed half model (J/m): sum of 0.5*nu*|B|^2*area

    W_half=0;

    for i=1:msh.Ne

        % Reluctivity nu = 1/(mu_0*mu_r) of this triangle's material
        if (msh.mat(i) == par.domIron)
            nu=1. / (par.mu0 * par.muIron);
        elseif (msh.mat(i) == par.domAir)
            nu=1. / (par.mu0 * par.muAir);
        elseif (msh.mat(i) == par.domCoilL || msh.mat(i) == par.domCoilR)
            nu=1. / (par.mu0 * par.muCopper);
        else
            error('Unknown domain %d in element %d', msh.mat(i), i);
        end

        Se=triangle_area(msh, i);

        W_half = W_half + 0.5 * nu * (BxE(i)^2 + ByE(i)^2) * Se;

    end
    
end
