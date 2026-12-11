function msh = load_mesh(meshDir)

    nodes    = load(fullfile(meshDir, 'nodes.txt'));
    elements = load(fullfile(meshDir, 'elements.txt'));
    domains  = load(fullfile(meshDir, 'domains.txt'));
    bcs      = load(fullfile(meshDir, 'bcs.txt'));

    msh.x       = nodes(:,1);
    msh.y       = nodes(:,2);
    msh.el      = elements + 1;
    msh.mat     = domains(:);
    msh.bcEdges = bcs + 1;

    msh.Nn = size(nodes, 1);
    msh.Ne = size(elements, 1);
    msh.Nb = size(bcs, 1);

    msh.xMin = min(msh.x);
    msh.xMax = max(msh.x);
    msh.yMin = min(msh.y);
    msh.yMax = max(msh.y);

end
