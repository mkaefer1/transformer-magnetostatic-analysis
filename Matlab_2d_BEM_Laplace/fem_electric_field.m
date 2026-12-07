% FEM electric field (gradient of the potetential over triangular elements)

E_field_x=zeros(Nn,1);E_field_y=zeros(Nn,1);E_field_n=zeros(Nn,1);
Surface=zeros(Nn,1);

for i=1:Ne
    
    n1=el_no(i,1);n2=el_no(i,2);n3=el_no(i,3);
    
    V1=V(n1);V2=V(n2);V3=V(n3);
    
    x1=x_no(n1);y1=y_no(n1);
    x2=x_no(n2);y2=y_no(n2);
    x3=x_no(n3);y3=y_no(n3);
    
    % J. Jin, FEM, Seite 84
    Se=((x2-x1)*(y3-y1)-(x3-x1)*(y2-y1))/2;
    
    xe=(x1+x2+x3)/3;
    ye=(y1+y2+y3)/3;
    
    % J. Jin, FEM, Seite 99
    Ex=-1/(2*Se)*((y2-y3)*V1+(y3-y1)*V2+(y1-y2)*V3);
    Ey=-1/(2*Se)*((x3-x2)*V1+(x1-x3)*V2+(x2-x1)*V3);
    
    E_field_x(n1)=E_field_x(n1)+Ex*Se;E_field_y(n1)=E_field_y(n1)+Ey*Se;Surface(n1)=Surface(n1)+Se;
    E_field_x(n2)=E_field_x(n2)+Ex*Se;E_field_y(n2)=E_field_y(n2)+Ey*Se;Surface(n2)=Surface(n2)+Se;
    E_field_x(n3)=E_field_x(n3)+Ex*Se;E_field_y(n3)=E_field_y(n3)+Ey*Se;Surface(n3)=Surface(n3)+Se;
    
end

for i=1:Nn
    E_field_x(i)=E_field_x(i)/Surface(i);
    E_field_y(i)=E_field_y(i)/Surface(i);
    E_field_n(i)=sqrt(E_field_x(i)^2+E_field_y(i)^2);
end

