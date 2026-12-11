function plot_geometry(msh)
% PLOT_GEOMETRY  Draw all edges from bcs.txt (outer boundary and material interfaces) in thick black.
%
%   plot_geometry(msh)

n1 = msh.bcEdges(:,1);
n2 = msh.bcEdges(:,2);

% Each column is one line segment from node n1 to node n2
plot([msh.x(n1) msh.x(n2)]', [msh.y(n1) msh.y(n2)]', 'k', 'LineWidth', 2);
end
