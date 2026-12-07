% BEM 2-D Electrostatic Matrix Assembly
% Equation (42)

K=zeros(Nbe,Nbe);
b=zeros(Nbe,1);

for i=1:Nbe
    
    xi=be_centres_x(i);
    yi=be_centres_y(i);
    nxi=be_nx(i);
    nyi=be_ny(i);
    
    status=boundary_element_status(i);
    
    if status==1 % Electrode 1 (dOmega1)
        b(i)=0.5*U;
    end
    if status==3 % Electrode 2 (dOmega3)
        b(i)=-0.5*U;
    end
    if status ==1 || status ==3 % (dOmega1 U dOmega3)
               
        for j=1:Nbe

            if i==j % Singular integral
            
                % Two-steps integration (singularity must be at the end of the element)
                % Step 1
                n1=boundary_elements(j,1);
                n2=boundary_elements(j,2);
                x1=x_no(n1);y1=y_no(n1);
                x2=xi;y2=yi;
                K(i,j)=-1/(2*pi)*integral(@Green_es_2d,0,1);             
                % Step 2
                x1=xi;y1=yi;
                x2=x_no(n2);y2=y_no(n2);
                K(i,j)=K(i,j)-1/(2*pi)*integral(@Green_es_2d,0,1);
            
            else % Regular integral
    
                n1=boundary_elements(j,1);
                n2=boundary_elements(j,2);
                x1=x_no(n1);y1=y_no(n1);
                x2=x_no(n2);y2=y_no(n2);
                K(i,j)=-1/(2*pi)*integral(@Green_es_2d,0,1); 
            end % Singular - Regular
        
        end % j
     
    else % (dOmega2)
        
        for j=1:Nbe

            if i==j % Singular integral
            
                K(i,j)=0.5*(eps2+eps1)/(eps2-eps1);
                
            else % Regular integral
    
                n1=boundary_elements(j,1);
                n2=boundary_elements(j,2);
                x1=x_no(n1);y1=y_no(n1);
                x2=x_no(n2);y2=y_no(n2);
                K(i,j)=-1/(2*pi)*integral(@dn_Green_es_2d,0,1); 
                
            end % Singular - Regular
        
        end % j        
        
    end % Kind of boundary
    
end


