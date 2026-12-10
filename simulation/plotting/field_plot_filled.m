function field_plot_filled(F, el_no, x_no, y_no)
% Filled colour bands of the nodal field F on the triangle mesh.
% F: one value per node (e.g. |B|), el_no: triangle -> node table, x_no/y_no: node coordinates

Ne=size(el_no,1);
min_field=min(F);
max_field=max(F);

% draw field
cmap=colormap;
[n m]=size(cmap);

Nl=25; % number of field lines equal to the number of colors in palette
delta_l=round(n/Nl-rem(n,Nl)/Nl);
for i=1:Nl
    cmap1(i,:)=cmap((i-1)*delta_l+1,:);
end

delta_field=(max_field-min_field)/(Nl-1);
for i=1:Nl
   field_lines(i)=min_field+(i-1)*delta_field; 
end

% Colorbar levels
Ncb_level=6;
delta_tick=n/(Ncb_level-1);
delta_cb=(max_field-min_field)/(Ncb_level-1);
for i=1:Ncb_level
    cb_tick(i)=1+round((i-1)*delta_tick);
    cb_values(i)=min_field+(i-1)*delta_cb;
end
cb_tick(1)=2;
cb_tick(Ncb_level)=n;
% colorbar('YLim',[min_field max_field],'YTickLabel',cb_values);
% colorbar('ALim',[min_field max_field],'CLim',[min_field max_field],'YLim',[min_field max_field]);
% colorbar('East','YTick',cb_tick,'YTickLabel',cb_values);
% Colour axis = data range, so the colorbar labels match the plotted values
% (fixed TickLabels with default tick positions gave wrong labels)
caxis([min_field max_field]);
colorbar('North', 'FontSize',14);

% Loop over elements
for i=1:Ne

    % Field values of nodes
    F1=F(el_no(i,1));
    F2=F(el_no(i,2));
    F3=F(el_no(i,3));
      
    if(F1<=F2 & F2<=F3)
        in1=1;
        in2=2;
        in3=3;
    end
    
    if(F1<=F2 & F3<=F2 & F1<=F3)
        in1=1;
        in2=3;
        in3=2;
    end

    if(F1<=F2 & F3<=F2 & F3<=F1)
        in1=3;
        in2=1;
        in3=2;
    end

    if(F2<=F1 & F3<=F2 & F3<=F1)
        in1=3;
        in2=2;
        in3=1;
    end
    
    if(F2<=F1 & F2<=F3 & F1<=F3)
        in1=2;
        in2=1;
        in3=3;
    end
    
    if(F2<=F1 & F2<=F3 & F3<=F1)
        in1=2;
        in2=3;
        in3=1;
    end

    F1=F(el_no(i,in1));
    F2=F(el_no(i,in2));
    F3=F(el_no(i,in3));
    
    x1=x_no(el_no(i,in1));
    y1=y_no(el_no(i,in1));
    x2=x_no(el_no(i,in2));
    y2=y_no(el_no(i,in2));
    x3=x_no(el_no(i,in3));
    y3=y_no(el_no(i,in3));
    
    for j=1:Nl
        if(field_lines(j)>=F1 & field_lines(j)>=F2 & field_lines(j)<=F3)
            ratio=(field_lines(j)-F1)/(F3-F1);
            xt1=x1+ratio*(x3-x1);
            yt1=y1+ratio*(y3-y1);
            ratio=(field_lines(j)-F2)/(F3-F2);
            xt2=x2+ratio*(x3-x2);
            yt2=y2+ratio*(y3-y2);
            % line_plot(xt1,yt1,xt2,yt2,'k',1);
            % line_plot(xt1,yt1,xt2,yt2,cmap1(j,:),1);
            fill([xt1 xt2 x3],[yt1 yt2 y3],cmap1(j,:),'EdgeColor',cmap1(j,:));
        end
        if(field_lines(j)>=F1 & field_lines(j)<=F2 & field_lines(j)<=F3)
            ratio=(field_lines(j)-F1)/(F3-F1);
            xt1=x1+ratio*(x3-x1);
            yt1=y1+ratio*(y3-y1);
            ratio=(field_lines(j)-F1)/(F2-F1);
            xt2=x1+ratio*(x2-x1);
            yt2=y1+ratio*(y2-y1);
            % line_plot(xt1,yt1,xt2,yt2,'k',1);
            % line_plot(xt1,yt1,xt2,yt2,cmap1(j,:),1);
            fill([xt1 xt2 x2 x3],[yt1 yt2 y2 y3],cmap1(j,:),'EdgeColor',cmap1(j,:));
        end
        if(field_lines(j)<=F1 & field_lines(j)<=F2 & field_lines(j)<=F3)
            fill([x1 x2 x3],[y1 y2 y3],cmap1(j,:),'EdgeColor',cmap1(j,:));
            % fill([x1 x2 x3],[y1 y2 y3],cmap1(j,:));
        end
    
    end
end


