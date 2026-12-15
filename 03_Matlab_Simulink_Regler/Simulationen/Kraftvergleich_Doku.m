%% Statische Kraftmessung: Vergleich bei 20 mm und 30 mm
clear; clc;

% Messwerte aus der früheren und der aktuellen MATLAB-Auswertung.
luftspalte = [20, 30];
stromMess = {[0.5, 0.8, 1, 1.25, 1.5, 2], [0.5, 1, 1.5, 2, 2.5, 3]};
masseErste_g = {[10.5, 22.6, 32.8, 48.7, 67.1, 111.3], ...
                [3.4, 11.2, 23.3, 39, 58.1, 79.6]};
masseZweite_g = {[1.65, 11.43, 25.51, 38.13, 54.6, 95.8], ...
                 [3.1, 10.42, 22.5, 38.53, 58.29, 81.12]};
nameErste = 'Messreihe 1';
nameZweite = 'Messreihe 2';

%% FEMM-Daten einlesen oder Datei auswählen
ordner = fileparts(mfilename('fullpath'));
csvPfad = fullfile(ordner, 'kraftkennfeld(2).csv');

if ~isfile(csvPfad)
    [datei, datenOrdner] = uigetfile( ...
        fullfile(ordner, '*.csv'), 'FEMM-Export für 20 mm und 30 mm auswählen');
    if isequal(datei, 0)
        return;
    end
    csvPfad = fullfile(datenOrdner, datei);
end
spalten = {'gap_mm', 'current_a', 'magnetic_force_z_n'};
optionen = detectImportOptions(csvPfad, 'Delimiter', ';', 'Encoding', 'UTF-8');
optionen.SelectedVariableNames = spalten;
optionen = setvartype(optionen, spalten, 'double');
femm = readtable(csvPfad, optionen);

%% Abbildung für die Dokumentation
fig = figure('Color', 'w', 'Units', 'centimeters', ...
             'Position', [2, 2, 15.5, 8.0]);
layout = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
g = 9.81;
kraftErste = cellfun(@(m) m * g / 1000, masseErste_g, 'UniformOutput', false);
kraftZweite = cellfun(@(m) m * g / 1000, masseZweite_g, 'UniformOutput', false);
achsen = gobjects(1, numel(luftspalte));

for k = 1:numel(luftspalte)
    d = luftspalte(k);
    I = stromMess{k};
    auswahl = abs(femm.gap_mm - d) < 1e-6 ...
        & femm.current_a >= min(I) & femm.current_a <= max(I) ...
        & isfinite(femm.magnetic_force_z_n);
    kurve = sortrows(femm(auswahl, :), 'current_a');
    assert(height(kurve) >= 2, 'Zu wenige FEMM-Punkte bei d = %g mm.', d);

    ax = nexttile(layout);
    achsen(k) = ax;
    hFemm = plot(ax, kurve.current_a, kurve.magnetic_force_z_n, '-', ...
        'Color', [0.16, 0.17, 0.19], 'LineWidth', 1.5);
    hold(ax, 'on');
    hErste = plot(ax, I, kraftErste{k}, 's', ...
        'Color', [0.80, 0.33, 0.08], 'LineStyle', 'none', ...
        'MarkerFaceColor', 'w', 'MarkerSize', 5, 'LineWidth', 1.1);
    hZweite = plot(ax, I, kraftZweite{k}, 'o', ...
        'Color', [0.00, 0.35, 0.65], 'LineStyle', 'none', ...
        'MarkerFaceColor', [0.00, 0.35, 0.65], 'MarkerSize', 4.5);
    hold(ax, 'off');

    title(ax, sprintf('d = %g mm', d), 'FontWeight', 'normal');
    xlabel(ax, 'Spulenstrom I [A]');
    xlim(ax, [min(I)-0.05, max(I)+0.05]);
    xticks(ax, min(I):0.5:max(I));
    grid(ax, 'on');
    set(ax, 'FontSize', 9, 'Box', 'on', 'GridAlpha', 0.18);

    if k == 1
        ylabel(ax, 'Magnetkraft F_{mag} [N]');
        lgd = legend(ax, [hFemm, hErste, hZweite], ...
                     {'FEMM', nameErste, nameZweite}, ...
                     'Orientation', 'horizontal', 'Box', 'off');
        lgd.Layout.Tile = 'south';
    end
end

linkaxes(achsen, 'y');
ylim(achsen(1), [0, 1.2]);
yticks(achsen(1), 0:0.2:1.2);

exportgraphics(fig, fullfile(ordner, 'Kraftvergleich_Messreihen_FEMM.pdf'), ...
               'ContentType', 'vector', 'BackgroundColor', 'white');
