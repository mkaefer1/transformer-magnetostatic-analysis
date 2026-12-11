function [BxE, ByE] = element_field(Az, msh)
    % Magnetic flux density B per triangle (constant there, because A_z is linear on each triangle)

    BxE=zeros(msh.Ne,1);
    ByE=zeros(msh.Ne,1);

    for i=1:msh.Ne

        [in1, in2, in3] = node_indices(msh, i);
        [x1, y1, x2, y2, x3, y3] = corner_coords(msh, i);
        Se=triangle_area(msh, i);

        a1=Az(in1);
        a2=Az(in2);
        a3=Az(in3);

        % Gradient of A_z, constant on the triangle
        dAdx = ((y2-y3)*a1+(y3-y1)*a2+(y1-y2)*a3) / (2*Se);
        dAdy = ((x3-x2)*a1+(x1-x3)*a2+(x2-x1)*a3) / (2*Se);

        % B = curl(A_z e_z) = ( dA_z/dy , -dA_z/dx ): the gradient rotated by 90 degrees
        BxE(i)= dAdy;
        ByE(i)= -dAdx;

    end
end
