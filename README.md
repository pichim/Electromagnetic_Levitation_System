# Development of an Electromagnetic Levitation System

**Projektarbeit HS 2026 – ZHAW School of Engineering**

| | |
|---|---|
| Autoren | Nicolas Cottet, Hannes Lagler |
| Hauptbetreuung | Michael Peter |
| Nebenbetreuung | Alberto Colotti |
| Studiengang | Elektrotechnik |
| Institut | Institut für Mechatronische Systeme (IMS) |

Dieses Repository enthält die im Rahmen der Projektarbeit entwickelten Programme, Simulationen, CAD-Modelle und Messdaten.

Die vollständige Projektdokumentation wird über Complesis abgegeben.

## 1. Schnellzugriff

Die wichtigsten Dateien für die Wiederinbetriebnahme und Weiterentwicklung des Demonstrators sind nachfolgend aufgeführt.

| Beschreibung | Datei / Verzeichnis |
|---|---|
| Finale Regelung des Demonstrators | [PLECS – Strom- und Höhenregelung](./00_Plecs/Stromregler_und_Hoehenregler_PID_RTBox_Fertig.plecs) |
| FEMM-Simulationstool | [FEMM-Schwebelabor](./02_FEMM_Simulation_Spule/FEMM_Schwebelabor/) |
| Gespeicherte Simulationsaufbauten | [Aufbauten](./02_FEMM_Simulation_Spule/Gespeicherte_Aufbauten/) |
| Reglerauslegung | [MATLAB / Simulink](./03_Matlab_Simulink_Regler/) |
| CAD-Gesamtbaugruppe | [BG_Gesammt.iam](./04_3D_Design/BG_Gesammt.iam) |
| Technische Zeichnungen des Elektromagneten | [Topfkern](./04_3D_Design/Topfkern/) |
| Messdaten und Auswertungen | [Messungen](./05_Diverse_Messungen/) |
| Pflichtenheft | [Pflichtenheft_PA.pdf](./06_Doku_Pflichtenheft/Pflichtenheft_PA.pdf) |

## 2. Inbetriebnahme des Demonstrators

Für den Betrieb des Demonstrators ist folgende PLECS-Datei zu verwenden.

**[Stromregler_und_Hoehenregler_PID_RTBox_Fertig.plecs](./00_Plecs/Stromregler_und_Hoehenregler_PID_RTBox_Fertig.plecs)**

Diese Datei enthält die finale Strom- und Höhenregelung sowie die implementierten Schutzfunktionen für den Betrieb mit der RT Box.

Die vollständige Schritt-für-Schritt-Anleitung befindet sich in der Projektdokumentation unter **Anhang B – Inbetriebnahmeanleitung**.

> [!IMPORTANT]
> Vor der Inbetriebnahme ist die Inbetriebnahmeanleitung vollständig zu lesen. Der Kugeldurchmesser muss im PLECS-Modell entsprechend der verwendeten Kugel in Zentimetern eingestellt werden.

Die weiteren PLECS-Dateien dienen der Entwicklung, der Untersuchung einzelner Regelkreise sowie der Durchführung von Messungen.

## 3. FEMM-Simulationstool

Zur Simulation und Auslegung des Elektromagneten wurde eine grafische Benutzeroberfläche auf Basis von Python und FEMM entwickelt.

### Programmverzeichnis

[FEMM_Schwebelabor](./02_FEMM_Simulation_Spule/FEMM_Schwebelabor/)

### Programmstart

1. Den vollständigen Programmordner lokal herunterladen.
2. FEMM und Python installieren.
3. Die erforderlichen Python-Pakete installieren.
4. [Schwebelabor.pyw](./02_FEMM_Simulation_Spule/FEMM_Schwebelabor/Schwebelabor.pyw) öffnen.

Die erforderlichen Python-Pakete sind in der Datei [requirements.txt](./02_FEMM_Simulation_Spule/FEMM_Schwebelabor/requirements.txt) aufgeführt.

Im Programmverzeichnis können diese mit folgendem Befehl installiert werden.

    python -m pip install -r requirements.txt

### Gespeicherte Aufbauten

Die während der Projektarbeit erstellten Simulationsaufbauten befinden sich im folgenden Verzeichnis.

[Gespeicherte_Aufbauten](./02_FEMM_Simulation_Spule/Gespeicherte_Aufbauten/)

### Bedienungsanleitung

Eine ausführliche Bedienungsanleitung befindet sich in der Projektdokumentation unter **Anhang C – Bedienungsanleitung zum FEMM-Schwebelabor**.

Weitere Informationen sind direkt im Programmverzeichnis verfügbar.

- [README des Simulationstools](./02_FEMM_Simulation_Spule/FEMM_Schwebelabor/README.md)
- [Berechnung des Kraftkennfeldes](./02_FEMM_Simulation_Spule/FEMM_Schwebelabor/KRAFTKENNFELD.md)
- [Elektrische Berechnungen und Speichern](./02_FEMM_Simulation_Spule/FEMM_Schwebelabor/ELEKTRIK_UND_SPEICHERN.md)
- [Impedanz und PWM](./02_FEMM_Simulation_Spule/FEMM_Schwebelabor/IMPEDANZ_UND_PWM.md)

## 4. MATLAB und Simulink

Die MATLAB- und Simulink-Dateien befinden sich im Verzeichnis [03_Matlab_Simulink_Regler](./03_Matlab_Simulink_Regler/).

