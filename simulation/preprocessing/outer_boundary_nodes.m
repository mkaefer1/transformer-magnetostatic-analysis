function isBoundary = outer_boundary_nodes(msh, angleTol)

    node_angle=zeros(msh.Nn,1);

    for i=1:msh.Ne

        [n1, n2, n3] = node_indices(msh, i);
        [x1, y1, x2, y2, x3, y3] = corner_coords(msh, i);

        % Angle at each corner from the dot product of its two edges: cos(angle) = u.v / (|u||v|)
        angle1 = acos(((x2-x1)*(x3-x1) + (y2-y1)*(y3-y1)) / (sqrt((x2-x1)^2+(y2-y1)^2) * sqrt((x3-x1)^2+(y3-y1)^2)));
        angle2 = acos(((x1-x2)*(x3-x2) + (y1-y2)*(y3-y2)) / (sqrt((x1-x2)^2+(y1-y2)^2) * sqrt((x3-x2)^2+(y3-y2)^2)));
        angle3 = acos(((x1-x3)*(x2-x3) + (y1-y3)*(y2-y3)) / (sqrt((x1-x3)^2+(y1-y3)^2) * sqrt((x2-x3)^2+(y2-y3)^2)));

        node_angle(n1) = node_angle(n1) + abs(angle1);
        node_angle(n2) = node_angle(n2) + abs(angle2);
        node_angle(n3) = node_angle(n3) + abs(angle3);

    end

    % Every node on an edge listed in bcs.txt starts as a boundary node
    isBoundary=false(msh.Nn,1);

    for i=1:msh.Nb

        n1=msh.bcEdges(i,1);
        n2=msh.bcEdges(i,2);

        isBoundary(n1)=true;
        isBoundary(n2)=true;

        % Fully surrounded by triangles (angle sum 2*pi) -> interface node, not on the outer boundary
        if abs(node_angle(n1)-2*pi)<angleTol
            isBoundary(n1)=false;
        end
        if abs(node_angle(n2)-2*pi)<angleTol
            isBoundary(n2)=false;
        end

    end
end
