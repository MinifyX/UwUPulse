# App Store (iOS + watchOS)

Texte für App Store Connect (App-ID 6828874328). Sprachen: Englisch (Primär), Deutsch.

## Allgemein

| Feld | Wert |
|---|---|
| Kategorie | Health & Fitness (Sekundär: Utilities) |
| Preis | kostenlos, keine In-App-Käufe |
| Altersfreigabe | 4+ (alle Fragen „Nein“) |
| Datenschutz-URL | https://uwu.minifyx.de/uwupulse/privacy/ |
| Support-URL | https://github.com/MinifyX/UwUPulse/issues |
| Marketing-URL | https://uwu.minifyx.de/#uwupulse |
| Copyright | 2026 MinifyX |
| Apple-Silicon-Mac / Vision Pro | aus (nur iPhone + Watch; am Mac gibt es die Desktop-App) |
| App-Datenschutz | „Keine Daten erfasst“ (nichts verlässt das lokale Netz, kein Entwickler-Server) |
| Exportkonformität | Verschlüsselung nur zwischen eigenen Geräten des Nutzers (X25519 und ChaCha20-Poly1305 aus Apples CryptoKit) → nach Kategorie 5 Teil 2, Note 3 (Massenmarkt) ausgenommen; `ITSAppUsesNonExemptEncryption = false` passt |
| Review-Hinweis | siehe unten |

## English

**Name** (≤30): `UwUPulse`
**Subtitle** (≤30): `Your heart rate live on stream`
**Promotional text** (≤170):
> Send your heart rate from Apple Watch or a Bluetooth chest strap straight to your computer: OBS overlay, recording and a local API. No cloud, no account.

**Keywords** (≤100):
`heart rate,bpm,obs,overlay,stream,twitch,pulse,watch,chest strap,polar,streamer,widget,local,hrm`

**Description:**
> UwUPulse brings your heart rate from your Apple Watch or a Bluetooth chest strap to your computer – live, in your own network, with no cloud and no account.
>
> Pair your iPhone with the free UwUPulse desktop app for macOS, Windows or Linux by scanning a QR code. Start a session on your Watch or connect a chest strap, and your BPM appears on the desktop within a second.
>
> FOR STREAMERS
> • Ready-made overlays for OBS and other streaming software as a browser source
> • Presets, an editor and custom CSS
> • Heart animation that beats with your pulse
>
> RECORD AND USE YOUR DATA
> • Record sessions with min, max and average on your computer
> • Export as CSV or JSON
> • Local API and WebSocket for your own scripts and bots
>
> PRIVATE BY DESIGN
> • Everything stays in your local network, end-to-end encrypted between your devices
> • No server, no account, no tracking, no ads
> • Nothing is saved to Apple Health
> • Open source (MIT): github.com/MinifyX/UwUPulse
>
> WORKS WITH
> • Apple Watch (watchOS 11 or later). Live heart rate on the Watch runs as a workout, so it can count toward your Exercise ring
> • Bluetooth heart rate straps with the standard heart rate profile (e.g. Polar, Garmin, Wahoo)
>
> Requires the free UwUPulse desktop app on a computer in the same network.

**What's new:** `First release.` (nur falls App Store Connect danach fragt; bei der ersten Version tut es das nicht)

## Deutsch

**Name:** `UwUPulse`
**Untertitel** (≤30): `Dein Puls, live im Stream`
**Werbetext** (≤170):
> Schick deine Herzfrequenz von der Apple Watch oder einem Bluetooth-Brustgurt direkt an deinen Computer: OBS-Overlay, Aufzeichnung und lokale API. Ohne Cloud, ohne Konto.

**Schlüsselwörter** (≤100):
`herzfrequenz,puls,bpm,obs,overlay,stream,twitch,watch,brustgurt,polar,streamer,widget,lokal`

