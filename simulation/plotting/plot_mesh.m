function plot_mesh(msh)
% PLOT_MESH  Draw all triangle edges in blue.
%
%   plot_mesh(msh)

patch('Faces', msh.el, 'Vertices', [msh.x msh.y], ...
      'FaceColor', 'none', 'EdgeColor', 'b', 'LineWidth', 1);
end
