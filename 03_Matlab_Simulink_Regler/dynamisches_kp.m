%%
clear; close all; clc;
set(groot, 'DefaultLineLineWidth', 1.5);

h = [5, 4, 3, 2]
kp = [2, 1, 0.75, 0.4]

p = polyfit(h, kp, 2)


h_sim = linspace(0, 6, 100);
kp_sim = polyval(p,h_sim);


%%

figure(1)
plot(h, kp);
hold on
grid on
plot(h_sim, kp_sim);
xlabel('Sollhöhe [cm]')
ylabel('kp')
legend('Messung', 'quadratische Annäherung')

figure(1)


