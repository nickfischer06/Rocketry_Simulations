function CD0 = aeroDrag(Lnose,Lbody,Dbody,finAera,finN,~,v,altitude_m)

[rho,~,T,~] = rocketAtmosphere(altitude_m);

%Sutherland's law for dynamic viscosity
mu = 1.716e-5 * (T/273.15)^1.5 * (273.15+110.4)/(T+110.4);

Re = rho*max(v,1)*(Lnose+Lbody)/mu;
Cf = 0.455/(log10(Re))^2.58; %turbulent flat-plate friction coeff

wettedNoseBody = pi*Dbody*(0.5*Lnose+Lbody); %nose aprrox as half cylinder
wettedFins = 2*finAera*finN;

Sref = pi*(Dbody/2)^2;

CDfriction = Cf*(wettedNoseBody + wettedFins)/Sref * 1.05; %Includes 5% interference factor
CDbase = 0.12; %standard base drag coefficient, flat aft end (no boat-tail)

CD0 = CDfriction+CDbase;
end