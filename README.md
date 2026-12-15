# \# Development of an Electromagnetic Levitation System

# 

# \*\*Projektarbeit HS 2026 – ZHAW School of Engineering\*\*

# 

# | | |

# |---|---|

# | Autoren | Nicolas Cottet, Hannes Lagler |

# | Hauptbetreuung | Michael Peter |

# | Nebenbetreuung | Alberto Colotti |

# | Studiengang | Elektrotechnik |

# | Institut | Institut für Mechatronische Systeme (IMS) |

# 

# Dieses Repository enthält die im Rahmen der Projektarbeit entwickelten Programme, Simulationen, CAD-Modelle und Messdaten.

# 

# Die vollständige Projektdokumentation wird über Complesis abgegeben.

# 

# \## 1. Schnellzugriff

# 

# Die wichtigsten Dateien für die Wiederinbetriebnahme und Weiterentwicklung des Demonstrators sind nachfolgend aufgeführt.

# 

# | Beschreibung | Datei / Verzeichnis |

# |---|---|

# | Finale Regelung des Demonstrators | \[PLECS – Strom- und Höhenregelung](./00\_Plecs/Stromregler\_und\_Hoehenregler\_PID\_RTBox\_Fertig.plecs) |

# | FEMM-Simulationstool | \[FEMM-Schwebelabor](./02\_FEMM\_Simulation\_Spule/FEMM\_Schwebelabor/) |

# | Gespeicherte Simulationsaufbauten | \[Aufbauten](./02\_FEMM\_Simulation\_Spule/Gespeicherte\_Aufbauten/) |

# | Reglerauslegung | \[MATLAB / Simulink](./03\_Matlab\_Simulink\_Regler/) |

# | CAD-Gesamtbaugruppe | \[BG\_Gesammt.iam](./04\_3D\_Design/BG\_Gesammt.iam) |

# | Technische Zeichnungen des Elektromagneten | \[Topfkern](./04\_3D\_Design/Topfkern/) |

# | Messdaten und Auswertungen | \[Messungen](./05\_Diverse\_Messungen/) |

# | Pflichtenheft | \[Pflichtenheft\_PA.pdf](./06\_Doku\_Pflichtenheft/Pflichtenheft\_PA.pdf) |

# 

# \## 2. Inbetriebnahme des Demonstrators

# 

# Für den Betrieb des Demonstrators ist folgende PLECS-Datei zu verwenden.

# 

# \*\*\[Stromregler\_und\_Hoehenregler\_PID\_RTBox\_Fertig.plecs](./00\_Plecs/Stromregler\_und\_Hoehenregler\_PID\_RTBox\_Fertig.plecs)\*\*

# 

# Diese Datei enthält die finale Strom- und Höhenregelung sowie die implementierten Schutzfunktionen für den Betrieb mit der RT Box.

# 

# Die vollständige Schritt-für-Schritt-Anleitung befindet sich in der Projektdokumentation unter \*\*Anhang B – Inbetriebnahmeanleitung\*\*.

# 

# > \[!IMPORTANT]

# > Vor der Inbetriebnahme ist die Inbetriebnahmeanleitung vollständig zu lesen. Der Kugeldurchmesser muss im PLECS-Modell entsprechend der verwendeten Kugel in Zentimetern eingestellt werden.

# 

# Die weiteren PLECS-Dateien dienen der Entwicklung, der Untersuchung einzelner Regelkreise sowie der Durchführung von Messungen.

# 

# \## 3. FEMM-Simulationstool

# 

# Zur Simulation und Auslegung des Elektromagneten wurde eine grafische Benutzeroberfläche auf Basis von Python und FEMM entwickelt.

# 

# \### Programmverzeichnis

# 

# \[FEMM\_Schwebelabor](./02\_FEMM\_Simulation\_Spule/FEMM\_Schwebelabor/)

# 

# \### Programmstart

# 

# 1\. Den vollständigen Programmordner lokal herunterladen.

# 2\. FEMM und Python installieren.

# 3\. Die erforderlichen Python-Pakete installieren.

# 4\. \[Schwebelabor.pyw](./02\_FEMM\_Simulation\_Spule/FEMM\_Schwebelabor/Schwebelabor.pyw) öffnen.

# 

