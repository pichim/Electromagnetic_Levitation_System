close all; clc; clear;
set(groot, 'DefaultLineLineWidth', 1.5);

%% Messwerte
Distances = [20, 20, 20, 20, 20, 20, 30, 30, 30, 30, 30, 30, 40, 40, 40, 40, 40, 40, 50, 50, 50, 50, 50, 60, 60, 60, 60, 60];
Current = [0.5, 0.8, 1, 1.25, 1.5, 2, 0.5, 1, 1.5, 2, 2.5, 3, 1, 1.5, 2, 3, 4, 5, 2, 3, 4, 4.5, 5, 3, 3.5, 4, 4.5, 5];
magn_flux = [42.7, 62, 73.5, 90.3, 104.5, 135.9, 23.7, 42.2, 61.1, 78.4, 95.9, 109.7, 24.5, 37, 46.4, 72.7, 89.2, 102.1, 28.5, 40, 53.5, 57.5, 62.5, 31, 33.3, 36.6, 39, 40];
weight = [10.5, 22.6, 32.8, 48.7, 67.1, 111.3, 3.4, 11.2, 23.3, 39, 58.1, 79.6, 4.52, 8.92, 15.9, 33, 51.6, 69.6, 6.43, 13.67, 21.1, 25.6, 29.4, 5.94, 7.7, 9.5, 11.25, 13.1];
magn_force = weight * 9.81 / 1000;

%% Interpolation und Plot
% Interpolationsfunktion erstellen
F = scatteredInterpolant(Distances(:), Current(:), magn_force(:), ...
                         'natural', 'none');

% Gitter für die 3D-Fläche erzeugen
[Xq, Yq] = meshgrid(linspace(min(Distances), max(Distances), 100), ...
                    linspace(min(Current), max(Current), 100));

% Z-Werte interpolieren
Zq = F(Xq, Yq);

% 3D-Fläche plotten
figure(1);
surf(Xq, Yq, Zq);

hold on;

% Originalmesspunkte einzeichnen
scatter3(Distances, Current, magn_force, 40, 'r', 'filled');

grid on;
xlabel('Distance');
ylabel('Current');
zlabel('Magnetic Force [N]');
title('Magnetic Force over Distance and Current');

colorbar;
shading interp;
view(3);
hold off;

%% Vergleich Kraft und Fluss
figure(2)
scatter(magn_force, magn_flux, 'x', 'LineWidth', 1.5);
grid on;
title('Korrelation Kraft zu Flussdichte')
xlabel('magnetkraft [N]')
ylabel('magnet Flussdichte [mT]')