**Beschreibung:**
> UwUPulse bringt deine Herzfrequenz von der Apple Watch oder einem Bluetooth-Brustgurt auf deinen Computer – live, im eigenen Netzwerk, ohne Cloud und ohne Konto.
>
> Koppel dein iPhone per QR-Code mit der kostenlosen UwUPulse-Desktop-App für macOS, Windows oder Linux. Starte eine Sitzung auf der Watch oder verbinde einen Brustgurt, und dein Puls erscheint in unter einer Sekunde auf dem Desktop.
>
> FÜR STREAMER
> • Fertige Overlays für OBS und andere Streaming-Software als Browserquelle
> • Vorlagen, Editor und eigenes CSS
> • Herz-Animation im Takt deines Pulses
>
> AUFZEICHNEN UND WEITERVERWENDEN
> • Sitzungen mit Minimum, Maximum und Durchschnitt auf dem Computer aufzeichnen
> • Export als CSV oder JSON
> • Lokale API und WebSocket für eigene Skripte und Bots
>
> PRIVAT VON GRUND AUF
> • Alles bleibt im lokalen Netzwerk, Ende-zu-Ende verschlüsselt zwischen deinen Geräten
> • Kein Server, kein Konto, kein Tracking, keine Werbung
> • Nichts wird in Apple Health gespeichert
> • Open Source (MIT): github.com/MinifyX/UwUPulse
>
> FUNKTIONIERT MIT
> • Apple Watch (ab watchOS 11). Der Live-Puls läuft auf der Watch als Training und kann deshalb für deinen Trainingsring zählen
> • Bluetooth-Brustgurten mit Standard-Herzfrequenzprofil (z. B. Polar, Garmin, Wahoo)
>
> Benötigt die kostenlose UwUPulse-Desktop-App auf einem Computer im selben Netzwerk.

**Neu:** `Erste Version.`

## TestFlight

Actions → **TestFlight** → *Run workflow* auf `main` baut iPhone- und Watch-App mit Xcode 27, signiert sie und lädt sie hoch. Zur Prüfung eingereicht wird dabei nichts. Einmalig nötige Repository-Secrets (dieselben Werte wie bei UwUMail):

| Secret | Inhalt |
|---|---|
| `APPLE_DISTRIBUTION_P12` | Zertifikat „Apple Distribution“ als .p12, Base64 |
| `APPLE_P12_PASSWORD` | Passwort der .p12 |
| `APPLE_ASC_KEY_P8` | App-Store-Connect-API-Schlüssel (Inhalt der .p8), Rolle App Manager |
| `APPLE_ASC_KEY_ID`, `APPLE_ASC_ISSUER_ID` | Kennungen dazu |

Die Provisioning-Profile holt oder erneuert `apple/scripts/asc-profiles.mjs`. Am Mac geht stattdessen `apple/scripts/testflight.sh`.

## App Review: Feld „Notes“ (Englisch)

Antwort auf Guideline 2.1 „Information Needed – New App Submission“ (31.10.2026). Apple will sechs Angaben hier **und** die Bildschirmaufnahme. Höchstens 4000 Zeichen; der Text ersetzt den alten Inhalt des Feldes.

