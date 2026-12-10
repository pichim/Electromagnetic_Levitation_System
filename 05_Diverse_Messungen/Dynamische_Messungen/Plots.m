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
    'Schrittantwort_Kugelposition_1_5_zu_2.csv'
    'Schrittantwort_Kugelposition_3_zu_2_5.csv'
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