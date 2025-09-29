%scissors=1,paper=2,rock=3
clc,clear all
rng('shuffle'); 
tic
L=300;
Mt_learning=500;
Mt_practice=1500;
M0=3*10^-4;
V_up=2;
Rs=0.5;
Rw=2;
alpha1=0.1;  
gamma1=0.9;  
epsilonQ=0.01; 
N_step=10;

N=L^2;
xxyy=[0,-1;-1,0;1,0;0,1];
Sel=[0,0,0,0;1,1,1,0;2,0,2,2;3,3,0,3];


N_action=7;

epsilon0=N*M0*2;


BIO=randi(4,L,L)-1;
Bio=zeros(L+2);
B=zeros(L,L,Mt_practice);


%Q初始化
Q1=rand(15,N_action);
Q2=rand(15,N_action);
Q3=rand(15,N_action);
ss=[1,2,3,4,5;
    6,7,8,9,0;
    10,11,12,0,0;
    13,14,0,0,0;
    15,0,0,0,0];%状态判断


A1=zeros(1,15);
A2=zeros(1,15);
A3=zeros(1,15);

bt=zeros(4,Mt_practice);

%learning stage
for ii=1:Mt_learning
    Bio=[BIO(L,:);BIO;BIO(1,:)];
    Bio=[Bio(:,L),Bio,Bio(:,1)];
    A=ones(L)*4;%动作初始化
    S=zeros(L);%状态初始化



    for x=2:L+1
        for y=2:L+1
            a=x-1;b=y-1;
            if Bio(x,y)==1
                %判断状态
                paper=(Bio(x-1,y)==2)+(Bio(x+1,y)==2)+(Bio(x,y-1)==2)+(Bio(x,y+1)==2)+1;
                rock=(Bio(x-1,y)==3)+(Bio(x+1,y)==3)+(Bio(x,y-1)==3)+(Bio(x,y+1)==3)+1;
                S(a,b)=ss(paper,rock);
                %判断动作

                A(a,b) = randi(N_action);

            elseif Bio(x,y)==2
                %判断状态
                rock=(Bio(x-1,y)==3)+(Bio(x+1,y)==3)+(Bio(x,y-1)==3)+(Bio(x,y+1)==3)+1;
                scissors=(Bio(x-1,y)==1)+(Bio(x+1,y)==1)+(Bio(x,y-1)==1)+(Bio(x,y+1)==1)+1;
                S(a,b)=ss(rock,scissors);
                %判断动作

                A(a,b) = randi(N_action);

            elseif Bio(x,y)==3
                %判断状态
                
                scissors=(Bio(x-1,y)==1)+(Bio(x+1,y)==1)+(Bio(x,y-1)==1)+(Bio(x,y+1)==1)+1;
                paper=(Bio(x-1,y)==2)+(Bio(x+1,y)==2)+(Bio(x,y-1)==2)+(Bio(x,y+1)==2)+1;
                S(a,b)=ss(scissors,paper);
                %判断动作

                A(a,b) = randi(N_action);

            end
        end
    end


    R=zeros(L,L);%奖励初始化
    for step=1:N_step
        j=0;
        while j<=N
            %随机选取个体
            geti=randi(L^2);
            x=ceil(geti/L);y=geti-L*(x-1);
            if BIO(x,y)~=0

                %判断邻居
                neighbor=randi(4);
                x1=x+xxyy(neighbor,1);
                y1=y+xxyy(neighbor,2);
                if x1==0
                    x1=L;
                end
                if x1>L
                    x1=1;
                end
                if y1>L
                    y1=1;
                end
                if y1==0
                    y1=L;
                end

                ra=rand;

                epsilon=epsilon0*exp((A(x,y)-4+A(x1,y1)-4)/2*V_up);
                %判断选择、繁殖、迁移（交换）
                if ra<(1/(epsilon+2))

                    %选择
                    last=BIO(x1,y1);
                    BIO(x1,y1)=Sel(BIO(x1,y1)+1,BIO(x,y)+1);
                    %判断奖励
                    if last~=0&&BIO(x1,y1)==0
                        S(x1,y1)=0;
                        j=j+1;
                        if S(x,y)~=0
                            R(x,y)=R(x,y)+Rw;
                        end
                    end

                elseif  ra>=(1/(epsilon+2)) && ra<(2/(epsilon+2))

                    %繁殖

                    if BIO(x1,y1)==0
                        A(x1,y1)=A(x,y);
                        BIO(x1,y1)=BIO(x,y);
                        j=j+1;
                    end


                else

                    %迁移（交换）
                    j=j+1;
                    a1=BIO(x,y);
                    b1=BIO(x1,y1);
                    BIO(x,y)=b1;
                    BIO(x1,y1)=a1;



                    a3=R(x,y);
                    b3=R(x1,y1);
                    R(x,y)=b3;
                    R(x1,y1)=a3;

                    a4=S(x,y);
                    b4=S(x1,y1);
                    S(x,y)=b4;
                    S(x1,y1)=a4;
                    a5=A(x,y);
                    b5=A(x1,y1);
                    A(x,y)=b5;
                    A(x1,y1)=a5;


                end
            end
        end
    end

    Q1_old=Q1;
    Q2_old=Q2;
    Q3_old=Q3;
    Q1=zeros(15,N_action);
    Q2=zeros(15,N_action);
    Q3=zeros(15,N_action);
    t1=zeros(15,N_action);
    t2=zeros(15,N_action);
    t3=zeros(15,N_action);
    Bio=[BIO(L,:);BIO;BIO(1,:)];
    Bio=[Bio(:,L),Bio,Bio(:,1)];
    for x=2:L+1
        for y=2:L+1
            a=x-1;b=y-1;
            if S(a,b)~=0
                if Bio(x,y)==1
                    %判断状态
                    paper=(Bio(x-1,y)==2)+(Bio(x+1,y)==2)+(Bio(x,y-1)==2)+(Bio(x,y+1)==2)+1;
                    rock=(Bio(x-1,y)==3)+(Bio(x+1,y)==3)+(Bio(x,y-1)==3)+(Bio(x,y+1)==3)+1;
                    S_new=ss(paper,rock);
                    Q1(S(a,b),A(a,b))=Q1(S(a,b),A(a,b))+(1-alpha1)*Q1_old(S(a,b),A(a,b))...
                        +alpha1*(R(a,b)+Rs)+alpha1*gamma1*max(Q1_old(S_new,:));
                    t1(S(a,b),A(a,b))=t1(S(a,b),A(a,b))+1;
                elseif Bio(x,y)==2
                    %判断状态
                    
                    rock=(Bio(x-1,y)==3)+(Bio(x+1,y)==3)+(Bio(x,y-1)==3)+(Bio(x,y+1)==3)+1;
                    scissors=(Bio(x-1,y)==1)+(Bio(x+1,y)==1)+(Bio(x,y-1)==1)+(Bio(x,y+1)==1)+1;
                    S_new=ss(rock,scissors);
                    Q2(S(a,b),A(a,b))=Q2(S(a,b),A(a,b))+(1-alpha1)*Q2_old(S(a,b),A(a,b))...
                        +alpha1*(R(a,b)+Rs)+alpha1*gamma1*max(Q2_old(S_new,:));
                    t2(S(a,b),A(a,b))=t2(S(a,b),A(a,b))+1;
                elseif Bio(x,y)==3
                    %判断状态
                    
                    scissors=(Bio(x-1,y)==1)+(Bio(x+1,y)==1)+(Bio(x,y-1)==1)+(Bio(x,y+1)==1)+1;
                    paper=(Bio(x-1,y)==2)+(Bio(x+1,y)==2)+(Bio(x,y-1)==2)+(Bio(x,y+1)==2)+1;
                    S_new=ss(scissors,paper);
                    Q3(S(a,b),A(a,b))=Q3(S(a,b),A(a,b))+(1-alpha1)*Q3_old(S(a,b),A(a,b))...
                        +alpha1*(R(a,b)+Rs)+alpha1*gamma1*max(Q3_old(S_new,:));
                    t3(S(a,b),A(a,b))=t3(S(a,b),A(a,b))+1;
                end
            end
        end
    end
    
    t1=repmat(max(t1,[],2),1,N_action);
    t2=repmat(max(t2,[],2),1,N_action);
    t3=repmat(max(t3,[],2),1,N_action);
    Q1=Q1./t1;
    Q2=Q2./t2;
    Q3=Q3./t3;
    Q1(t1==0)=Q1_old(t1==0);
    Q2(t2==0)=Q2_old(t2==0);
    Q3(t3==0)=Q3_old(t3==0);



