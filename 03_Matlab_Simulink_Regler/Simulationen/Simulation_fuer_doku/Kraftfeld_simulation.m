%% FEMM-Kraftkennfeld für die Dokumentation
% Das Skript und das FEMM-CSV liegen im selben Ordner.

ordner = fileparts(mfilename('fullpath'));
csvDatei = fullfile(ordner, 'kraftkennfeld(3).csv');
if ~isfile(csvDatei)
    csvDatei = fullfile(ordner, 'kraftkennfeld.csv');
end
assert(isfile(csvDatei), 'Lege das FEMM-CSV in den Ordner des Skripts.');
fprintf('CSV: %s\n', csvDatei);

daten = readtable(csvDatei, 'Delimiter', ';', 'Encoding', 'UTF-8', ...
    'VariableNamingRule', 'preserve');
spalten = {'current_a', 'gap_mm', 'magnetic_force_z_n', 'weight_n'};
assert(all(ismember(spalten, daten.Properties.VariableNames)), ...
    'Im FEMM-CSV fehlen Strom, Luftspalt, Magnetkraft oder Gewichtskraft.');

%% Raster und Arbeitspunkte
[strom, ~, stromIndex] = unique(daten.current_a);
[luftspalt, ~, spaltIndex] = unique(daten.gap_mm);
assert(numel(strom) >= 2 && numel(luftspalt) >= 2, ...
    'Das Kennfeld benötigt mindestens zwei Ströme und zwei Luftspalte.');

kraft = nan(numel(luftspalt), numel(strom));
rasterIndex = sub2ind(size(kraft), spaltIndex, stromIndex);
assert(numel(unique(rasterIndex)) == height(daten), ...
    'Das CSV enthält doppelte Punkte im Kraftkennfeld.');
kraft(rasterIndex) = daten.magnetic_force_z_n;
assert(all(isfinite(kraft(:))), 'Das CSV enthält ein unvollständiges Kraftraster.');
[stromRaster, spaltRaster] = meshgrid(strom, luftspalt);

gewichtskraft = daten.weight_n(1);
assert(isfinite(gewichtskraft) && all(abs(daten.weight_n - gewichtskraft) < 1e-9), ...
    'Das CSV muss für alle Punkte dieselbe Gewichtskraft enthalten.');
assert(all(diff(kraft, 1, 2) > 0, 'all'), ...
    'Für die Haltestrom-Interpolation muss die Kraft mit dem Strom steigen.');

haltestrom = nan(size(luftspalt));
for k = 1:numel(luftspalt)
    haltestrom(k) = interp1(kraft(k,:), strom, gewichtskraft, 'linear', NaN);
end
arbeitspunkt = ismember(luftspalt, [25 30 35]) & isfinite(haltestrom);

%% Abbildung
abbildung = figure('Color', 'w', 'Units', 'centimeters', ...
    'Position', [2 2 23 10], 'Name', 'FEMM-Kraftkennfeld');
layout = tiledlayout(abbildung, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

% Die Farbe bezeichnet in beiden Ansichten den Luftspalt.
farbkarte = parula(256);
farbkarte = farbkarte(1:220,:);
farbgrenzen = [luftspalt(1), luftspalt(end)];
farben = interp1(linspace(farbgrenzen(1), farbgrenzen(2), size(farbkarte,1)), ...
    farbkarte, luftspalt);
kraftgrenzen = [min(0, min(kraft(:))), ...
    1.05 * max([kraft(:); gewichtskraft])];

%% (a) 3D-Kraftkennfeld
ax3 = nexttile(layout);
surf(ax3, stromRaster, spaltRaster, kraft, spaltRaster, ...
    'FaceColor', 'interp', 'EdgeColor', 'none');
hold(ax3, 'on');
plot3(ax3, haltestrom, luftspalt, repmat(gewichtskraft, size(luftspalt)), ...
    'k--', 'LineWidth', 1.4);
plot3(ax3, haltestrom(arbeitspunkt), luftspalt(arbeitspunkt), ...
    repmat(gewichtskraft, nnz(arbeitspunkt), 1), ...
    'ko', 'MarkerFaceColor', 'w', 'MarkerSize', 5);
view(ax3, -48, 27);
xlabel(ax3, 'Spulenstrom I [A]');
ylabel(ax3, 'Luftspalt d [mm]');
zlabel(ax3, 'Magnetkraft F_{mag} [N]');
title(ax3, '(a) 3D-Kraftkennfeld');
ylim(ax3, farbgrenzen);
zlim(ax3, kraftgrenzen);

%% (b) Kraft über Strom, je Kurve ein Luftspalt
ax2 = nexttile(layout);
hold(ax2, 'on');
for k = 1:numel(luftspalt)
    plot(ax2, strom, kraft(k,:), '-', 'Color', farben(k,:), ...
        'LineWidth', 1.2, 'Marker', '.', 'MarkerSize', 8);
end
hGewicht = yline(ax2, gewichtskraft, 'k--', 'LineWidth', 1.4);
hArbeit = plot(ax2, haltestrom(arbeitspunkt), repmat(gewichtskraft, nnz(arbeitspunkt), 1), ...
    'ko', 'MarkerFaceColor', 'w', 'MarkerSize', 5);
legend(ax2, [hGewicht, hArbeit], {'Gewichtskraft', 'Arbeitspunkte'}, ...
    'Location', 'northwest', 'Box', 'off');
xlabel(ax2, 'Spulenstrom I [A]');
ylabel(ax2, 'Magnetkraft F_{mag} [N]');
title(ax2, '(b) Kraft über Strom');
ylim(ax2, kraftgrenzen);

for ax = [ax3, ax2]
    xlim(ax, [strom(1), strom(end)]);
    colormap(ax, farbkarte);
    caxis(ax, farbgrenzen);
    grid(ax, 'on');
    box(ax, 'on');
    ax.FontSize = 11;
end
cbar = colorbar(ax2);
cbar.Layout.Tile = 'east';
cbar.Direction = 'reverse';
cbar.Label.String = 'Luftspalt d [mm]';
cbar.Ticks = unique([farbgrenzen, luftspalt(arbeitspunkt).']);

%% PDF für Overleaf
pdfDatei = fullfile(ordner, 'Kraftkennfeld_FEMM.pdf');
exportgraphics(layout, pdfDatei, 'ContentType', 'vector');
fprintf('Exportiert: %s\n', pdfDatei);