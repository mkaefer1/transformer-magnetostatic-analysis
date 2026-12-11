function [x1, y1, x2, y2, x3, y3] = corner_coords(msh, ie)
    % Coordinates of the 3 corners of triangle ie (m)

    [in1, in2, in3] = node_indices(msh, ie);

    x1=msh.x(in1);
    y1=msh.y(in1);
    x2=msh.x(in2);
    y2=msh.y(in2);
    x3=msh.x(in3);
    y3=msh.y(in3);
end
