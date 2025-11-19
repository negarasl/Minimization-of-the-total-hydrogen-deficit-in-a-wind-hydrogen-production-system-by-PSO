%function [mh2_ht,mh2_elz,THD_measure] = THDmaxcapity1(Nwt,Pb0,v,mh2_demanded,N,NN);
function [THD_measure] = THDmaxcapity1(Nwt,Pb0,v,mh2_demanded,N,NN);
%clear all
%close all
%Pb0=10;
%Nwt=1;
%randn('seed',2);
% parameters 
maxcapacity=50;
eta_ac=0.95;
eta_dc=0.95;
eta_elz=0.75;
HHV=39.44; %(kwh/kg)
vcin=2.8 ; % vcin......vrat .....vcoeff en m/s 
vcoeff=22;% 
vrat=11;% 
alpha=vrat^3-vcin^3;
beta=vcin^3/alpha;
Prat=3.5;% in kw
Pelzmax=25;% kw 
mh2_tan_init=10;% initialisation of tank 

%N=100; % number of time slots/duration of optization processing
%NN=20; % duration of the cycle of charge/discharge for the battery

%== vector of charge/discharge state of the battery =====
cyle_nbre=N/NN;
svec=[ones(1,NN/2) zeros(1,NN/2)];
Sb=kron(ones(1,cyle_nbre), svec); % vector of one charge and dicharge cycle repeated for the entire cycle, indicating charge state of battery 

% entries 
%v=50000*ones(1,N); % vector of the values of wind speed for each time slot
%v=10+2*randn(1,N);% speed of wind with random gaussian
%===== computation of the power produced by one wind turbine =====
p_wt=zeros(1,N);
%formula from article for power of one single turbine
for i=1:length(v),
if v(i)<=vcin | v(i)>=vcoeff,
    p_wt(i)=0;
elseif v(i)<=vrat,
p_wt(i)=Prat*(v(i).^3/alpha-beta);    
else,
    p_wt(i)=Prat;
end
end

% ====================================================
%mh2_demanded=1000+200*randn(1,N); % demanded quantity of hydrogen gaussian variable with mean 1000 and standard deviation 200


PWT=Nwt*p_wt; % ==== total power production by all turbines where Nwt is parameter of the fct
Pb_wt=Sb.*Pb0; % power from WT to battery
Pb_t=(1-Sb)*Pb0; % power from battery to electrolyzer sb=0 when discharging and sb=1 when charging

for t=1:N,
    Pelz(t)=Pelzmax;
    diff=PWT(t)-Pb_t(t);%% excess power after Wt gives power to battery
if diff<=Pelzmax,
    Pelz(t)=diff;% if some excess power remaining give it to electrolyzer 
end
end

% ===== h2 qte produced by electrolyzer formula from article 
mh2_elz=(Pelz*eta_ac+Pb_t*eta_dc)*eta_elz*eta_dc*240;%delta t =10j
mh2_elz=mh2_elz/HHV;
%==== h2 qte stored in the tank formula from article
mh2_ht(1)=mh2_tan_init;
for t=2:N,
    % difference between demanded and produced mass by electrolyzer
    diff_mh2(t)=mh2_elz(t)-mh2_demanded(t);
    if diff_mh2(t)>=0, 
       % have_we the capacity of storage 
       mh2_ht_pred(t)=mh2_ht(t-1) + diff_mh2(t);
       if mh2_ht_pred(t)<=maxcapacity,
       mh2_ht(t)=mh2_ht_pred(t);
       else, 
           mh2_ht(t)=mh2_ht(t-1);
       end
    else,
        mh2_ht(t)=mh2_ht(t-1);
    end
end
        
  %mh2_ht(t)=min(mh2_ht(t-1)+(mh2_elz(t)-mh2_demanded(t)), maxcapacity);
%quantity of hydrogen supplied to grid
mh2_supplied=mh2_elz+mh2_ht;

norm_coeff=sum(mh2_demanded);
THD_measure=sum(abs(mh2_demanded-mh2_supplied))/norm_coeff; % TOTAL HYDROGEN DEFICIT FORMULA
%THD_measure=sum(mh2_demanded-mh2_supplied)/norm_coeff;

    


