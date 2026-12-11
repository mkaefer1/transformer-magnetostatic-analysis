function [in1, in2, in3] = node_indices(msh, ie)
    % Global node numbers of the 3 corners of triangle ie

    in1=msh.el(ie,1);
    in2=msh.el(ie,2);
    in3=msh.el(ie,3);
end
