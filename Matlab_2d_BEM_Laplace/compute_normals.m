% Compute normals of the boundary- and interface nodes

node_status=zeros(Nn,1); % 0-usual, 1-boundary, 2-interface
edge_status=zeros(Nedges,1); % 0-usual, 1-boundary, 2-interface

% edge normals
enx=zeros(Nedges,1);
eny=zeros(Nedges,1);

for i=1:Nedges
   
    mat2=0;
    n1=edge_nodes(i,1);
    n2=edge_nodes(i,2);
    
    e1=edge_elements(i,1);
    e2=edge_elements(i,2);
    
    mat1=el_mat(e1);
    if e2>0
        mat2=el_mat(e2);
    end
    
    if mat1~=mat2 && mat2==0
        node_status(n1)=1;
        node_status(n2)=1;
        edge_status(i)=1;
    end        
    if mat1~=mat2 && mat2~=0
        if mat1==1 || mat2==1
        if node_status(n1)~=1
            node_status(n1)=2;
        end
        if node_status(n2)~=1
            node_status(n2)=2;
        end
        edge_status(i)=2;
        else
        if node_status(n1)~=1
            node_status(n1)=0;
        end
        if node_status(n2)~=1
            node_status(n2)=0;
        end
        edge_status(i)=0;
            
        end

    end        
    
    % Compute the edge normals (interfce and boundary edges)
    if edge_status(i)==1 % Boundary edge
        enx(i)=ey(i);
        eny(i)=-ex(i);
    end
    if edge_status(i)==2 % Interface edge (Iron)
        ele1=edge_elements(i,1);ele2=edge_elements(i,2);
        ele=0;
        if el_mat(ele1)==1
            ele=ele1;
        end
        if el_mat(ele2)==1
            ele=ele2;
        end
        if ele>0
            ne1=el_no(ele,1);ne2=el_no(ele,2);ne3=el_no(ele,3);
            enx(i)=ey(i);
            eny(i)=-ex(i);
            if n1==ne1 && n2==ne2 
                enx(i)=-ey(i);
                eny(i)=+ex(i);
            end
            if n1==ne2 && n2==ne3 
                enx(i)=-ey(i);
                eny(i)=+ex(i);
            end
            if n1==ne3 && n2==ne1 
                enx(i)=-ey(i);
                eny(i)=+ex(i);
            end
        end
    end
end
   






