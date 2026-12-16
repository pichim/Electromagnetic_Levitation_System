%% Vorbereitung
clear;
close all;
clc;

ordner = fileparts(mfilename('fullpath'));
mmProEinheit = 10;  % CSV-Sollwert 3 entspricht 30 mm

blau   = [0.00 0.35 0.65];
orange = [0.84 0.33 0.08];
grau   = [0.25 0.25 0.25];

% CSV-Spalten: Zeit, Sollstrom, Iststrom, Sollposition, Istposition
lesen = @(name) readmatrix(fullfile(ordner, name), ...
    'Delimiter', ',', 'NumHeaderLines', 1);

%% Schwebung bei 30 mm mit und ohne Störung
ohne = lesen('Schwebung_bei_30.csv');
mit  = lesen('Schwebung_bei_30_störung.csv');

fehlerOhne = mmProEinheit * (ohne(:,5) - ohne(:,4));
fehlerMit  = mmProEinheit * (mit(:,5)  - mit(:,4));

figure('Name', 'Schwebung bei 30 mm', 'Color', 'w');
layout = tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
title(layout, 'Schwebung bei 30 mm mit und ohne Störung');

axPosition = nexttile;
plot(ohne(:,1), fehlerOhne, 'Color', blau, 'LineWidth', 1.1);
hold on;
plot(mit(:,1), fehlerMit, 'Color', orange, 'LineWidth', 1.0);
yline(0, '--', 'Color', grau, 'HandleVisibility', 'off');
ylabel('Abweichung vom Sollwert (mm)');
legend('Ohne Störung', 'Mit Störung', 'Location', 'best');
grid on;

axStrom = nexttile;
plot(ohne(:,1), ohne(:,3), 'Color', blau, 'LineWidth', 1.1);
hold on;
plot(mit(:,1), mit(:,3), 'Color', orange, 'LineWidth', 1.0);
ylabel('Iststrom (A)');
xlabel('Zeit (s)');
grid on;

linkaxes([axPosition, axStrom], 'x');
xlim(axStrom, [0 10]);

%% Sprungantworten der Kugelposition
dateien = {
    'Schrittantwort_Kugelposition_1_5_zu_3.csv'
    'Schrittantwort_Kugelposition_3_zu_1_5.csv'
};

titel = {
    'Sollwertsprung von 15 auf 20 mm'
    'Sollwertsprung von 30 auf 25 mm'
};

for k = 1:numel(dateien)
    daten = lesen(dateien{k});

    sollPosition = mmProEinheit * daten(:,4);
    istPosition  = mmProEinheit * daten(:,5);

    sprungIndex = find(diff(sollPosition) ~= 0, 1, 'first') + 1;
    zeit = daten(:,1) - daten(sprungIndex,1);

    figure('Name', titel{k}, 'Color', 'w');
    layout = tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(layout, titel{k});

    axPosition = nexttile;
    plot(zeit, istPosition, 'Color', blau, 'LineWidth', 1.3);
    hold on;
    stairs(zeit, sollPosition, '--', 'Color', grau, 'LineWidth', 1.1);
    xline(0, ':', 'HandleVisibility', 'off');
    ylabel('Luftspalt (mm)');
    legend('Istwert', 'Sollwert', 'Location', 'best');
    grid on;

    axStrom = nexttile;
    plot(zeit, daten(:,3), 'Color', blau, 'LineWidth', 1.2);
    hold on;
    plot(zeit, daten(:,2), '--', 'Color', grau, 'LineWidth', 1.1);
    xline(0, ':', 'HandleVisibility', 'off');
    ylabel('Spulenstrom (A)');
    xlabel('Zeit relativ zum Sollwertsprung (s)');
    legend('Iststrom', 'Sollstrom', 'Location', 'best');
    grid on;

    linkaxes([axPosition, axStrom], 'x');
    xlim(axStrom, [zeit(1), zeit(end)]);
end


%% Sprungantworten Vergleich mit Simulationsmodell
% System ---------------------------------------------
s = tf('s');
G_Kugel_m_pro_A = -7.90 / (s^2 - 969.30);
cmProMeter = 100;
gainStellwertZuStrom = -1;
G_Stromregelkreis_ideal = tf(1);

