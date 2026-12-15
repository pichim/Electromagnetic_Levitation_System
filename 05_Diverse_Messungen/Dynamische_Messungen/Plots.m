%% Vorbereitung
clear;
close all;
clc;

ordner = fileparts(mfilename('fullpath'));
ausgabe = fullfile(ordner, 'Doku_Plots');
if ~isfolder(ausgabe)
    mkdir(ausgabe);
end

mmProEinheit = 10;   % PLECS-Position von cm in mm umrechnen
farbeIst = [0.00 0.35 0.65];
farbeSoll = [0.25 0.25 0.25];

%% 8.4.1 Stationäre Schwebung bei 30 mm
daten = leseMessung(ordner, 'Schwebung_bei_30.csv');
zeit = daten(:,1) - daten(1,1);
soll = mmProEinheit * daten(:,4);
ist = mmProEinheit * daten(:,5);

fig = neueAbbildung('Stationäre Schwebung', 10.4);
layout = tiledlayout(fig, 2, 1, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

axPosition = nexttile(layout);
zeichnePaar(axPosition, zeit, soll, ist, ...
    'Luftspalt (mm)', farbeSoll, farbeIst);

axStrom = nexttile(layout);
zeichnePaar(axStrom, zeit, daten(:,2), daten(:,3), ...
    'Spulenstrom (A)', farbeSoll, farbeIst);

linkaxes([axPosition, axStrom], 'x');
xlim(axStrom, [0, zeit(end)]);
xlabel(layout, 'Zeit seit Messbeginn (s)', ...
    'FontName', 'Arial', 'FontSize', 11);

speicherePDF(fig, ausgabe, 'Schwebung_30mm.pdf');

fprintf('\nStationäre Schwebung über %.3f s\n', zeit(end));
fprintf('Mittlerer Luftspalt: %.3f mm\n', mean(ist));
fprintf('Mittlere Sollwertabweichung: %+.3f mm\n', mean(ist - soll));
fprintf('Schwankungsbreite Spitze zu Spitze: %.3f mm\n', max(ist) - min(ist));
fprintf('Mittlerer Spulenstrom: %.3f A\n', mean(daten(:,3)));

%% 8.4.2 Sollwertsprünge der Kugelposition
dateien = {
    'Schrittantwort_Kugelposition_1_5_zu_3.csv'
    'Schrittantwort_Kugelposition_3_zu_1_5.csv'
};

fig = neueAbbildung('Sollwertsprünge', 11.6);
layout = tiledlayout(fig, 2, 2, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

achsenPosition = gobjects(1, numel(dateien));
achsenStrom = gobjects(1, numel(dateien));
zeitgrenzen = zeros(numel(dateien), 2);

for k = 1:numel(dateien)
    daten = leseMessung(ordner, dateien{k});
    soll = mmProEinheit * daten(:,4);
    ist = mmProEinheit * daten(:,5);

    sprungIndex = find(abs(soll - soll(1)) > 0.05, 1, 'first');
    assert(~isempty(sprungIndex), ...
        'Kein Sollwertsprung in %s gefunden.', dateien{k});

    zeit = daten(:,1) - daten(sprungIndex,1);
    zeitgrenzen(k,:) = [zeit(1), zeit(end)];

    achsenPosition(k) = nexttile(layout, k);
    legPosition = zeichnePaar(achsenPosition(k), zeit, soll, ist, ...
        'Luftspalt (mm)', farbeSoll, farbeIst);

    title(achsenPosition(k), sprintf('(%c) %g auf %g mm', ...
        char('a' + k - 1), soll(1), soll(end)), ...
        'FontName', 'Arial', 'FontSize', 11, 'FontWeight', 'bold');

    xline(achsenPosition(k), 0, ':', 'HandleVisibility', 'off');

    achsenStrom(k) = nexttile(layout, k + numel(dateien));
    legStrom = zeichnePaar(achsenStrom(k), zeit, daten(:,2), daten(:,3), ...
        'Spulenstrom (A)', farbeSoll, farbeIst);

    xline(achsenStrom(k), 0, ':', 'HandleVisibility', 'off');

    % Pro Zeile genügt eine Legende.
    if k > 1
        delete(legPosition);
        delete(legStrom);
    end

    fprintf('\n%s\n', dateien{k});
    fprintf('Sollwertsprung: %g auf %g mm\n', soll(1), soll(end));
    fprintf('Aufnahme: %.3f s vor und %.3f s nach dem Sprung\n', ...
        -zeit(1), zeit(end));
end

linkaxes([achsenPosition, achsenStrom], 'x');
xlim(achsenPosition(1), [min(zeitgrenzen(:,1)), max(zeitgrenzen(:,2))]);

% Für beide Sprungrichtungen dieselben Skalen verwenden.
grenzenLinks = ylim(achsenPosition(1));
grenzenRechts = ylim(achsenPosition(2));
set(achsenPosition, 'YLim', ...
    [min(grenzenLinks(1), grenzenRechts(1)), ...
     max(grenzenLinks(2), grenzenRechts(2))]);

grenzenLinks = ylim(achsenStrom(1));
grenzenRechts = ylim(achsenStrom(2));
set(achsenStrom, 'YLim', ...
    [min(grenzenLinks(1), grenzenRechts(1)), ...
     max(grenzenLinks(2), grenzenRechts(2))]);

xlabel(layout, 'Zeit relativ zum Sollwertsprung (s)', ...
    'FontName', 'Arial', 'FontSize', 11);

speicherePDF(fig, ausgabe, 'Sprungantworten_Luftspalt.pdf');

%% 8.4.2 Störversuch bei 30 mm
daten = leseMessung(ordner, 'Schwebung_bei_30_störung.csv');
zeit = daten(:,1) - daten(1,1);
abweichung = mmProEinheit * (daten(:,5) - daten(:,4));

fig = neueAbbildung('Störversuch', 10.4);
layout = tiledlayout(fig, 2, 1, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

axPosition = nexttile(layout);
plot(axPosition, zeit, abweichung, ...
    'Color', farbeIst, 'LineWidth', 0.95);
yline(axPosition, 0, '--', ...
    'Color', farbeSoll, 'HandleVisibility', 'off');
formatiereAchse(axPosition, 'Luftspaltabweichung (mm)');

axStrom = nexttile(layout);
zeichnePaar(axStrom, zeit, daten(:,2), daten(:,3), ...
    'Spulenstrom (A)', farbeSoll, farbeIst);

linkaxes([axPosition, axStrom], 'x');
xlim(axStrom, [0, zeit(end)]);
xlabel(layout, 'Zeit seit Messbeginn (s)', ...
    'FontName', 'Arial', 'FontSize', 11);

speicherePDF(fig, ausgabe, 'Stoerantwort_30mm.pdf');

fprintf('\nStörversuch über %.3f s\n', zeit(end));
fprintf('Maximale absolute Luftspaltabweichung: %.3f mm\n', ...
    max(abs(abweichung)));

%% Hilfsfunktionen
function daten = leseMessung(ordner, dateiname)
    pfad = fullfile(ordner, dateiname);
    assert(isfile(pfad), 'CSV-Datei fehlt: %s', pfad);

    % Zeit, Sollstrom, Iststrom, Sollposition, Istposition
    daten = readmatrix(pfad, 'Delimiter', ',', 'NumHeaderLines', 1);

    assert(size(daten,2) == 5 && size(daten,1) >= 2, ...
        'Erwartet werden fünf Datenspalten in %s.', dateiname);
    assert(all(isfinite(daten(:))) && all(diff(daten(:,1)) > 0), ...
        'Daten oder Zeitspalte in %s prüfen.', dateiname);
end

function fig = neueAbbildung(name, hoeheCm)
    breiteCm = 16;

    fig = figure('Name', name, 'Color', 'w', ...
        'Units', 'centimeters', ...
        'Position', [2, 2, breiteCm, hoeheCm], ...
        'InvertHardcopy', 'off');

    set(fig, 'PaperUnits', 'centimeters', ...
        'PaperSize', [breiteCm, hoeheCm], ...
        'PaperPositionMode', 'manual', ...
        'PaperPosition', [0, 0, breiteCm, hoeheCm]);
end

function leg = zeichnePaar(ax, zeit, soll, ist, achsenlabel, farbeSoll, farbeIst)
    hSoll = stairs(ax, zeit, soll, '--', ...
        'Color', farbeSoll, 'LineWidth', 0.95);
    hold(ax, 'on');
    hIst = plot(ax, zeit, ist, ...
        'Color', farbeIst, 'LineWidth', 0.95);

    formatiereAchse(ax, achsenlabel);
    leg = legend(ax, [hSoll, hIst], {'Sollwert', 'Istwert'}, ...
        'Location', 'best', 'Box', 'off', ...
        'FontName', 'Arial', 'FontSize', 10.5);
end

function formatiereAchse(ax, achsenlabel)
    set(ax, 'FontName', 'Arial', 'FontSize', 10.5, ...
        'LineWidth', 0.7, 'GridColor', [0.88, 0.88, 0.88], 'GridAlpha', 1);
    ylabel(ax, achsenlabel, 'FontName', 'Arial', 'FontSize', 11);
    grid(ax, 'on');
    box(ax, 'on');
end

function speicherePDF(fig, ordner, dateiname)
    drawnow;
    print(fig, fullfile(ordner, dateiname), '-dpdf', '-vector');
end