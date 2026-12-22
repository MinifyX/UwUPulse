# Security-Review 2026-12 (vor v1.2.0)

Umfang: alle Änderungen seit v1.1.0 in `uwupulse-core` (`/link`, `/ui`, Hub, Recorder, BLE), Update-Logik, iPhone- und Watch-App, Workflows und Signier-Skripte. Durchgeführt beim Release von Claude, nur anhand des Codes; keine zweite, unabhängige Prüfung. `uwupulse-proto` und das Link-Protokoll sind unverändert. Nicht geprüft: Abhängigkeiten im Detail, Verhalten auf echten Geräten.

| Schwere | Ort | Ursache | Fix | Stand |
|---|---|---|---|---|
| Low | `Cargo.lock` (`cookie`) | Dependabot-Hinweis zu 0.18.2. | 0.18.3. | behoben |
| Low | `apps/*/package.json` (Vite 5.4) | Mehrere Lücken im Entwicklungsserver, zwei davon kritisch bei `--host`. Betrifft nur die Entwicklung (Server nur auf localhost), nicht die ausgelieferte App. | Vite 6.4.6. | behoben |
| Info | `glib` 0.18 (GTK3 unter Linux, über Tauri) | Dependabot-Hinweis #1; behoben erst in 0.20, das Tauri 2 nicht nutzt. Die betroffene Funktion ruft UwUPulse nicht auf. | – | akzeptiert |
| Low | `uwupulse-core/src/config.rs`, `hub.rs` | Zwei gleichzeitige Änderungen konnten eine ältere Geräteliste über eine neuere schreiben: Ein entferntes iPhone wäre nach dem Neustart wieder gekoppelt gewesen. | Änderung und Schreiben laufen als ein Schritt (`Store::exclusive`). | behoben |
| Info | `server/link.rs` (Nachrichtenlimit) | Das feste Sekundenfenster trennte iPhones nach einem kurzen WLAN-Stau. | Token-Bucket: weiter 20/s im Schnitt, höchstens 80 auf einmal. Größen- und Verbindungsgrenzen unverändert. | behoben |
| Info | `server/mod.rs` | Bei belegtem Port war die OBS-Oberfläche nicht erreichbar. | Ersatzport nur auf `127.0.0.1` und nur mit Oberfläche; es gelten dieselben Secret-, Origin- und Loopback-Prüfungen. Das Secret geht nie an den Prozess, der den eigentlichen Port belegt. | behoben |
| Info | `testflight.yml` | Neuer Workflow mit Distributionszertifikat und API-Schlüssel. | Nur von Hand und nur auf `main`, Actions per SHA, Secrets nur im Schritt, der sie braucht, Schlüsselbund und Schlüssel werden immer gelöscht. | – |
| Info | `installers.yml`, `obs-plugin.yml` | `NYU_TOKEN` ist das erste Secret dort. | Nur Lesezugriff auf das Bilder-Repository; Pull Requests aus Forks bekommen es nicht. Fehlt es, baut alles ohne Nyu. | – |

## Ohne Befund

- `/ui`: Eine offene Kopplungsanfrage geht nur an die bereits angemeldete Oberfläche und nur, solange sie unbeantwortet ist.
- Beschädigte Datenbank: wird umbenannt, nicht gelöscht; feste Pfade im Datenordner.
- iPhone: Kopplung weiter nur nach Bestätigung, neue Links zeigen auf feste HTTPS-Adressen, keine neuen Berechtigungen.
- Keine Schlüssel, echten Hosts oder IPs im Diff.