# Die erforderlichen Python-Pakete sind in der Datei \[requirements.txt](./02\_FEMM\_Simulation\_Spule/FEMM\_Schwebelabor/requirements.txt) aufgeführt.

# 

# Im Programmverzeichnis können diese mit folgendem Befehl installiert werden.

# 

# &#x20;   python -m pip install -r requirements.txt

# 

# \### Gespeicherte Aufbauten

# 

# Die während der Projektarbeit erstellten Simulationsaufbauten befinden sich im folgenden Verzeichnis.

# 

# \[Gespeicherte\_Aufbauten](./02\_FEMM\_Simulation\_Spule/Gespeicherte\_Aufbauten/)

# 

# \### Bedienungsanleitung

# 

# Eine ausführliche Bedienungsanleitung befindet sich in der Projektdokumentation unter \*\*Anhang C – Bedienungsanleitung zum FEMM-Schwebelabor\*\*.

# 

# Weitere Informationen sind direkt im Programmverzeichnis verfügbar.

# 

# \- \[README des Simulationstools](./02\_FEMM\_Simulation\_Spule/FEMM\_Schwebelabor/README.md)

# \- \[Berechnung des Kraftkennfeldes](./02\_FEMM\_Simulation\_Spule/FEMM\_Schwebelabor/KRAFTKENNFELD.md)

# \- \[Elektrische Berechnungen und Speichern](./02\_FEMM\_Simulation\_Spule/FEMM\_Schwebelabor/ELEKTRIK\_UND\_SPEICHERN.md)

# \- \[Impedanz und PWM](./02\_FEMM\_Simulation\_Spule/FEMM\_Schwebelabor/IMPEDANZ\_UND\_PWM.md)

# 

# \## 4. MATLAB und Simulink

# 

# Die MATLAB- und Simulink-Dateien befinden sich im Verzeichnis \[03\_Matlab\_Simulink\_Regler](./03\_Matlab\_Simulink\_Regler/).

# 

# | Datei | Beschreibung |

# |---|---|

# | \[Hoehenregler\_PLECS\_CSD.m](./03\_Matlab\_Simulink\_Regler/Hoehenregler\_PLECS\_CSD.m) | Auslegung des Höhenreglers mit dem Control System Designer |

# | \[Neuer\_Aufbau\_Regler.m](./03\_Matlab\_Simulink\_Regler/Neuer\_Aufbau\_Regler.m) | Reglerberechnungen für den neuen Aufbau |

# | \[current\_controller.m](./03\_Matlab\_Simulink\_Regler/current\_controller.m) | Stromreglerauslegung |

# | \[Spulenidentifikation.m](./03\_Matlab\_Simulink\_Regler/Spulenidentifikation.m) | Identifikation der Spulendynamik |

# | \[Statische\_Messungen.m](./03\_Matlab\_Simulink\_Regler/Statische\_Messungen.m) | Auswertung der statischen Messungen |

# | \[Statische\_Messungen\_Vergleich.m](./03\_Matlab\_Simulink\_Regler/Simulationen/Statische\_Messungen\_Vergleich.m) | Vergleich des simulierten und gemessenen Kraftkennfeldes |

# | \[kraftkennfeld.csv](./03\_Matlab\_Simulink\_Regler/Simulationen/kraftkennfeld.csv) | Simuliertes Kraftkennfeld aus FEMM |

# 

# Der Unterordner \[Altes\_System](./03\_Matlab\_Simulink\_Regler/Altes\_System/) enthält die Berechnungen und Modelle des ursprünglichen Versuchsaufbaus aus dem Jahr 1999.

# 

# \## 5. Mechanischer Aufbau und CAD

# 

# Die mechanische Konstruktion wurde mit Autodesk Inventor erstellt.

# 

# \[04\_3D\_Design](./04\_3D\_Design/)

# 

# | Datei | Beschreibung |

# |---|---|

# | \[BG\_Gesammt.iam](./04\_3D\_Design/BG\_Gesammt.iam) | Gesamtbaugruppe des Demonstrators |

# | \[BG\_Topfkern.iam](./04\_3D\_Design/Topfkern/BG\_Topfkern.iam) | Baugruppe des Topfkerns |