end

%practice stage
for ii=1:Mt_practice
    Bio=[BIO(L,:);BIO;BIO(1,:)];
    Bio=[Bio(:,L),Bio,Bio(:,1)];
    A=ones(L)*4;%动作初始化
    S=zeros(L);%状态初始化
    for si=1:15
        a1=find (Q1(si,:) == max(Q1(si,:)));
        A1(si)=a1(randi(length(a1)));
        a2=find (Q2(si,:) == max(Q2(si,:)));
        A2(si)=a2(randi(length(a2)));
        a3=find (Q3(si,:) == max(Q3(si,:)));
        A3(si)=a3(randi(length(a3)));
    end

    for x=2:L+1
        for y=2:L+1
            a=x-1;b=y-1;
            if Bio(x,y)==1
                %判断状态
                paper=(Bio(x-1,y)==2)+(Bio(x+1,y)==2)+(Bio(x,y-1)==2)+(Bio(x,y+1)==2)+1;
                rock=(Bio(x-1,y)==3)+(Bio(x+1,y)==3)+(Bio(x,y-1)==3)+(Bio(x,y+1)==3)+1;
                S(a,b)=ss(paper,rock);
                %判断动作

                A(a,b)=A1(S(a,b));

            elseif Bio(x,y)==2
                %判断状态
                rock=(Bio(x-1,y)==3)+(Bio(x+1,y)==3)+(Bio(x,y-1)==3)+(Bio(x,y+1)==3)+1;
                scissors=(Bio(x-1,y)==1)+(Bio(x+1,y)==1)+(Bio(x,y-1)==1)+(Bio(x,y+1)==1)+1;
                S(a,b)=ss(rock,scissors);
                %判断动作

                A(a,b)=A2(S(a,b));

            elseif Bio(x,y)==3
                %判断状态
                scissors=(Bio(x-1,y)==1)+(Bio(x+1,y)==1)+(Bio(x,y-1)==1)+(Bio(x,y+1)==1)+1;
                paper=(Bio(x-1,y)==2)+(Bio(x+1,y)==2)+(Bio(x,y-1)==2)+(Bio(x,y+1)==2)+1;
                S(a,b)=ss(scissors,paper);
                %判断动作

                A(a,b)=A3(S(a,b));

            end
        end
    end



    for step=1:N_step
        j=0;
        while j<=N
            %随机选取个体
            geti=randi(L^2);
            x=ceil(geti/L);y=geti-L*(x-1);
            if BIO(x,y)~=0

                %判断邻居
                neighbor=randi(4);
                x1=x+xxyy(neighbor,1);
                y1=y+xxyy(neighbor,2);
                if x1==0
                    x1=L;
                end
                if x1>L
                    x1=1;
                end
                if y1>L
                    y1=1;
                end
                if y1==0
                    y1=L;
                end

                ra=rand;

                epsilon=epsilon0*exp((A(x,y)-4+A(x1,y1)-4)/2*V_up);
                %判断选择、繁殖、迁移（交换）
                if ra<(1/(epsilon+2))

                    %选择
                    last=BIO(x1,y1);
                    BIO(x1,y1)=Sel(BIO(x1,y1)+1,BIO(x,y)+1);
                    %判断奖励
                    if last~=0&&BIO(x1,y1)==0
                        S(x1,y1)=0;
                        j=j+1;

                    end

                elseif  ra>=(1/(epsilon+2)) && ra<(2/(epsilon+2))

                    %繁殖

                    if BIO(x1,y1)==0
                        A(x1,y1)=A(x,y);
                        BIO(x1,y1)=BIO(x,y);
                        j=j+1;
                    end


                else

                    %迁移（交换）
                    j=j+1;
                    a1=BIO(x,y);
                    b1=BIO(x1,y1);
                    BIO(x,y)=b1;
                    BIO(x1,y1)=a1;

                    a4=S(x,y);
                    b4=S(x1,y1);
                    S(x,y)=b4;
                    S(x1,y1)=a4;

                    a5=A(x,y);
                    b5=A(x1,y1);
                    A(x,y)=b5;
                    A(x1,y1)=a5;


                end
            end
        end
    end





    B(:,:,ii)=BIO;


    b=tabulate(BIO(:));
    bt(:,ii)=b(:,2);


end
toc




figure
plot(N_step:N_step:Mt_practice*N_step,bt(1,1:Mt_practice)./N,'k',N_step:N_step:Mt_practice*N_step,bt(2,1:Mt_practice)./N,'g',...
    N_step:N_step:Mt_practice*N_step,bt(3,1:Mt_practice)./N,'b',N_step:N_step:Mt_practice*N_step,bt(4,1:Mt_practice)./N,'r')
legend('empty sites','A','B','C')
xlabel('t','FontSize',12)
ylabel('\rho_i','FontSize',14,'Rotation', 0,'FontWeight','bold')

