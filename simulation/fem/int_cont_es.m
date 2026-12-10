% integral contribution of element
% function [ke]=int_cont_es(ie)
% ie - index of elemnt

in1=el_no(ie,1);
in2=el_no(ie,2);
in3=el_no(ie,3);

x1=x_no(in1);
x2=x_no(in2);
x3=x_no(in3);

y1=y_no(in1);
y2=y_no(in2);
y3=y_no(in3);

Se=((x2-x1)*(y3-y1)-(x3-x1)*(y2-y1))/2.;
if(Se<0) 
    Se
end

if(el_mat(ie)==1)
    nu=1. / (mueVacuum * mueIron);
    Jz=0.;
end
if(el_mat(ie)==2)
    nu=1. / (mueVacuum * mueAir);
    Jz=0.;
end
if(el_mat(ie)==3)
    nu=1. / (mueVacuum * mueCopper);
    Jz=-J0;
end
if(el_mat(ie)==4)
    nu=1. / (mueVacuum * mueCopper);
    Jz=J0;
end

ae(1,1)=(y3-y2)^2+(x3-x2)^2;
ae(2,2)=(y3-y1)^2+(x3-x1)^2;
ae(3,3)=(y2-y1)^2+(x2-x1)^2;

ae(1,2)=(y3-y2)*(y1-y3)+(x3-x2)*(x1-x3);
ae(2,1)=ae(1,2);
ae(1,3)=(y2-y1)*(y3-y2)+(x2-x1)*(x3-x2);
ae(3,1)=ae(1,3);
ae(2,3)=(y1-y3)*(y2-y1)+(x1-x3)*(x2-x1);
ae(3,2)=ae(2,3);

for i=1:3
    for j=1:3
        ae(i,j)=nu*ae(i,j)/(4*Se);
    end
end

% Element load vector (current density): integral of Jz*N_k over the triangle = Jz*Se/3
be=[1 1 1]*Jz*Se/3;   % same value for all 3 corners