# | \[BG\_Topfkern.pdf](./04\_3D\_Design/Topfkern/BG\_Topfkern.pdf) | Technische Zeichnung des Topfkerns |

# | \[Mantel.pdf](./04\_3D\_Design/Topfkern/Mantel.pdf) | Fertigungszeichnung des Mantels |

# | \[Mittelpol.pdf](./04\_3D\_Design/Topfkern/Mittelpol.pdf) | Fertigungszeichnung des Mittelpols |

# | \[Plexiglas.pdf](./04\_3D\_Design/Sensor/Plexiglas.pdf) | Technische Zeichnung der Plexiglasplatte |

# 

# > \[!NOTE]

# > Zum Öffnen der Inventor-Baugruppen muss die bestehende Ordnerstruktur mit den zugehörigen Einzelteilen beibehalten werden.

# 

# \## 6. Messungen und Auswertungen

# 

# Die während der Projektarbeit aufgenommenen Messdaten und zugehörigen Auswertungen befinden sich im Verzeichnis \[05\_Diverse\_Messungen](./05\_Diverse\_Messungen/).

# 

# | Verzeichnis | Inhalt |

# |---|---|

# | \[Dynamische\_Messungen](./05\_Diverse\_Messungen/Dynamische\_Messungen/) | Schwebung, Störverhalten und Sollwertsprünge |

# | \[Statische\_Messungen\_Kugel](./05\_Diverse\_Messungen/Statische\_Messungen\_Kugel/) | Messungen der Magnetkraft und des Haltestroms |

# | \[Temperaturmessungen](./05\_Diverse\_Messungen/Temperaturmessungen/) | Kalibration des PT1000-Temperatursensors |

# | \[Rauschen\_Laser\_Sensor](./05\_Diverse\_Messungen/Rauschen\_Laser\_Sensor/) | Untersuchung des Sensorrauschens und der Filterung |

# | \[Totzeit\_Baumer\_Sensor](./05\_Diverse\_Messungen/Totzeit\_Baumer\_Sensor/) | Untersuchung der Sensordynamik und Totzeit |

# | \[Spule\_1999](./05\_Diverse\_Messungen/Spule\_1999/) | Messungen am ursprünglichen Elektromagneten |

# 

# \### Dynamische Messungen

# 

# Für die grafische Auswertung der dynamischen Messungen steht folgendes MATLAB-Skript zur Verfügung.

# 

# \[Plots.m](./05\_Diverse\_Messungen/Dynamische\_Messungen/Plots.m)

# 

# Die zugehörigen CSV-Dateien befinden sich im gleichen Verzeichnis.

# 

# \### Identifikation der Spulendynamik

# 

# | Datei | Beschreibung |

# |---|---|

# | \[Chirp\_Messung\_Spule.plecs](./00\_Plecs/Chirp\_Messung\_Spule.plecs) | PLECS-Modell zur Durchführung der Chirp-Messung |

# | \[Chirp\_Spule.mat](./00\_Plecs/Chirp\_Spule.mat) | Aufgezeichnete Messdaten |

# | \[Spulenidentifikation.m](./03\_Matlab\_Simulink\_Regler/Spulenidentifikation.m) | Auswertung der Messdaten |

# 

# \## 7. Weitere Projektdateien

# 

# | Verzeichnis | Inhalt |

# |---|---|

# | \[01\_Raspberry\_Pi\_Camera](./01\_Raspberry\_Pi\_Camera/) | Entwicklung einer kamerabasierten Kugelerkennung |

# | \[06\_Doku\_Pflichtenheft](./06\_Doku\_Pflichtenheft/) | Pflichtenheft der Projektarbeit |

# 

# \## 8. Benötigte Software

# 

# Je nach Anwendung wird folgende Software benötigt.

# 

# | Software | Anwendung |

# |---|---|

# | PLECS Standalone | Regelung und Betrieb des Demonstrators |

# | PLECS Coder | Codegenerierung für die RT Box |

# | MATLAB | Berechnungen, Reglerauslegung und Messdatenauswertung |

# | Simulink | Modellierung und Simulation |

# | FEMM | Magnetfeldsimulation |

# | Python | Ausführung des FEMM-Schwebelabors |

# | Autodesk Inventor | Bearbeitung der mechanischen Konstruktion |

