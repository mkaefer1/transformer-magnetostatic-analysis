function A = domain_area(msh, dom)
    % Total area of all triangles belonging to domain dom (m^2)

    A=0.;

    for ie=1:msh.Ne
        if (msh.mat(ie) == dom)
            A = A + triangle_area(msh, ie);
        end
    end
end
