% Clear workspace and command window
clear; clc; close all;
s = tf('s');

set(groot, 'defaultAxesFontSize', 13);
set(groot, 'defaultLegendFontSize', 12);
set(groot, 'defaultLineLineWidth', 1.5);

%% Controller and model
Kp = 150;
Tn = 1 / (2*pi * 200);
Ki = Kp/Tn;
Ci = Kp + Ki/s;

L_spule = 0.25;
R = 3.3;
G_mod = 1/(L_spule*s + R);
L_mod = G_mod * Ci;
T_mod = feedback(L_mod,1);

% figure('Name', 'Schrittantwort Stromregler', 'Color', 'w');
% step(T_mod)
% grid on

%%
% 1. Load CSV data
filename = 'step_Spule_05_15.csv';
data = readtable(filename, 'VariableNamingRule', 'preserve');
Offset = 0.5;

% 2. Extract columns
t = data.("Time / s");
U = data.("K_U_I")-Offset;
current = data.("Sum")-Offset;
difference = data.("Subtract2");
PI_out = data.("Continuous PID Controller3")-Offset*R;

% Simulate model response for the measured input U over time t
y_mod = lsim(T_mod, U, t);

% Plot signals
figure('Name', 'Step Spule Measurement', 'Color', 'w');

subplot(2, 1, 1);
plot(t, U, 'LineWidth', 1.5, 'DisplayName', 'Eingang (Soll)');
hold on;
plot(t, current, 'LineWidth', 1.5, 'DisplayName', 'Spulenstrom (Messung)');
plot(t, y_mod, '--', 'LineWidth', 1.5, 'DisplayName', 'Modell');
hold off;
grid on;
ylabel('Strom [A]');
legend('Location', 'best');

subplot(2, 1, 2);
plot(t, PI_out, 'LineWidth', 1.5, 'DisplayName', 'Stellgroesse');
grid on;
xlabel('Time / s');
ylabel('Amplitude');
legend('Location', 'best');