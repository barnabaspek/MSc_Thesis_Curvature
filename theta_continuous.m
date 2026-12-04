function theta_folytonos=theta_continuous(theta_raw)
% a bemenet egy 2 pi ugrásokkal szaggatott görbe
% a kimenet ennek az összerendezett változata

    theta_folytonos=theta_raw;
    for i=2:length(theta_folytonos)
        if (theta_folytonos(i-1)-theta_folytonos(i))>0.6*2*pi
            theta_folytonos(i:end)=theta_folytonos(i:end)+2*pi;
        end
        if (theta_folytonos(i-1)-theta_folytonos(i))<-0.6*2*pi
            theta_folytonos(i:end)=theta_folytonos(i:end)-2*pi;
        end
    end
end