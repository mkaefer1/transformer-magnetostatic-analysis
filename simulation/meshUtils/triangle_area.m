function Se = triangle_area(msh, ie)
    % Area of triangle ie (m^2). Positive for counter-clockwise corners (COMSOL default).

    [x1, y1, x2, y2, x3, y3] = corner_coords(msh, ie);
    Se=((x2-x1)*(y3-y1)-(x3-x1)*(y2-y1))/2.;
    if(Se<=0)
        error('Triangle %d has non-positive area %g', ie, Se);
    end
end
