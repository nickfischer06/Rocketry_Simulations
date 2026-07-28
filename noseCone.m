function [x,r,Xn,Vol] = noseCone(type,L,R,n,npts)
%The Nosecone script generates profile points and computes aerodynamic
%center of pressure point using the general Barrowman result for any body
%of revolution nose:

%Xn = L - Volume/A_Base (measured from nose tip)

%This value will be computed numerically from the generated profile (no
%need to look up per shape constants).

if nargin < 5 || isempty(npts), npts = 200; end
if nargin < 4, n = []; end

x = linspace(0,L,npts);

switch lower(type)
    case 'conic'
        r = R*(x/L);

    case 'ogive' %Tangent ogive
        rho = (R^2 + L^2)/(2*R);
        r = sqrt(rho^2 - (L-x).^2) + (R - rho);

    case 'parabolic'
        if isempty(n), n = 0.5; end %K': 0=cone, 1=full parabola
        r = R*(2*(x/L) - n*(x/L).^2) / (2-n);
    case 'powerseries'
        if isempty(n), n = 0.5; end %Typical 1/2 power nose
        r = R*(x/L).^n;
    case 'vonkarman' % LD-Haak (minimum drag for givin length and volume)
        theta = acos(1 - 2*x/L);
        r = (R/sqrt(pi))* sqrt(theta - sin(2*theta)/2);
    otherwise
        error('noseCone:unknownType','Unknown nose type: %s',type)
end

%Enforcing exact boundary conditions against numerical round offs.
r(1) = 0;
r(end) = R;

Vol = pi*trapz(x, r.^2);
Ab = pi*R^2;
Xn = L - Vol/Ab;
end

