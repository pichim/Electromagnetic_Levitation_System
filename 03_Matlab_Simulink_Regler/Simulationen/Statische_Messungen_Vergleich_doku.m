%% Statische Kraftmessung: Vergleich Messung und FEMM, 20 ... 60 mm
clear; clc;

% Schriftgroessen
fs    = 11;     % Achsen, Ticks, Labels, Titel
fsLeg = 10;     % Legenden

% Messwerte (Waage, Masse in g), je Luftspalt ein Eintrag
luftspalte = 20:10:60;
stromMess = {[0.5, 0.8, 1, 1.25, 1.5, 2], ...
             [0.5, 1, 1.5, 2, 2.5, 3], ...
             [1, 1.5, 2, 3, 4, 5], ...
             [2, 3, 4, 4.5, 5], ...
             [3, 3.5, 4, 4.5, 5]};
masseMetall_g = {[10.5, 22.6, 32.8, 48.7, 67.1, 111.3], ...
                 [3.4, 11.2, 23.3, 39, 58.1, 79.6], ...
                 [4.52, 8.92, 15.9, 33, 51.6, 69.6], ...
                 [6.43, 13.67, 21.1, 25.6, 29.4], ...
                 [5.94, 7.7, 9.5, 11.25, 13.1]};
masseKunststoff_g = {[1.65, 11.43, 25.51, 38.13, 54.6, 95.8], ...
                     [3.1, 10.42, 22.5, 38.53, 58.29, 81.12], ...
                     [4.31, 8.62, 15.1, 32.2, 50.8, 68.9], ...
                     [6.4, 13.59, 21, 25.3, 29.3], ...
                     [6.22, 7.8, 9.82, 11.69, 13.41]};
nameErste  = 'Metallschraube';
nameZweite = 'Kunststoffschraube';

%% FEMM-Daten einlesen
ordner = fileparts(mfilename('fullpath'));
csvPfad = fullfile(ordner, 'kraftkennfeld.csv');
spalten = {'gap_mm', 'current_a', 'magnetic_force_z_n'};
optionen = detectImportOptions(csvPfad, 'Delimiter', ';', 'Encoding', 'UTF-8');
optionen.SelectedVariableNames = spalten;
optionen = setvartype(optionen, spalten, 'double');
femm = readtable(csvPfad, optionen);

%% Abbildung fuer die Dokumentation
fig = figure('Color', 'w', 'Units', 'centimeters', ...
             'Position', [2, 2, 15.5, 10.5]);
layout = tiledlayout(fig, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');

g = 9.81;
kraftErste  = cellfun(@(m) m * g / 1000, masseMetall_g,     'UniformOutput', false);
kraftZweite = cellfun(@(m) m * g / 1000, masseKunststoff_g, 'UniformOutput', false);
abweichung  = cell(1, numel(luftspalte));   % |Abweichung| Kunststoff vs. FEMM [%]

for k = 1:numel(luftspalte)
    d = luftspalte(k);
    I = stromMess{k};

    % FEMM-Kurve im Strombereich der Messung
    auswahl = abs(femm.gap_mm - d) < 1e-6 ...
        & femm.current_a >= min(I) & femm.current_a <= max(I) ...
        & isfinite(femm.magnetic_force_z_n);
    kurve = sortrows(femm(auswahl, :), 'current_a');
    assert(height(kurve) >= 2, 'Zu wenige FEMM-Punkte bei d = %g mm.', d);

    % Betrag der prozentualen Abweichung (FEMM an gemessenen Stroemen interpoliert)
    femmAtI = interp1(kurve.current_a, kurve.magnetic_force_z_n, I, 'pchip');
    abweichung{k} = abs(kraftZweite{k} - femmAtI) ./ femmAtI * 100;

    ax = nexttile(layout);
    hFemm = plot(ax, kurve.current_a, kurve.magnetic_force_z_n, '-', ...
        'Color', [0.16, 0.17, 0.19], 'LineWidth', 1.6);
    hold(ax, 'on');
    hErste = plot(ax, I, kraftErste{k}, 's', ...
        'Color', [0.80, 0.33, 0.08], 'LineStyle', 'none', ...
        'MarkerFaceColor', 'w', 'MarkerSize', 6, 'LineWidth', 1.2);
    hZweite = plot(ax, I, kraftZweite{k}, 'o', ...
        'Color', [0.00, 0.35, 0.65], 'LineStyle', 'none', ...
        'MarkerFaceColor', [0.00, 0.35, 0.65], 'MarkerSize', 5.5);
    hold(ax, 'off');

    title(ax, sprintf('d = %g mm', d), 'FontWeight', 'normal');
    xlabel(ax, 'Spulenstrom I [A]');
    xlim(ax, [min(I)-0.05, max(I)+0.05]);
    if max(I) - min(I) > 3
        xticks(ax, ceil(min(I)):1:max(I));
    else
        xticks(ax, min(I):0.5:max(I));
    end

    % y-Achse pro Kachel individuell (Kraft faellt stark mit d)
    yMax = max([kurve.magnetic_force_z_n; kraftErste{k}(:); kraftZweite{k}(:)]);
    ylim(ax, [0, 1.1*yMax]);

    grid(ax, 'on');
    set(ax, 'FontSize', fs, 'Box', 'on', 'GridAlpha', 0.18);
    if k == 1 || k == 4
        ylabel(ax, 'F_{mag} [N]');
    end
    if k == 1
        ax1  = ax;
        hLeg = [hFemm, hErste, hZweite];
    end
end

% Gemeinsame Legende der Kraftplots unter allen Kacheln
lgd = legend(ax1, hLeg, {'FEMM', nameErste, nameZweite}, ...
             'Orientation', 'horizontal', 'Box', 'off', 'FontSize', fsLeg);
lgd.Layout.Tile = 'south';

%% Kachel 6: Betrag der Abweichung Messung (Kunststoffschraube) vs. FEMM
ax6 = nexttile(layout, 6);
farben = lines(numel(luftspalte));
hold(ax6, 'on');
for k = 1:numel(luftspalte)
    plot(ax6, stromMess{k}, abweichung{k}, '-o', ...
        'Color', farben(k, :), 'LineWidth', 1.4, 'MarkerSize', 4.5, ...
        'MarkerFaceColor', farben(k, :), ...
        'DisplayName', sprintf('%g mm', luftspalte(k)));
end
hold(ax6, 'off');
title(ax6, 'Abweichung zu FEMM', 'FontWeight', 'normal');
xlabel(ax6, 'Spulenstrom I [A]');
ylabel(ax6, '|\DeltaF|/F_{FEMM} [%]');
xlim(ax6, [0.4, 5.1]);
xticks(ax6, 1:5);
ylim(ax6, [0, inf]);
% ylim(ax6, [0, 40]);   % optional: Ausreisser bei 20 mm / 0.5 A abschneiden
grid(ax6, 'on');
set(ax6, 'FontSize', fs, 'Box', 'on', 'GridAlpha', 0.18);
legend(ax6, 'Location', 'northeast', 'Box', 'off', 'FontSize', fsLeg - 1, ...
       'NumColumns', 1);

exportgraphics(fig, fullfile(ordner, 'Kraftvergleich_Messreihen_FEMM.pdf'), ...
               'ContentType', 'vector', 'BackgroundColor', 'white');