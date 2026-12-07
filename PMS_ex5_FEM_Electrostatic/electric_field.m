% electric field and energy computation

% clear xe;
% clear ye;
clear Ex;
clear Ey;
clear Eabs;
clear Ssupp;

Ex=zeros(1,Nn);
Ey=zeros(1,Nn);
Eabs=zeros(1,Nn);
Ssupp=zeros(1,Nn);

ind=0;
Energy=0;

for i=1:Ne
    if(el_mat(i)==1)
        eps=eps1;
    else
        eps=eps2;
    end
    
    in1=el_no(i,1);
    in2=el_no(i,2);
    in3=el_no(i,3);
    
    V1=V(in1);
    V2=V(in2);
    V3=V(in3);
    
    x1=x_no(in1);
    y1=y_no(in1);
    x2=x_no(in2);
    y2=y_no(in2);
    x3=x_no(in3);
    y3=y_no(in3);
    
    Se=((x2-x1)*(y3-y1)-(x3-x1)*(y2-y1))/2.;
        
    %Elemental values
    Eex=-((y2-y3)*V1+(y3-y1)*V2+(y1-y2)*V3)/(2*Se);
    Eey=-((x3-x2)*V1+(x1-x3)*V2+(x2-x1)*V3)/(2*Se);
    
    Energy=Energy+0.5*eps*eps0*(Eex^2+Eey^2)*Se;
    
    %Averaging to nodes    
    Ey(in1)=Ey(in1)+Se*(Eey);
    Ex(in1)=Ex(in1)+Se*(Eex);
    Ssupp(in1)=Ssupp(in1)+Se;
    
    Ey(in2)=Ey(in2)+Se*(Eey);
    Ex(in2)=Ex(in2)+Se*(Eex);
    Ssupp(in2)=Ssupp(in2)+Se;
    
    Ey(in3)=Ey(in3)+Se*(Eey);
    Ex(in3)=Ex(in3)+Se*(Eex);
    Ssupp(in3)=Ssupp(in3)+Se;
    
end

for i=1:Nn
    Ex(i)=Ex(i)/Ssupp(i);
    Ey(i)=Ey(i)/Ssupp(i);
    Eabs(i)=sqrt(Ex(i)^2+Ey(i)^2);
end

return;


