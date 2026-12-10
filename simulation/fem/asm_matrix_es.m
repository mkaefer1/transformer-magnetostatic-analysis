% Assemble the matrix

A=sparse(Nn,Nn);    % Sparse system matrix
% A=zeros(Nn,Nn);         % Dense system matrix
b=zeros(Nn,1);        % RHS

for ie=1:Ne
    % ke=int_cont_es(i);
    int_cont_es;

    for k=1:3
        for l=1:3
            A(el_no(ie,k),el_no(ie,l))=A(el_no(ie,k),el_no(ie,l))+ae(k,l);
        end

        b(el_no(ie, k)) = b(el_no(ie,k)) + be(k);
    end
end
