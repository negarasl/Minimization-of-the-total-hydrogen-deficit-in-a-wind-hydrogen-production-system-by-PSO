clc;
clear;
close all;

%% Problem Definition

global NFE;


 

CostFunction=@(x1,x2, x3) THDmaxcapity(x1,x2);    %Cost FunctionnVar=model.N;   % Number of Decision Variables

%x1 is Nwt
%x2 is Pb0
nVar=2;                         %Number Of Decision Variables

VarSize=[1 nVar];    % Size of Decision Variables Matrix

VarMin1=1;                     %Lower Bound of Variable1
VarMax1=10;                      %Upper BOund of Variable1

VarMin2=1;                     %Lower Bound of Variable2
VarMax2=20;                      %Upper BOund of Variable2


MaxIt=10;  % Maximum number of Iterations

nPop=10;    % population size (Swarm size)

w=1;        % Inertia Weight
wdamp=0.99;    % Inertia Weight Damping
c1=2;       % Personal learning coefficient
c2=2;       % Global learning coefficient

%Constriction Coefficients
%phi1=2.05;
%phi2=2.05;
%phi=phi1+phi2;
%chi=2/(phi-2+sqrt(phi^2-4*phi));
%w=chi;
%wdamp=1;
%c1=chi*phi1;
%c2=chi*phi2;

% Velocity Limits
VelMax1=0.1*(VarMax1-VarMin1);
VelMin1=-VelMax1;

%VelMax2=0.1*(VarMax2-VarMin2);
%VelMin2=-VelMax2;

%% Initialization
data1=load('results.csv');
empty_particle.Position1=[];
%empty_particle.Position2=[];

empty_particle.Cost=[];
empty_particle.Velocity1=[];
%empty_particle.Velocity2=[];
empty_particle.Best.Position1=[];
%empty_particle.Best.Position2=[];
empty_particle.Best.Cost=[];

Particle=repmat(empty_particle,nPop,1);

GlobalBest.Cost=inf;

for i=1:nPop
    
    Particle(i).Position1=[data1(i,1),data1(i,2)];
    Particle(i).Position1
    %Particle(i).Position2=data1(i,2);
    
    Particle(i).Velocity1=zeros(VarSize);
    %Particle(i).Velocity2=zeros(VarSize);
    
    Particle(i).Cost=data1(i,3);
    
    Particle(i).Best.Position1=Particle(i).Position1;
    %Particle(i).Best.Position2=Particle(i).Position2;
    Particle(i).Best.Cost=Particle(i).Cost;
    
    if Particle(i).Best.Cost<GlobalBest.Cost
         
        GlobalBest.Cost=Particle(i).Best.Cost;
        GlobalBest.Position1=Particle(i).Best.Position1;
        %GlobalBest.Position2=Particle(i).Best.Position2;
        
    end
    
    
end

BestCost=zeros(MaxIt,1);

%% PSO Main Loop

for it=1:MaxIt
    
    for i=1:nPop
        
        % update velocity
        Particle(i).Velocity1=w*Particle(i).Velocity1...
            +c1*rand(VarSize).*(Particle(i).Best.Position1-Particle(i).Position1)...
            +c2*rand(VarSize).*(GlobalBest.Position1-Particle(i).Position1);
        Particle(i).Velocity1
        % Particle(i).Velocity2=w*Particle(i).Velocity2...
           % +c1*rand(VarSize).*(Particle(i).Best.Position2-Particle(i).Position2)...
           % +c2*rand(VarSize).*(GlobalBest.Position2-Particle(i).Position2);
         %Particle(i).Velocity2
        % Apply Velocity Limits
        
        %Particle(i).Velocity1=max(Particle(i).Velocity1,VelMin1);
        %Particle(i).Velocity1=min(Particle(i).Velocity1,VelMax1);
        
        %Particle(i).Velocity2=max(Particle(i).Velocity2,VelMin2);
        %Particle(i).Velocity2=min(Particle(i).Velocity2,VelMax2);
        
        % update position
        Particle(i).Position1=Particle(i).Position1+Particle(i).Velocity1;
        %Particle(i).Position2=Particle(i).Position2+Particle(i).Velocity2;
        % Apply Position Limits
        
        Particle(i).Position1=max(Particle(i).Position1,VarMin1);
        Particle(i).Position1=min(Particle(i).Position1,VarMax1);
        
        %Particle(i).Position2=max(Particle(i).Position2,VarMin2);
        %Particle(i).Position2=min(Particle(i).Position2,VarMax2);
        
        %Evaluation
        Particle(i).Cost=CostFunction(Particle(i).Position1(1),Particle(i).Position1(2) );
        
        % update personal best
        if Particle(i).Cost<Particle(i).Best.Cost
        
            Particle(i).Best.Cost=Particle(i).Cost;
            Particle(i).Best.Position1=Particle(i).Position1;
            %Particle(i).Best.Position2=Particle(i).Position2;
        end
        
        % update global best
        if Particle(i).Best.Cost<GlobalBest.Cost
           
            GlobalBest=Particle(i).Best;
            
        end
      
    end

BestCost(it)=GlobalBest.Cost;
nfe(it)=NFE;

disp(['Iteration' num2str(it) 'BestCost=' num2str(BestCost(it))]);
    w=w*wdamp;
BestCost
nfe
end

%% Results

figure;
plot(nfe,BestCost,'lineWidth',2);
%semilogy(BestCost,'lineWidth',2);

xlabel('NFE');
ylabel('Best Cost');
