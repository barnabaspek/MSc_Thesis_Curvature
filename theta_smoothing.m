function [s_raw,theta_spline_vals,theta_spline_der_vals,dx_raw,dy_raw,s_raw_ossz,x_raw_ossz, y_raw_ossz]=theta_smoothing(xx,yy,theta_xmid,step,ds)
    xxs=smoothdata(xx,'gaussian',3);
    yys=smoothdata(yy,'gaussian',50);
    theta_xmid_smooth=smoothdata(theta_xmid,'sgolay',250);
    dx=xxs(step/2+2:end-step/2)-xxs(step/2+1:end-1-step/2);
    dy=yys(step/2+2:end-step/2)-yys(step/2+1:end-1-step/2);
    dx_ossz=xxs(2:end)-xxs(1:end-1);
    dy_ossz=yys(2:end)-yys(1:end-1);
    ds_raw=sqrt(dx.^2+dy.^2);
    ds_raw_ossz=sqrt(dx_ossz.^2+dy_ossz.^2);
    s_raw=[step/2*abs(mean(dx)),step/2*abs(mean(dx))+cumsum(ds_raw)];
    dx_raw=[xxs(step/2),xxs(step/2)+cumsum(dx)];
    dy_raw=[yys(step/2),yys(step/2)+cumsum(dy)];

    s_raw_ossz=[0,ds_raw_ossz(1)+cumsum(ds_raw_ossz)];
    x_raw_ossz=[0,dx_ossz(1)+cumsum(dx_ossz)];
    y_raw_ossz=[0,dy_ossz(1)+cumsum(dy_ossz)];

    % figure(14);
    % plot(ds_raw,theta_xmid)
    % hold on
    % plot(ds_raw,theta_xmid_smooth)
    % 
    theta_spline_smooth=spaps(s_raw,theta_xmid_smooth,0.00005);

    theta_spline_vals=fnval(s_raw,theta_spline_smooth);
    theta_spline_der_vals=fnval(s_raw,fnder(theta_spline_smooth,1));
    % plot(ds_raw,theta_spline_vals)
end