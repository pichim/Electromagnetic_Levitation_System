%% PLECS-Höhenregler im Control System Designer
% Parameter aus Stromregler_und_Hoehenregler_PID_RTBox_Fertig(1).plecs.
% Das Modell beschreibt kleine Änderungen um den Schwebearbeitspunkt.
% Der innere Stromregelkreis wird für diese Analyse als ideal angenommen.
% Medianfilter, Ausgangssättigung und Anti-Windup werden im
% linearen Übertragungsmodell nicht abgebildet.
%
% Dieses Skript benötigt die Control System Toolbox.

%% 1. Kugelstrecke und Stellwertumrechnung
s = tf('s');

G_Kugel_m_pro_A = -7.90 / (s^2 - 969.30);
cmProMeter = 100;
gainStellwertZuStrom = -1;
G_Stromregelkreis_ideal = tf(1);

G_Hoehenstrecke = cmProMeter * gainStellwertZuStrom ...
    * G_Stromregelkreis_ideal * G_Kugel_m_pro_A;



%% 2. Die beiden externen PT1-Blöcke
T_Sollwert = 0.15;     % s, PT1 Stufe 1 vor der Soll-Ist-Subtraktion
T_Fehler   = 0.000318; % s, PT1 Stufe 2 zwischen Höhenfehler und PID

F_Sollwert = 1 / (1 + T_Sollwert*s);
F_Fehler   = 1 / (1 + T_Fehler*s);

%% 3. Höhen-PID in seinen Einzelteilen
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

%% 4. Offener Kreis und Sollwertantworten
L_Hoehe = F_Fehler * C_PID * G_Hoehenstrecke;
T_ohne_Sollwertfilter = feedback(L_Hoehe, 1);
T_mit_Sollwertfilter  = F_Sollwert * T_ohne_Sollwertfilter;

disp('Pole des geschlossenen Rückführkreises in 1/s:')
disp(pole(T_ohne_Sollwertfilter))

reserven = allmargin(L_Hoehe);
disp('Phasenreserve in Grad:')
disp(reserven.PhaseMargin)

kennwerteOhne = stepinfo(T_ohne_Sollwertfilter);
kennwerteMit  = stepinfo(T_mit_Sollwertfilter);
disp('Kennwerte der Sprungantwort mit dem PLECS-Sollwertfilter:')
disp(kennwerteMit)

t = (0:0.001:2).';
sprung_mm = 1;
antwortOhne_mm = sprung_mm * step(T_ohne_Sollwertfilter, t);
antwortMit_mm  = sprung_mm * step(T_mit_Sollwertfilter, t);

figure('Name', 'Sollwertsprung des PLECS-Höhenreglers', 'Color', 'w');
plot(t, antwortOhne_mm, t, antwortMit_mm, 'LineWidth', 1.4);
grid on
title('Höhenregelkreis bei einem Sollwertsprung von 1 mm')
xlabel('Zeit / s')
ylabel('Änderung des Luftspalts / mm')
legend('Ohne Sollwert-PT1', 'Mit Sollwert-PT1 (0.15 s)', 'Location', 'best');

%% 5. Control System Designer mit Regler und Sollwertfilter öffnen
% Architektur 1: F -> Soll-Ist-Vergleich -> C -> G, mit Rückführung H.
% Für die App steckt der feste Fehler-PT1 in G. Bei der skalaren linearen
% Kaskade bleiben damit L_Hoehe und die Sollwertantwort gleich. C zeigt
% separat den reinen PID. F zeigt den Sollwert-PT1.
hoehenEntwurf = sisoinit(1);
hoehenEntwurf.G.Value = F_Fehler * G_Hoehenstrecke;
hoehenEntwurf.C.Value = C_PID;
hoehenEntwurf.H.Value = tf(1);
%hoehenEntwurf.F.Value = F_Sollwert;
hoehenEntwurf.OL1.View = {'rlocus', 'bode'};

%controlSystemDesigner(hoehenEntwurf);



