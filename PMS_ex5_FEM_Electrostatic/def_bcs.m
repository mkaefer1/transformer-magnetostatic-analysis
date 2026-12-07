% Enforcing the Dirichlet's BCs

for i=1:Nn % loop over the nodes

    if st_no(i)==1 % Boundary node
        
        x=x_no(i);y=y_no(i);
    
        Phi=V4; % Grounded 
        if x<-0.03 && x>-0.07 && y>-0.06 && y<0.06 % Electrode 1
            Phi=V1;
        end
        if x<0.07 && x>0.03 && y>-0.06 && y<0.06 % Electrode 2
            Phi=V3;
        end
            
        % Enforcing the Dirichlet's BCs
        
        for j=1:Nn
           A(i,j)=0.;
           b(i)=Phi;
        end
        A(i,i)=1.;
            
    end % Boundary node
    
end

