function fig = new_figure(msh, figPos)
% NEW_FIGURE  Open a white figure with equal axis scaling, sized to the model's bounding box.
%
%   fig = new_figure(msh, figPos)
%
%   figPos : window placement [left bottom width height] in pixels

fig = figure('Position', figPos, 'Color', [1 1 1]);
axis([msh.xMin msh.xMax msh.yMin msh.yMax]);
hold on;
axis equal;
axis off;
end
