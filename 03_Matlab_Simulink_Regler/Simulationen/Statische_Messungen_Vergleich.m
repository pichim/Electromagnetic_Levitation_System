close all; clc; clear;
set(groot, 'DefaultLineLineWidth', 1.5);

%% Messwerte
% Reihenfolge der Luftspalte: 20, 30, 40, 50, 60 mm.
Distances = [repmat(20, 1, 6), repmat(30, 1, 6), repmat(40, 1, 6), ...
             repmat(50, 1, 5), repmat(60, 1, 5)];

Current = [0.5, 0.8, 1, 1.25, 1.5, 2, ...
           0.5, 1, 1.5, 2, 2.5, 3, ...
           1, 1.5, 2, 3, 4, 5, ...
           2, 3, 4, 4.5, 5, ...
           3, 3.5, 4, 4.5, 5];

magn_flux = [42.7, 62, 73.5, 90.3, 104.5, 135.9, ...
             23.7, 42.2, 61.1, 78.4, 95.9, 109.7, ...
             24.5, 37, 46.4, 72.7, 89.2, 102.1, ...
             28.5, 40, 53.5, 57.5, 62.5, ...
             31, 33.3, 36.6, 39, 40];

weight = [1.65, 11.43, 25.51, 38.13, 54.6, 95.8, ...
          3.1, 10.42, 22.5, 38.53, 58.29, 81.12, ...
          4.31, 8.62, 15.1, 32.2, 50.8, 68.9, ...
          6.4, 13.59, 21, 25.3, 29.3, ...
          6.22, 7.8, 9.82, 11.69, 13.41];

magn_force = weight * 9.81 / 1000;  % Waagenanzeige [g] in Kraft [N]

gapMess = Distances(:);
stromMess = Current(:);
kraftMess = magn_force(:);

%% FEMM-Simulation aus CSV laden
skriptOrdner = fileparts(mfilename('fullpath'));
csvPfad = fullfile(skriptOrdner, 'kraftkennfeld(2).csv');

if ~isfile(csvPfad)
    csvPfad = fullfile(skriptOrdner, 'kraftkennfeld.csv');
end
if ~isfile(csvPfad)
    error('Lege kraftkennfeld(2).csv oder kraftkennfeld.csv neben das MATLAB-Skript.');
end

spalten = {'gap_mm', 'current_a', 'magnetic_force_z_n'};
optionen = detectImportOptions(csvPfad, 'Delimiter', ';', 'Encoding', 'UTF-8');

if ~all(ismember(spalten, optionen.VariableNames))
    error('In der FEMM-CSV fehlen Spalten. Erwartet: %s.', strjoin(spalten, ', '));
end

optionen.SelectedVariableNames = spalten;
optionen = setvartype(optionen, spalten, 'double');
simulation = readtable(csvPfad, optionen);

gueltig = all(isfinite(simulation{:, spalten}), 2);
gapSim = simulation.gap_mm(gueltig);
stromSim = simulation.current_a(gueltig);
kraftSim = simulation.magnetic_force_z_n(gueltig);

%% Interpolation der Kennfelder
farbMess = [0.78, 0.22, 0.16];
farbSim = [0.10, 0.40, 0.68];

Fmess = scatteredInterpolant(gapMess, stromMess, kraftMess, 'natural', 'none');
Fsim = scatteredInterpolant(gapSim, stromSim, kraftSim, 'linear', 'none');

%% Abbildung 1: Kraftkennfeld der Messung
zeichneKennfeld(1, 'Kraftkennfeld der Messung', ...
                gapMess, stromMess, kraftMess, Fmess, farbMess);

%% Abbildung 2: Magnetkraft und Flussdichte
figure(2);
scatter(magn_force, magn_flux, 36, farbMess, 'x');
grid on;
title('Magnetkraft und magnetische Flussdichte');
xlabel('Magnetkraft [N]');
ylabel('Magnetische Flussdichte [mT]');

%% Abbildung 3: Kraftkennfeld der FEMM-Simulation
zeichneKennfeld(3, 'Kraftkennfeld der FEMM-Simulation', ...
                gapSim, stromSim, kraftSim, Fsim, farbSim);

%% Abweichung an den gemessenen Arbeitspunkten
kraftSimAmMesspunkt = Fsim(gapMess, stromMess);
vergleichbar = isfinite(kraftSimAmMesspunkt);

if ~any(vergleichbar)
    error('Kein Messpunkt liegt im Bereich des FEMM-Kennfelds.');
end

abweichung_N = kraftSimAmMesspunkt - kraftMess;
abweichung_pct = nan(size(kraftMess));
mitBezugswert = vergleichbar & (kraftMess ~= 0);
abweichung_pct(mitBezugswert) = ...
    100 * abweichung_N(mitBezugswert) ./ kraftMess(mitBezugswert);

Vergleich = table(gapMess, stromMess, kraftMess, kraftSimAmMesspunkt, ...
                  abweichung_N, abweichung_pct, 'VariableNames', ...
                  {'Luftspalt_mm', 'Strom_A', 'Messung_N', 'FEMM_N', ...
                   'FEMM_minus_Messung_N', 'Abweichung_Prozent'});