| Datei | Beschreibung |
|---|---|
| [Hoehenregler_PLECS_CSD.m](./03_Matlab_Simulink_Regler/Hoehenregler_PLECS_CSD.m) | Auslegung des Höhenreglers mit dem Control System Designer |
| [Neuer_Aufbau_Regler.m](./03_Matlab_Simulink_Regler/Neuer_Aufbau_Regler.m) | Reglerberechnungen für den neuen Aufbau |
| [current_controller.m](./03_Matlab_Simulink_Regler/current_controller.m) | Stromreglerauslegung |
| [Spulenidentifikation.m](./03_Matlab_Simulink_Regler/Spulenidentifikation.m) | Identifikation der Spulendynamik |
| [Statische_Messungen.m](./03_Matlab_Simulink_Regler/Statische_Messungen.m) | Auswertung der statischen Messungen |
| [Statische_Messungen_Vergleich.m](./03_Matlab_Simulink_Regler/Simulationen/Statische_Messungen_Vergleich.m) | Vergleich des simulierten und gemessenen Kraftkennfeldes |
| [kraftkennfeld.csv](./03_Matlab_Simulink_Regler/Simulationen/kraftkennfeld.csv) | Simuliertes Kraftkennfeld aus FEMM |

Der Unterordner [Altes_System](./03_Matlab_Simulink_Regler/Altes_System/) enthält die Berechnungen und Modelle des ursprünglichen Versuchsaufbaus aus dem Jahr 1999.

## 5. Mechanischer Aufbau und CAD

Die mechanische Konstruktion wurde mit Autodesk Inventor erstellt.

[04_3D_Design](./04_3D_Design/)

| Datei | Beschreibung |
|---|---|
| [BG_Gesammt.iam](./04_3D_Design/BG_Gesammt.iam) | Gesamtbaugruppe des Demonstrators |
| [BG_Topfkern.iam](./04_3D_Design/Topfkern/BG_Topfkern.iam) | Baugruppe des Topfkerns |
| [BG_Topfkern.pdf](./04_3D_Design/Topfkern/BG_Topfkern.pdf) | Technische Zeichnung des Topfkerns |
| [Mantel.pdf](./04_3D_Design/Topfkern/Mantel.pdf) | Fertigungszeichnung des Mantels |
| [Mittelpol.pdf](./04_3D_Design/Topfkern/Mittelpol.pdf) | Fertigungszeichnung des Mittelpols |
| [Plexiglas.pdf](./04_3D_Design/Sensor/Plexiglas.pdf) | Technische Zeichnung der Plexiglasplatte |

> [!NOTE]
> Zum Öffnen der Inventor-Baugruppen muss die bestehende Ordnerstruktur mit den zugehörigen Einzelteilen beibehalten werden.

## 6. Messungen und Auswertungen

Die während der Projektarbeit aufgenommenen Messdaten und zugehörigen Auswertungen befinden sich im Verzeichnis [05_Diverse_Messungen](./05_Diverse_Messungen/).

| Verzeichnis | Inhalt |
|---|---|
| [Dynamische_Messungen](./05_Diverse_Messungen/Dynamische_Messungen/) | Schwebung, Störverhalten und Sollwertsprünge |
| [Statische_Messungen_Kugel](./05_Diverse_Messungen/Statische_Messungen_Kugel/) | Messungen der Magnetkraft und des Haltestroms |
| [Temperaturmessungen](./05_Diverse_Messungen/Temperaturmessungen/) | Kalibration des PT1000-Temperatursensors |
| [Rauschen_Laser_Sensor](./05_Diverse_Messungen/Rauschen_Laser_Sensor/) | Untersuchung des Sensorrauschens und der Filterung |
| [Totzeit_Baumer_Sensor](./05_Diverse_Messungen/Totzeit_Baumer_Sensor/) | Untersuchung der Sensordynamik und Totzeit |
| [Spule_1999](./05_Diverse_Messungen/Spule_1999/) | Messungen am ursprünglichen Elektromagneten |

### Dynamische Messungen

Für die grafische Auswertung der dynamischen Messungen steht folgendes MATLAB-Skript zur Verfügung.

[Plots.m](./05_Diverse_Messungen/Dynamische_Messungen/Plots.m)

Die zugehörigen CSV-Dateien befinden sich im gleichen Verzeichnis.

### Identifikation der Spulendynamik

| Datei | Beschreibung |
|---|---|
| [Chirp_Messung_Spule.plecs](./00_Plecs/Chirp_Messung_Spule.plecs) | PLECS-Modell zur Durchführung der Chirp-Messung |
| [Chirp_Spule.mat](./00_Plecs/Chirp_Spule.mat) | Aufgezeichnete Messdaten |
| [Spulenidentifikation.m](./03_Matlab_Simulink_Regler/Spulenidentifikation.m) | Auswertung der Messdaten |

## 7. Weitere Projektdateien

| Verzeichnis | Inhalt |
|---|---|
| [01_Raspberry_Pi_Camera](./01_Raspberry_Pi_Camera/) | Entwicklung einer kamerabasierten Kugelerkennung |
| [06_Doku_Pflichtenheft](./06_Doku_Pflichtenheft/) | Pflichtenheft der Projektarbeit |

## 8. Benötigte Software

Je nach Anwendung wird folgende Software benötigt.

| Software | Anwendung |
|---|---|
| PLECS Standalone | Regelung und Betrieb des Demonstrators |
| PLECS Coder | Codegenerierung für die RT Box |
| MATLAB | Berechnungen, Reglerauslegung und Messdatenauswertung |
| Simulink | Modellierung und Simulation |
| FEMM | Magnetfeldsimulation |
| Python | Ausführung des FEMM-Schwebelabors |
| Autodesk Inventor | Bearbeitung der mechanischen Konstruktion |
