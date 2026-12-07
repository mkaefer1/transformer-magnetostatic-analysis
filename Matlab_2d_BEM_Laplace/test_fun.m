function y=test_fun(x)

[p,q]=size(x);
y=zeros(1,q);

for i=1:q

    y(i)=log(1-x(i));
    % y(i)=1/x(i);

end

return