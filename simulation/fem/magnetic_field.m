% magnetic flux density B and energy computation

clear Bx;
clear By;
clear Babs;
clear Ssupp;

Bx=zeros(1,Nn);
By=zeros(1,Nn);
Babs=zeros(1,Nn);
Ssupp=zeros(1,Nn);

Energy=0;

for i=1:Ne
    % Reluctivity nu = 1/(mu_0*mu_r) of this triangle's material
    if(el_mat(i)==1)
        nu=1. / (mueVacuum * mueIron);
    elseif(el_mat(i)==2)
        nu=1. / (mueVacuum * mueAir);
    elseif(el_mat(i)==3 || el_mat(i)==4)
        nu=1. / (mueVacuum * mueCopper);
    else
        error('Unknown domain %d in element %d', el_mat(i), i);
    end
    
    in1=el_no(i,1);
    in2=el_no(i,2);
    in3=el_no(i,3);
    
    a1=a(in1);
    a2=a(in2);
    a3=a(in3);
    
    x1=x_no(in1);
    y1=y_no(in1);
    x2=x_no(in2);
    y2=y_no(in2);
    x3=x_no(in3);
    y3=y_no(in3);
    
    Se=((x2-x1)*(y3-y1)-(x3-x1)*(y2-y1))/2.;
        
    % Elemental values: gradient of A_z, constant on the triangle (A_z is linear there)
    dAdx=((y2-y3)*a1+(y3-y1)*a2+(y1-y2)*a3)/(2*Se);
    dAdy=((x3-x2)*a1+(x1-x3)*a2+(x2-x1)*a3)/(2*Se);

    % B = curl(A_z e_z) = ( dA_z/dy , -dA_z/dx ): the gradient rotated by 90 degrees
    Bex= dAdy;
    Bey=-dAdx;
    
    % Magnetic energy per metre depth of the half model (J/m): 0.5*nu*|B|^2*area
    Energy=Energy+0.5*nu*(Bex^2+Bey^2)*Se;
    
    %Averaging to nodes    
    By(in1)=By(in1)+Se*(Bey);
    Bx(in1)=Bx(in1)+Se*(Bex);
    Ssupp(in1)=Ssupp(in1)+Se;
    
    By(in2)=By(in2)+Se*(Bey);
    Bx(in2)=Bx(in2)+Se*(Bex);
    Ssupp(in2)=Ssupp(in2)+Se;
    
    By(in3)=By(in3)+Se*(Bey);
    Bx(in3)=Bx(in3)+Se*(Bex);
    Ssupp(in3)=Ssupp(in3)+Se;
    
end

for i=1:Nn
    Bx(i)=Bx(i)/Ssupp(i);
    By(i)=By(i)/Ssupp(i);
    Babs(i)=sqrt(Bx(i)^2+By(i)^2);
end
