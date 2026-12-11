function isDirichlet = dirichlet_nodes(msh, isBoundary, bcTol)

    % Start with all outer boundary nodes
    isDirichlet = isBoundary;

    % Remove dirichlet boundary condition (make it into Neumann) on the bottom edge, except for the two bottom corners
    for i=1:msh.Nn
        if abs(msh.y(i) - msh.yMin) < bcTol && abs(msh.x(i) - msh.xMin) > bcTol && abs(msh.x(i) - msh.xMax) > bcTol
            isDirichlet(i) = false;
        end
    end
end
