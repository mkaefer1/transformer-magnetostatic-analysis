% Enforcing the Dirichlet's BCs

for i=1:Nn % loop over the nodes

    if st_no(i)==1 % Boundary node
        % Enforcing the Dirichlet's BCs
        for j=1:Nn
           A(i,j)=0.;
        end
        b(i)=aDirichlet;
        A(i,i)=1.;
            
    end % Boundary node
    
end

