function plot_nodes(msh, mask)
% PLOT_NODES  Mark the selected nodes with red circles (e.g. the Dirichlet nodes).
%
%   plot_nodes(msh, mask)
%
%   mask : logical (Nn x 1), true = draw this node

plot(msh.x(mask), msh.y(mask), 'or');
end
