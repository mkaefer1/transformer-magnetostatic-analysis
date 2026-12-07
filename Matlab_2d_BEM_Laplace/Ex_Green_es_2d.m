function Gx=Ex_Green_es_2d(x)
% x - parameter of the 2d-line-element

global xi yi x1 y1 x2 y2 nxi nyi

[p,q]=size(x);
y=zeros(1,q);

L=sqrt((x2-x1)^2+(y2-y1)^2);

for i=1:q

    xt=x1+(x2-x1)*x(i);yt=y1+(y2-y1)*x(i);
    dy=yi-yt;
    if dy==0
        Gx(i)=0.;
    else
        dx=xi-xt;
        f1=sqrt((xi-xt)^2+(yi-yt)^2);
        f2=dx/f1;
        Gx(i)=L*f2/f1;
    end
    
end

return