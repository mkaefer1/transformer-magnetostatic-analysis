% BEM Electric potential 

Potential=zeros(Nn,1);
E_field_x=zeros(Nn,1);E_field_y=zeros(Nn,1);E_field_n=zeros(Nn,1);
Status=zeros(Nn,1);

h=waitbar(0,'Computing the potential and the field (Air)...');

for i=1:Ne % Field and Potential in the Air 
   
    waitbar(i/Ne);
    
    dom=el_mat(i);
    nodes=el_no(i,:);
    
    if dom==1 % Domain: air
    for k=1:3
        xi=x_no(nodes(k));yi=y_no(nodes(k));
        if Status(nodes(k))==0
        Status(nodes(k))=1;
        % fprintf('Computing of potential: node %d of %d nodes\n',i,Nn);
        for j=1:Nbe
                n1=boundary_elements(j,1);
                n2=boundary_elements(j,2);
                x1=x_no(n1);y1=y_no(n1);
                x2=x_no(n2);y2=y_no(n2);
                
                xc=be_centres_x(j);yc=be_centres_y(j);
                d=sqrt((xi-xc)^2+(yi-yc)^2);
                L=be_lengths(j);
                
                if d<3*L      % Singular integration
                   Ip=integral(@Green_es_2d,0,1);
                   Ifx=integral(@Ex_Green_es_2d,0,1);
                   Ify=integral(@Ey_Green_es_2d,0,1);
                else        % Regular integation
                   Ip=quad(@Green_es_2d,0,1);
                   Ifx=quad(@Ex_Green_es_2d,0,1);
                   Ify=quad(@Ey_Green_es_2d,0,1);                    
                end
                    
                Potential(nodes(k))=Potential(nodes(k))-1/(2*pi)*Ip*Charge(j);
                Ex=1/(2*pi)*Ifx*Charge(j);
                Ey=1/(2*pi)*Ify*Charge(j);
                E_field_x(nodes(k))=E_field_x(nodes(k))+Ex;
                E_field_y(nodes(k))=E_field_y(nodes(k))+Ey;
        end %j
        E_field_n(nodes(k))=sqrt(E_field_x(nodes(k))^2+E_field_y(nodes(k))^2);
        end % node status
    end %k
    end % dom==1 (Air nodes)
end %i

close(h);

h=waitbar(0,'Computing the potential and the field (Insulator)...');

for i=1:Ne % Field and Potential in the Insulator 
   
    waitbar(i/Ne);
    
    dom=el_mat(i);
    nodes=el_no(i,:);
    
    if dom==2
    for k=1:3
        xi=x_no(nodes(k));yi=y_no(nodes(k));
        if Status(nodes(k))==0
        Status(nodes(k))=1;
        % fprintf('Computing of potential: node %d of %d nodes\n',i,Nn);
        for j=1:Nbe
                if boundary_element_status(j)==2 % Domain of the insulator
                    n1=boundary_elements(j,1);
                    n2=boundary_elements(j,2);
                    x1=x_no(n1);y1=y_no(n1);
                    x2=x_no(n2);y2=y_no(n2);

                    xc=be_centres_x(j);yc=be_centres_y(j);
                    d=sqrt((xi-xc)^2+(yi-yc)^2);
                    L=be_lengths(j);
                
                    if d<3*L      % Singular integration
                        Ip=integral(@Green_es_2d,0,1);
                        Ifx=integral(@Ex_Green_es_2d,0,1);
                        Ify=integral(@Ey_Green_es_2d,0,1);
                    else        % Regular integation
                        Ip=quad(@Green_es_2d,0,1);
                        Ifx=quad(@Ex_Green_es_2d,0,1);
                        Ify=quad(@Ey_Green_es_2d,0,1);                    
                    end
                    
                    Potential(nodes(k))=Potential(nodes(k))-1/(2*pi*eps2)*Ip*Charge(j);
                    Ex=1/(2*pi*eps2)*Ifx*Charge(j);
                    Ey=1/(2*pi*eps2)*Ify*Charge(j);
                    E_field_x(nodes(k))=E_field_x(nodes(k))+Ex;
                    E_field_y(nodes(k))=E_field_y(nodes(k))+Ey;
                end
        end %j
        E_field_n(nodes(k))=sqrt(E_field_x(nodes(k))^2+E_field_y(nodes(k))^2);
        end % node status
    end %k
    end % dom==2 (Insulator nodes)
end %i

close(h);



