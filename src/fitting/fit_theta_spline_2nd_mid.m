function kmeasured=fit_theta_spline_2nd_mid(L,theta,kappa0,step,ds)
    kmeasured=zeros(size(theta));
    kmeasured(1)=kappa0;
    L_reszosszeg=cumsum(L);
    s_valuesM=[step/2*ds,step/2*ds+L_reszosszeg];

%     figure();
%     scatter(s_values,theta)
%     title('III. spline - fit_theta_spline_2nd')
%     xlabel('s')
%     ylabel('theta')
%     hold on
% hold off

    for i=1:length(L)
        a=(theta(i+1)-theta(i)-kmeasured(i)*L(i))/L(i)^2;
        b=kmeasured(i);
        c=theta(i);
        % the interpolating quadratic function: a*x^2+b*x+c
        kmeasured(i+1)=2*a*L(i)+b;
        x=linspace(0,L(i),100);
        % plot(x+s_values(i),a*x.^2+b*x+c)
    end

end