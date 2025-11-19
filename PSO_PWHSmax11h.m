%function PSO_PWHSmax
clear all
close all
Pb0min=1;
Pb0max=20;
Nwtmin=1;
Nwtmax=20;

Pb0=Pb0min:1:Pb0max; % puissance recue par la batterie a chaque delta T de 10 a 20 avec un pas de 1
Nwt=Nwtmin:Nwtmax; % nombre de turbines de 1 a 10 avec un pas de 1 
%Pelzmax=1:10;
% entries 
N=100;
NN=20;
%   =    wind generation  ========
v=5+2*randn(1,N);% speed of wind with random gaussian
% ====== mh2 demanded generation========
% ====================================================
mh2_demanded=50+20*randn(1,N); % de

for i=1:length(Pb0),
   % for i=1:length(Pelzmax),
    for j=1:length(Nwt),
    %close all
    %[mh2_ht,mh2_elz,THD_measure(i,j)]=THDmaxcapity1(Nwt(j),Pb0(i),v,mh2_demanded,N,NN);
    %plot(mh2_elz);hold on;plot(mh2_demanded,'r');hold on,plot(mh2_ht,'g');hold off
    %THD_measure(i,j)
    %pause
   [THD_measure(i,j)]=THDmaxcapity1(Nwt(j),Pb0(i),v,mh2_demanded,N,NN);
    %[Pelz,mh2_elz,THD_measure(i,j)]=THD(Nwt(j),10,Pelzmax(i));
    %plot(Pelz);pause
    %plot(p_wt)
    %pause(1)
    end    
end
surf(Nwt,Pb0,THD_measure)
minMatrix = min(THD_measure(:));
[row,col] = find(THD_measure==minMatrix);% returns index of solution 
print("methode exhaustive donne pour Nwt   Pb0 et THD_min")
Nwt(col)
Pb0(row)
minMatrix
pause(0.01)
xlabel( 'number of wind turbines nWt')
ylabel( 'pbo')
zlabel('THD')% plot deficit fct



%===================PSO ==============================
%========================================================
%===============================================
% initialisation du module PSO
S=30; % number of swarm particles
Imax=500;% number of maximum allowed iterations
m=2; % input dimension
particles=10+5*randn(m,S); % initialization of the swarm particles

%for i=1:S,
%centres_particle(:,:,i)=Ck+1*randn(m,n);
%end
%cte=1/sqrt(2*pi*sigb);

cte=1;
vitesse_particles=zeros(m,S); % initialization of the corresponding velocities
Pbi_particles=randn(m,S);  % cognitive information initialization
Gb_particles=randn(m,1);   % social information initialization
Pbi_cout=250*ones(S,1);
Gb_cout=250;
gamma=0.1;

Wmax_particles_Nwt=Nwtmax;%10
Wmin_particles_Nwt=Nwtmin;
Wmax_particles_Pb0=Pb0max;
Wmin_particles_Pb0=Pb0min; %2
Vmax_particles_Nwt=2*Wmax_particles_Nwt;
Vmax_particles_Pb0=2*Wmax_particles_Pb0;
Vmax_particles=[Vmax_particles_Nwt;Vmax_particles_Pb0];


%======= phase de convergence du PSO ================================
for k=1:Imax,
    

        for i=1:S,
        Nwt_int=particles(1,i);
        Pb0_int=particles(2,i);
        fct_obj(i)=THDmaxcapity1(Nwt_int,Pb0_int,v,mh2_demanded,N,NN);
            
        if fct_obj(i)<=Pbi_cout(i),
        Pbi_particles(:,i)=particles(:,i);
        Pbi_cout(i)=fct_obj(i);
        end

        end
        
    [X,index]=min(Pbi_cout);
    if X < Gb_cout,
    Gb_cout=X;
    Gb_particles=Pbi_particles(:,index);
    %k
    %Gb_cout
    %pause
    
    end

   Gb_cout_vec(k)=Gb_cout; 
    
 
for i=1:S,
   
    %c1=(0.5-2.5)*k/Imax+2.5;
    %c2=(2.5-0.5)*k/Imax+0.5;
    c1=2;
    c2=2;
    %c1=2.5-2*k/(1*Imax);
    %c2=0.5+2*k/(1*Imax);
    

    xi=rand;
    phi1=rand;
    phi2=rand;

vitesse_particles(:,i)=xi*vitesse_particles(:,i)+c1*phi1*(Pbi_particles(:,i)-particles(:,i));
vitesse_particles(:,i)= vitesse_particles(:,i)+c2*phi2*(Gb_particles-particles(:,i)); 


for l=1:m,
        
        phi_v=rand;
        
        if vitesse_particles(l,i)>Vmax_particles(l),
            vitesse_particles(l,i)=Vmax_particles(l);
        end 
            
        if vitesse_particles(l,i)<-Vmax_particles(l),
            vitesse_particles(l,i)=-Vmax_particles(l);
        end 
            
        %if abs(vitesse_centres(l,j,i))<1e-5,
         if vitesse_particles(l,i)==0,   
             if rand <0.5,
                 vitesse_particles(l,i)=phi_v*gamma*Vmax_particles(l);
             else,
                 vitesse_particles(l,i)=-phi_v*gamma*Vmax_particles(l);
             end
        end

    end
end


      
particles(:,i)=particles(:,i)+ vitesse_particles(:,i);

%for tt=1:n,
%    plot(centres_particle(1,tt,i),centres_particle(2,tt,i),'o');hold on;
%    pause
%end




       
        if particles(1,i)>Wmax_particles_Nwt,
        particles(1,i)=Wmax_particles_Nwt;
        end
        if particles(1,i)<Wmin_particles_Nwt,
        particles(1,i)=Wmin_particles_Nwt;
        end
        
        if particles(2,i)>Wmax_particles_Pb0,
        particles(2,i)=Wmax_particles_Pb0;
        end
        if particles(2,i)<Wmin_particles_Pb0,
        particle(2,i)=Wmin_particles_Pb0;
        end
        
    
end


figure
plot(Gb_cout_vec)
[Gb_particles(1)  Gb_particles(2) Gb_cout]






