%%
clear; close all; clc;
s = tf('s');
set(groot, 'DefaultLineLineWidth', 1.5);

%%
L_Spule = 0.25; %H
R_Spule = 3.3; %Ohm
Tt = 1e-3;
G_Spule = 1 / (L_Spule*s + R_Spule);
%G_Kugel = 8.467 / (s^2 - 963.66);
G_Kugel = 7.9/(s^2-969.3);
C_Spule = (100*s + 1.257e5)/s;
G = G_Kugel; % G_Spule;% * exp(-Tt*s);

T_lead = 10 / (2*pi*20);
a = 0.25;

kp =2;
Tn = 50;
ki = kp/Tn;
Tp = 1/500;
k0 = db2mag(9);


C_Lead = (T_lead*s + 1) / (a*T_lead*s+1);
C_Pi = kp + ki/s;
C_T2 = 1 / (Tp*s + 1)^2;

C = k0 * C_Lead * C_Pi * C_T2;
%load('Regler/C_Pos_Lead.mat')
L = C*G;
T = L/(1+L);
%controlSystemDesigner('rlocus',G,C)
[num, den] = tfdata(C, 'v');
disp("num: [" + strjoin(string(num), " ") + "]");
disp("denum: [" + strjoin(string(den), " ") + "]");

%%
opts = bodeoptions;
opts.PhaseWrapping = 'on';          % Wrapping aktivieren
opts.PhaseWrapping
anch = -360;    % Phase wird in [-360°, 0°) gehalten

figure(1)
bode(C)
grid on

%%
figure(2)
pzmap(T)
legend('G', 'C')
grid on

%%
figure(3)
bode(G, L, T, opts)
legend('G', 'L', 'T')
grid on
title('Open Loop')


%% Regler Final
kp = 2.89
ki = 8.66
kd = 0.0935
kf = 0.00556
Tp = 1/(2*pi*500);
Tvor = 0.15;
F = 1/(Tvor*s + 1);

C_Tp = 1 / (Tp*s+1);
C = kp + ki/s + kd*s/(kf*s+1);


%controlSystemDesigner(G*C_Tp, C)