G = cmProMeter * gainStellwertZuStrom ...
    * G_Stromregelkreis_ideal * G_Kugel_m_pro_A ;

% Spule
R = 3.3;
L = 0.25;
G_spule = 1 / (R + L*s);
Kp_i = 150;
Tn_i = 1 / (2*pi * 200);
Ki_i = Kp_i/Tn_i;
Ci = Kp_i + Ki_i/s;
L_i = Ci*G_spule;
T_i = feedback(L_i,1);

% Filter ------------------------------------------------
T_Sollwert = 0.15;     % s, PT1 Stufe 1 vor der Soll-Ist-Subtraktion
T_Fehler   = 0.000318; % s, PT1 Stufe 2 zwischen Höhenfehler und PID

F_Sollwert = 1 / (1 + T_Sollwert*s);
F_Fehler   = 1 / (1 + T_Fehler*s);
% Regler ------------------------------------------------------
Kp = 2.89;
Ki = 8.66;
Kd = 0.0935;
Tf = 0.00556;  % s, Zeitkonstante des internen D-Filters
Kf = 1/Tf;     % D-Filterkoeffizient des PLECS-Blocks

C_P = tf(Kp);
C_I = Ki/s;
F_D = 1/(1 + Tf*s);
C_D = Kd*s * F_D;

C_PID = C_P + C_I + C_D;

L = C_PID * G * F_Fehler;
T_pos = feedback(L,1) * F_Sollwert;

% T_pos = L/(1+L) * F_Sollwert;
% 

% Messdaten und Simulation vergleichen
dateien = {
    'Schrittantwort_Kugelposition_1_5_zu_3.csv'
    'Schrittantwort_Kugelposition_3_zu_1_5.csv'
};

titel = {
    'Sollwertsprung von 15 auf 30 mm'
    'Sollwertsprung von 30 auf 15 mm'
};


figure('Name', 'Messung und Simulation', 'Color', 'w');

layout = tiledlayout(2, 2, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');

for k = 1:numel(dateien)

    daten = lesen(dateien{k});

    sollPosition = mmProEinheit * daten(:,4);
    istPosition  = mmProEinheit * daten(:,5);

    sprungIndex = find(diff(sollPosition) ~= 0, 1, 'first') + 1;
    zeit = daten(:,1) - daten(sprungIndex,1);

    % Simulation
    zeitSim = zeit - zeit(1);

    sollwertAnfang = mean(sollPosition(1:sprungIndex-1));
    istwertAnfang = mean(istPosition(1:sprungIndex-1));

    uSim = sollPosition - sollwertAnfang;

    ySim = lsim(T_pos, uSim, zeitSim);
    ySim = ySim + istwertAnfang;

    % ---------------------------------------------
    % Oben/unten links: Position
    % ---------------------------------------------
    axPosition = nexttile(k);

    plot(zeit, istPosition, ...
        'Color', blau, 'LineWidth', 1.3);
    hold on;

    plot(zeit, ySim, ...
        'r--', 'LineWidth', 1.5);

    stairs(zeit, sollPosition, ...
        '--', 'Color', grau, 'LineWidth', 1.1);

    xline(0, ':', 'HandleVisibility', 'off');

    title(titel{k});
    ylabel('Luftspalt (mm)');
    xlabel('Zeit (s)');

    legend('Gemessen', 'Simulation', 'Sollwert', ...
        'Location', 'best');

    grid on;

    % ---------------------------------------------
    % Oben/unten rechts: Strom
    % ---------------------------------------------
    axStrom = nexttile(k+2);

    plot(zeit, daten(:,3), ...
        'Color', blau, 'LineWidth', 1.2);
    hold on;

    plot(zeit, daten(:,2), ...
        '--', 'Color', grau, 'LineWidth', 1.1);

    xline(0, ':', 'HandleVisibility', 'off');

    title('Spulenstrom');
    ylabel('Spulenstrom (A)');
    xlabel('Zeit (s)');

    legend('Iststrom', 'Sollstrom', ...
        'Location', 'best');

    grid on;

    linkaxes([axPosition, axStrom], 'x');

end

title(layout, 'Vergleich von Messung und Simulation');
