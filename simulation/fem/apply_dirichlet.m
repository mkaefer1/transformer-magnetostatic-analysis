function [K, f] = apply_dirichlet(K, f, isDirichlet, aDirichlet)

    Nn=size(K,1);

    for i=1:Nn
        if isDirichlet(i)
            for j=1:Nn
                K(i,j)=0.;
            end
            f(i)=aDirichlet;
            K(i,i)=1.;
        end
    end
    
end