```text
UwUPulse shows the user's live heart rate on their own computer. No login, no account, no purchases, no server.

1. SCREEN RECORDING
Attached under App Review Information. Recorded on a physical iPhone with the latest iOS and a paired Apple Watch. It starts with launching the app and shows the permission prompts, a live session on the Apple Watch, pairing with the desktop app by QR code, and the heart rate arriving on the computer.

2. PURPOSE AND AUDIENCE
For live streamers who want to show their heart rate in their stream, and for people who want to see or record it on their computer while gaming or training at home. Similar tools send heart rate through a cloud service and need an account; UwUPulse sends it directly to the user's own computer inside the local network.

3. HOW TO SET UP AND TEST
No credentials or sample files are needed.
You need an Apple Watch (watchOS 11 or later) paired with the iPhone, or a Bluetooth chest strap with the standard heart rate profile.

Without a computer:
a) Open UwUPulse on the iPhone and on the Apple Watch.
b) On the iPhone, tap Home > Start on Apple Watch and allow Health access. Starting on the watch itself works too.
c) Wear the watch. After a few seconds the live heart rate appears on the watch and on the Home tab.
d) Tap Stop workout.
With a chest strap: open the Chest straps tab, allow Bluetooth, wear the strap and tap its name.

With a computer (Windows, macOS or Linux) in the same Wi-Fi:
a) Install the free desktop app: https://github.com/MinifyX/UwUPulse/releases/latest
b) Desktop app: Devices > Pair iPhone shows a QR code.
c) iPhone: Desktops > Scan QR code, and allow the camera and local network. Or tap the computer under Nearby and compare a 6-digit code.
d) Start a session as above. The heart rate appears in the desktop app under Live.

4. EXTERNAL SERVICES
None. No backend, analytics, advertising, AI, payment or login service and no third-party SDK. The Watch sends the heart rate to the iPhone with HealthKit workout mirroring and WatchConnectivity. The iPhone sends it to the paired computer over an end-to-end encrypted local connection (found with Bonjour). The About tab has links to our website and to GitHub, which open in the browser.

HealthKit: the Watch runs a workout session to measure live heart rate. The workout is discarded at the end; nothing is saved to Health, and no other health data is read.
Background Bluetooth keeps a connected chest strap delivering values while the iPhone is locked.

5. REGIONAL DIFFERENCES
None. The app works the same in every region. Languages: English and German.

6. REGULATED INDUSTRY / PROTECTED MATERIAL
Not applicable. UwUPulse is not a medical device, gives no diagnosis or health advice, and contains no third-party protected material. The name, icon and artwork are our own.
```

## Bildschirmaufnahme

Muss von einem **echten iPhone** mit aktuellem iOS stammen (kein Simulator, kein `-demo`) und mit dem Start der App beginnen. Am besten 1 bis 2 Minuten, ohne Schnitt.

Vorher:

1. TestFlight-Build der einzureichenden Version auf iPhone und Watch installieren. Eine ältere Installation vorher löschen, damit die Berechtigungsfragen im Video vorkommen.
2. Desktop-App 1.2.0 auf dem Computer öffnen, gleiches WLAN. Alte Kopplung auf dem Computer entfernen.
3. Am iPhone „Nicht stören“ einschalten, Bildschirmaufnahme ins Kontrollzentrum legen. Sprache Englisch hilft dem Prüfer, ist aber nicht Pflicht.

Ablauf:

1. Aufnahme starten, auf dem Homescreen kurz warten, **UwUPulse antippen**.
2. Startseite mit „Getting started“ zeigen, dann **Start on Apple Watch**, Health-Zugriff erlauben.
3. Warten, bis der Puls läuft (5 bis 10 Sekunden zeigen).
4. **Desktops → Scan QR code**, Kamera und lokales Netzwerk erlauben, QR-Code vom Computer scannen, „Paired“ zeigen.
5. Zurück zu **Home**: Puls und verbundener Computer. Danach, wenn möglich, den Computerbildschirm mit demselben Puls (Handyfoto oder zweites Video reicht).
6. Tab **Chest straps** kurz öffnen, Bluetooth erlauben (mit Gurt: verbinden).
7. Tab **About** zeigen (Datenschutz), zurück zu Home, **Stop workout**, Aufnahme beenden.

## Screenshots

Pflichtgrößen: iPhone 6,9" (1320×2868 oder 1290×2796), Apple Watch (z. B. Ultra 3: 422×514). Aufnahme im Simulator mit Startargument `-demo` (nur DEBUG), Ablage `apple/build/screens/` (nicht im Repo). Sie müssen die App in Benutzung zeigen (Guideline 2.3.3), nicht nur Titel oder leere Listen.

## Vor dem erneuten Einreichen

- [ ] Version in App Store Connect auf die des neuen Builds setzen (dort steht noch 1.0.0) und den Build auswählen
- [ ] „Notes“ durch den Text oben ersetzen, Bildschirmaufnahme als Anhang hochladen
- [ ] „Anmeldung erforderlich“ ist aus, Kontaktdaten stimmen
- [ ] Neue Fragen zur Altersfreigabe beantworten
- [ ] China: Angaben machen oder das Land abwählen
- [ ] Screenshots zeigen die aktuelle Oberfläche
- [ ] In der Nachricht von Apple kurz antworten, dass alle sechs Angaben in den Notes stehen, dann erneut einreichen