fprintf('\nFEMM-Datei: %s\n', csvPfad);
fprintf('Vergleichbar: %d von %d Messpunkten\n', nnz(vergleichbar), numel(kraftMess));
fprintf('Mittlere absolute Abweichung: %.4f N\n', mean(abs(abweichung_N(vergleichbar))));
fprintf('RMSE: %.4f N\n\n', sqrt(mean(abweichung_N(vergleichbar).^2)));
disp(Vergleich);

%% Abbildung 4: Direkter Vergleich pro Luftspalt
luftspalte = unique(gapMess);

figure(4);
layout = tiledlayout(ceil((numel(luftspalte) + 1) / 3), 3, ...
                     'TileSpacing', 'compact', 'Padding', 'compact');
title(layout, 'Magnetkraft aus Messung und FEMM-Simulation');

for k = 1:numel(luftspalte)
    gap = luftspalte(k);
    messpunkte = gapMess == gap;
    stroeme = stromMess(messpunkte);

    stromKurve = linspace(min(stroeme), max(stroeme), 200).';
    kraftKurve = Fsim(repmat(gap, size(stromKurve)), stromKurve);

    ax = nexttile(layout);
    plot(ax, stromKurve, kraftKurve, '-', 'Color', farbSim);
    hold(ax, 'on');
    scatter(ax, stroeme, kraftMess(messpunkte), 34, farbMess, 'filled');
    grid(ax, 'on');
    title(ax, sprintf('Luftspalt %.0f mm', gap));
    xlabel(ax, 'Strom [A]');
    ylabel(ax, 'Magnetkraft [N]');

    if k == 1
        legend(ax, 'FEMM', 'Messung', 'Location', 'northwest');
    end
end

% Die Diagonale entspricht gleicher Kraft in Messung und Simulation.
ax = nexttile(layout);
kraftPaare = [kraftMess(vergleichbar); kraftSimAmMesspunkt(vergleichbar)];
untergrenze = min(0, min(kraftPaare));
obergrenze = max(0, max(kraftPaare));
rand = max(0.05 * (obergrenze - untergrenze), eps);
grenzen = [untergrenze - rand, obergrenze + rand];

plot(ax, grenzen, grenzen, '--', 'Color', [0.45, 0.45, 0.45]);
hold(ax, 'on');
scatter(ax, kraftMess(vergleichbar), kraftSimAmMesspunkt(vergleichbar), ...
        28, farbSim, 'filled');
grid(ax, 'on');
axis(ax, 'square');
xlim(ax, grenzen);
ylim(ax, grenzen);
title(ax, 'Vergleich aller Messpunkte');
xlabel(ax, 'Messung [N]');
ylabel(ax, 'FEMM [N]');

%% Abbildung 5: Messung und Simulation im gleichen 3D-Kennfeld
gapGrenzen = [max(min(gapMess), min(gapSim)), ...
              min(max(gapMess), max(gapSim))];
stromGrenzen = [max(min(stromMess), min(stromSim)), ...
                min(max(stromMess), max(stromSim))];

[gapGitter, stromGitter] = meshgrid( ...
    linspace(gapGrenzen(1), gapGrenzen(2), 41), ...
    linspace(stromGrenzen(1), stromGrenzen(2), 41));

kraftGitterMess = Fmess(gapGitter, stromGitter);
kraftGitterSim = Fsim(gapGitter, stromGitter);

% Beide Kennfelder nur dort zeichnen, wo beide Werte definiert sind.
gemeinsamerBereich = isfinite(kraftGitterMess) & isfinite(kraftGitterSim);
kraftGitterMess(~gemeinsamerBereich) = NaN;
kraftGitterSim(~gemeinsamerBereich) = NaN;

figure(5);
hMess = surf(gapGitter, stromGitter, kraftGitterMess, ...
             'FaceColor', farbMess, 'FaceAlpha', 0.4, 'EdgeColor', 'none');
hold on;

hSim = surf(gapGitter, stromGitter, kraftGitterSim, ...
            'FaceColor', 'none', 'EdgeColor', farbSim, ...
            'EdgeAlpha', 0.65, 'LineWidth', 0.6);

hPunkte = scatter3(gapMess(vergleichbar), stromMess(vergleichbar), ...
                   kraftMess(vergleichbar), 34, farbMess, 'filled');

grid on;
xlabel('Luftspalt [mm]');
ylabel('Strom [A]');
zlabel('Magnetkraft [N]');
title('3D-Vergleich der Kraftkennfelder');
legend([hMess, hSim, hPunkte], ...
       {'Messkennfeld', 'FEMM-Kennfeld', 'Messpunkte'}, ...
       'Location', 'northeast');
view(3);
hold off;

%% Lokale Funktion für die einzelnen 3D-Kennfelder
function zeichneKennfeld(figNummer, titel, gap, strom, kraft, interpolant, farbe)
    [gapGitter, stromGitter] = meshgrid( ...
        linspace(min(gap), max(gap), 100), ...
        linspace(min(strom), max(strom), 100));
    kraftGitter = interpolant(gapGitter, stromGitter);

    figure(figNummer);
    surf(gapGitter, stromGitter, kraftGitter, ...
         'EdgeColor', 'none', 'FaceColor', 'interp');
    hold on;
    scatter3(gap, strom, kraft, 30, farbe, 'filled');
    grid on;
    xlabel('Luftspalt [mm]');
    ylabel('Strom [A]');
    zlabel('Magnetkraft [N]');
    title(titel);
    farbskala = colorbar;
    farbskala.Label.String = 'Magnetkraft [N]';
    view(3);
    hold off;
end