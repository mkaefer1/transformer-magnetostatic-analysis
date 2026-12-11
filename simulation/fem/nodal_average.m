function [Bx, By, Babs] = nodal_average(BxE, ByE, msh)
    % Area-weighted average of the per-triangle field onto the nodes (for plotting)

    Bx=zeros(msh.Nn,1);
    By=zeros(msh.Nn,1);
    Babs=zeros(msh.Nn,1);
    Ssupp=zeros(msh.Nn,1);     % summed area of the triangles around each node

    for i=1:msh.Ne

        [in1, in2, in3] = node_indices(msh, i);
        Se=triangle_area(msh, i);

        % Averaging to nodes
        By(in1) = By(in1) + Se*ByE(i);
        Bx(in1) = Bx(in1) + Se*BxE(i);
        Ssupp(in1) = Ssupp(in1) + Se;

        By(in2) = By(in2) + Se*ByE(i);
        Bx(in2) = Bx(in2) + Se*BxE(i);
        Ssupp(in2) = Ssupp(in2) + Se;

        By(in3) = By(in3) + Se*ByE(i);
        Bx(in3) = Bx(in3) + Se*BxE(i);
        Ssupp(in3) = Ssupp(in3) + Se;

    end

    for i=1:msh.Nn
        Bx(i) = Bx(i) / Ssupp(i);
        By(i) = By(i) / Ssupp(i);
        Babs(i) = sqrt(Bx(i)^2 + By(i)^2);
    end
end
