# Seam – Sicherheitsentwurf (vor dem ersten App-Code)

Stand 2026-10-08. Durchgang nach `rafter-secure-design` (Abhängigkeiten + Bedrohungsmodell STRIDE).
Format je Punkt: **entschieden / verworfen / warum**. Bei der Umsetzung `rafter-code-review` gegen
diese Liste laufen lassen.

## Was Seam ist und welche Macht es hat

Menüleisten-App für macOS 27, Magnet-Ersatz plus Mitziehen von Nachbarfenstern an einer
gemeinsamen Kante. Dafür braucht Seam die **Bedienungshilfen-Freigabe**. Mit ihr kann ein Prozess
die Oberfläche **aller** Apps lesen und Eingaben auslösen. Das ist das wertvollste Gut in diesem
Entwurf: Wer Seam übernimmt, erbt diese Freigabe. Fast jede Entscheidung unten verkleinert
deshalb, was Seam mit der Freigabe tut und wer Seam steuern kann.

## Datenfluss und Vertrauensgrenzen

```
[Nutzer: Maus, ⌃⌥-Kürzel]
   │ (1) globale Maus-Ereignisse, nur lesend        │ (2) registrierte Tastenkürzel
   ▼                                                ▼
[Seam] ──(3) AX lesen: Rolle, Lage, Größe ──▶ [Fenster fremder Apps]
   │   ──(4) AX schreiben: Lage, Größe ───────▶
   │
   ├──(5) Einstellungen ──▶ [UserDefaults, nur dieser Mac]
   └──(6) Update-Prüfung ─▶ [GitHub: appcast.xml, Release-ZIP]   (wie Kalli)
```

Grenzen: (1)/(2) Nutzer → Seam · (3)/(4) Seam ↔ fremde Apps (deren Daten sind **nicht
vertrauenswürdig**) · (6) Seam ↔ Netz.

## Entscheidungen

### E1 – Keine Tastatur mitlesen
- **Entschieden:** Tastenkürzel nur über `RegisterEventHotKey` (Carbon). macOS liefert Seam dann
  ausschließlich die registrierten Kombinationen, keine anderen Tasten.
- **Verworfen:** `CGEventTap` oder `NSEvent`-Monitor auf Tastenereignisse. Das wäre technisch ein
  Keylogger und bräuchte zusätzlich die Freigabe „Eingabeüberwachung“.
- **Warum:** Kein Pfad, über den Passwörter oder Texte durch Seam laufen können.

### E2 – Maus nur beobachten, nie verändern
- **Entschieden:** Für Andocken per Ziehen ein **passiver** Beobachter
  (`NSEvent.addGlobalMonitorForEvents` für Maustaste unten/ziehen/oben). Er kann Ereignisse
  weder schlucken noch verändern.
- **Verworfen:** aktiver `CGEventTap` (`.defaultTap`). Er könnte Klicks umleiten oder unterdrücken,
  und ein Fehler darin legt die ganze Maus lahm.
- **Ausnahme:** keine. Seam erzeugt **keine** synthetischen Maus- oder Tastaturereignisse. Das tat
  nur der Messprototyp in `spike/`, der nicht Teil der App ist.

### E3 – Von fremden Fenstern nur Form und Lage lesen
- **Entschieden:** Seam liest ausschließlich die Attribute Rolle, Unterrolle, Position, Größe,
  minimiert, Vollbild, die Fensterliste einer App (`AXWindows`), die fokussierte App und deren
  Fokusfenster (`AXFocusedApplication`, `AXFocusedWindow`) sowie die Prozess-ID. Positivliste im
  Code: `AXAttribute` in `AXAccess.swift`; `AXAllowlistTests` hält sie fest, die Lint-Regel
  `ax_nur_ueber_allowlist` verbietet jeden Lesezugriff daran vorbei (seit Code-Audit 09.10. auch
  die Mehrfach-, Parameter- und Namens-Varianten). *Nachgezogen 09.10.:* `AXWindow` (Elternfenster
  unter dem Zeiger) entfernt, die Funktion dazu war seit Phase 1 ungenutzt.
- **Verworfen:** Fenstertitel oder Inhalte (`AXValue`, `AXTitle`) lesen. Titel enthalten
  Mail-Betreffe, Dokumentnamen, Chat-Partner. Für Seam ist der Titel nie nötig, die AX-Referenz
  identifiziert das Fenster (Lehre aus dem Prototyp: Auswahl über die Referenz, nicht über die Lage).
- **Folge:** Nichts aus fremden Apps landet in Logs, Einstellungen oder Absturzberichten.

### E4 – Nur echte App-Fenster anfassen
- **Entschieden:** Nur Rolle `AXWindow` mit Unterrolle `AXStandardWindow`, nicht minimiert, nicht im
  Vollbild. Ausgeschlossen: Seams eigene Fenster, Dock, Kontrollzentrum, Spotlight, Systemdialoge
  (der Anmeldedialog `SecurityAgent` ist für AX ohnehin gesperrt).
- **Warum:** Ein Fenstermanager, der Dialoge oder Systemflächen verschiebt, ist ein Bedienproblem
  und kann Sicherheitsdialoge aus dem Sichtfeld schieben.

### E5 – Seam handelt nur auf eine Geste des Nutzers
- **Entschieden:** Fenster ändert Seam nur (a) nach einem Tastenkürzel, (b) beim Loslassen nach
  einem Ziehen in eine Andockzone, (c) beim Loslassen nach dem Ziehen einer gemeinsamen Kante.
  Kein selbsttätiges Umordnen im Hintergrund.
- **Ziel begrenzt:** Kürzel, Teilen und mitgesetzte Partner werden auf den sichtbaren Bereich
  (`visibleFrame`) begrenzt. Beim Mitziehen behält ein Nachbar seine abgewandte Kante (Seam setzt
  sie nicht neu). Nach jedem Setzen wird zurückgelesen (`setVerified`) und mit dem Ist-Wert
  weitergerechnet (Prototyp: Helium übernahm eine Position nicht).
- *Nachgezogen 08.10. nach rafter-code-review:* Partner beim Kürzel-Mitsetzen waren nicht
  begrenzt; jetzt `intersection(visible)`.

### E6 – Keine Rückkopplung, kein Blockieren
- **Stand 08.10.:** Nachbarn werden **nur beim Loslassen** gesetzt, nicht live (Michaels
  Entscheidung nach Messungen mit Outlook/Edge; die Live-Mechanik mit Lese-Faden, Taktbremse und
  Konturen ist ausgebaut). Damit gibt es während einer Geste keine Schreibvorgänge auf Nachbarn
  und keine Echo-Schleife.
- **Weiterhin:** (a) Nur das führende Fenster (das zuerst Bewegung meldet) zählt; Meldungen der
  anderen Kandidaten werden ignoriert. (b) Alle Setzvorgänge laufen auf EINER gemeinsamen
  Warteschlange (`NeighborWriter`), nie auf dem Hauptthread: Outlook antwortete bis 56 ms je
  Setzen. (c) Kann ein Fenster nicht folgen (Mindestgröße), bleibt die Kante an dieser Stelle
  (`Geometry.resolveMinimum`), statt dass Fenster überlappen. (d) Nachprüfung höchstens
  5 Versuche, zusammen ~1,5 s; Abbruch, sobald die Lage sitzt und die Größe stabil abweicht.

### E7 – Niemand außer dem Nutzer steuert Seam
- **Entschieden:** In Phase 1 **keine** Fernsteuerung: kein URL-Schema, kein AppleScript-Wörterbuch,
  kein XPC-Dienst, keine Kurzbefehle-Aktionen, kein lokaler Port.
- **Warum:** Jede dieser Schnittstellen würde anderen Programmen erlauben, die Bedienungshilfen-
  Freigabe von Seam zu benutzen (Confused Deputy). Kommt später eine dazu, braucht sie einen eigenen
  Durchgang durch dieses Dokument.

### E8 – Seam selbst gegen Übernahme härten
- **Entschieden:** Hardened Runtime **ohne** Ausnahmen (keine `disable-library-validation`, keine
  `allow-dyld-environment-variables`), Developer ID, notarisiert. Keine Plugins, kein
  Nachladen von Code.
- **Warum:** Wer Code in Seam einschleust, erbt die Bedienungshilfen-Freigabe.

### E9 – Updates wie Kalli
- **Entschieden:** Sparkle, Appcast im Repo, EdDSA-Signatur Pflicht mit
  `SUVerifyUpdateBeforeExtraction`, automatische Suche ab Werk aus und beim ersten Mal gefragt.
  Vollständige Begründung in Kallis `docs/AUTO-UPDATE-DESIGN.md`, gleiche Vorlage.
- **Einziger Netzwerkzugriff** der App ist diese Update-Prüfung.
- **Umgesetzt 2026-10-08 (0.1.0):** Sparkle 2.10.0 `exactVersion`, `Package.resolved` im Repo
  (Sparkle-Revision `eef1a539`), `SUFeedURL` = `raw.githubusercontent.com/miwixyz/Seam/main/appcast.xml`,
  `SUPublicEDKey` derselbe öffentliche Schlüssel wie Kalli/Tippi, `SUVerifyUpdateBeforeExtraction`
  = YES, `SUEnableAutomaticChecks` nicht gesetzt. Abweichung von Kalli: keine Mitteilung bei
  gefundenem Update (Seam fragt keine Mitteilungs-Erlaubnis an), stattdessen Menüeintrag; Sparkle
  zeigt für automatische Prüfungen nie selbst ein Fenster. Im Testlauf startet der Updater nicht.
  `release.sh` prüft die Appcast-Signatur kryptografisch gegen das ausgelieferte ZIP.

### E10 – Gespeicherte Daten
- **Entschieden:** Nur Einstellungen in UserDefaults (Kürzel an/aus, Abstand, Schalter). Die
  „ursprüngliche Größe“ zum Wiederherstellen liegt **nur im Speicher**, an die AX-Referenz gebunden,
  und ist nach einem Neustart weg.
- **Verworfen:** Fensterlagen dauerhaft speichern (Layouts). Das wäre eine Liste, welche Apps Michael
  wann wie nutzt. Erst mit eigenem Durchgang, falls je gewünscht.

### E11 – Protokoll ohne Inhalte
- **Entschieden:** `os.Logger` mit Kategorie je Bereich, protokolliert werden Aktion, Zielzone,
  Bildschirm und Bundle-ID der App (öffentlich). Keine Titel (gibt es nach E3 gar nicht), keine
  Mauskoordinaten in Dauerschleife (nur je Geste Anfang/Ende).

### E12 – Geteiltes Paar folgt dem Nutzer (0.2, Durchgang 2026-10-09)

Michael, 09.10., Ideen aus WindowGlue (MIT, nur gelesen, kein Code übernommen): Paar kommt
gemeinsam nach vorn, wird gemeinsam minimiert, löst sich sauber auf.

- **Ausnahme zu E5, eng gefasst:** Seam reagiert hier auf eine Handlung des Nutzers *in einer
  anderen App* (Fenster anklicken, minimieren), nicht auf eine Seam-Geste. Erlaubt nur für Paare,
  die der Nutzer selbst mit ⌃⌥S gebildet hat (Naht verschieben behält das Paar). Nicht für
  Andocken per Ziehen und nicht für mitgesetzte Nachbarn. Schalter „Geteilte Fenster bleiben
  zusammen“ (ab Werk an); aus = keine Paare, keine Beobachter.
- **Was Seam dabei tun darf (Positivliste, Test + Lint-Regel wie E3):** genau eine Aktion,
  `AXRaise` auf das Partnerfenster, und genau ein geschriebenes Attribut neben Lage/Größe,
  `AXMinimized`. **Kein** App-Aktivieren, kein Fokuswechsel, keine Lage- oder Größenänderung,
  keine synthetischen Ereignisse (E2 bleibt).
- **Verworfen:** WindowGlues Weg, die Partner-App kurz zu aktivieren und den Fokus zurückzugeben.
  Gemessen 09.10. (macOS 27, Spike mit Finder/Rechner/Systeminformationen/Aktivitätsanzeige):
  `AXRaise` allein hebt das Fenster einer nicht aktiven App über ein verdeckendes Fenster, die
  vordere App bleibt vorn (56–77 ms); Kontrolle ohne `AXRaise`: Reihenfolge unverändert. Der
  Rechner meldete −25205 und wurde trotzdem gehoben → Rückgabewert nur protokollieren.
- **Beobachtet (zusätzlich zu E2):** je Partner-App ein `AXObserver` für „Fokusfenster gewechselt“,
  je Paarfenster „minimiert“, „wiederhergestellt“, „zerstört“; dazu `NSWorkspace`-Meldungen
  „App aktiviert / beendet / ausgeblendet“. Beim Aktivieren liest Seam nur `AXFocusedWindow`
  der App (steht schon auf der E3-Liste). Keine neuen Leseattribute.
- **Auflösen:** Fenster zerstört, App beendet oder ausgeblendet, neues ⌃⌥S erfasst eines der
  Fenster, Schalter aus, oder die beiden stehen beim nächsten Anlass nicht mehr Kante an Kante
  (dann kein Anheben, Paar weg). So kann ein altes Paar nie ein Fenster an einer unerwarteten
  Stelle nach vorn holen.
- **Rückkopplung (E6):** Seam-eigene Schreibvorgänge erzeugen Meldungen (Minimieren des Partners,
  bei Paaren derselben App auch Fokus). Jedes Fenster, auf das Seam gerade wirkt, wird ignoriert,
  solange die Abfolge läuft (`inFlight`), und danach noch 0,6 s; Minimieren nur, wenn der
  Ist-Zustand abweicht. Ein nicht lesbarer Rahmen (AX-Zeitlimit) löst das Paar NICHT auf.
- **Daten (E10):** Paare nur im Speicher, an AX-Referenzen gebunden, nach Neustart weg. Protokoll
  (E11): Anlass + Bundle-IDs, keine Titel.
- **STRIDE-Nachtrag:** *S* – eine App meldet einen Fokuswechsel, den es nicht gab → schlimmstenfalls
  wird das Partnerfenster angehoben. *D* – hängende App: Anheben/Minimieren auf der Setz-Warteschlange.
  Die Lesezugriffe zur Entscheidung (Fokusfenster, Rahmen, minimiert) laufen synchron auf dem
  Hauptthread, je auf 0,25 s begrenzt (globales Zeitlimit beim Start, Code-Audit 09.10.). *E* –
  keine neue Steuerschnittstelle (E7 bleibt).

- **Umsetzung 09.10. geprüft** (`rafter-code-review` gegen E12, Sichttest mit Testkopie):
  Positivliste `AXActionName` = nur `AXRaise` (Test), Lint-Regel `ax_schreiben_nur_ueber_axaccess`
  (Positivfall mit Attrappe ausgelöst). Gemessen: Partner liegt nach Klick bzw. Aktivieren über dem
  verdeckenden Fenster (Fensterliste alle 20 ms, ~160 ms nach Klick); erster Entwurf hob zu früh an
  (vor dem Umsortieren durch die Aktivierung) → Anheben nach 150 + 400 ms. Paar derselben App lief
  zunächst 6 Runden hin und her → Echo-Sperre zusätzlich ab Ende der Abfolge, danach 1 Anheben.
  Minimieren/Wiederherstellen je 1 Meldung. Auflösen bei „nicht mehr nebeneinander“, „Fenster
  geschlossen“, „App beendet“ gemessen. Fund aus der Prüfung: Beobachter wurde im eigenen Rückruf
  freigegeben → bis zum nächsten Durchlauf gehalten. `rafter run` steht aus (Kontingent bis 26.10.).

### E13 – Hintergrund abdunkeln (0.2, Durchgang 2026-10-09)

Michael, 09.10.: „so etwas wie HazeOver“, bei Paaren bleiben beide hell. Ab Werk **aus**.

- **Entschieden:** je Bildschirm ein randloses, halbdurchsichtiges Fenster (Ebene `.normal`,
  `ignoresMouseEvents`, kann nie Fokus bekommen), per `order(.below, relativeTo:)` direkt unter das
  oberste Fenster der vorderen App bzw. unter den Paar-Partner (E12) einsortiert. Seam verändert
  dabei **kein** fremdes Fenster: nur die Stapelposition des eigenen.
- **Gelesen (neu):** aus der Fensterliste des Systems (`CGWindowListCopyWindowInfo`) nur Nummer,
  Prozess-ID, Ebene und Lage. **Nie** `kCGWindowName`/`kCGWindowOwnerName` (Lint-Regel
  `keine_fenstertitel`). Ohne Bildschirmaufnahme-Freigabe liefert macOS Titel ohnehin nicht, und
  Seam fragt diese Freigabe nicht an. Dazu `AXFocusedWindow` der vorderen App (schon auf E3).
- **Beobachtet:** App aktiviert, Space gewechselt, Bildschirme geändert, in der vorderen App
  Fokus/Hauptfenster gewechselt und Fenster erzeugt (AX, passiv); Selbstheilung 1×/s
  (Fensterliste lesen, nur bei Abweichung neu einsortieren).
- **Verworfen:** Inhalte erkennen (Bildschirmaufnahme) — braucht eine weitere Freigabe, ohne Nutzen.
- **Grenzfälle:** Schreibtisch vorn (kein Fokusfenster) → keine Abdunklung. **Ab 0.5.5
  (12.10., Flacker-Fix):** Schreibtisch = vordere App ist der Finder (Vergleich der Kennung aus
  `NSWorkspace.frontmostApplication`, kein AX, nichts gespeichert, im Protokoll nur die
  Prozessnummer). Jede andere App ohne Fenster bzw. ohne Fokusfenster lässt die Abdunklung stehen,
  solange das alte Ziel noch direkt darüber liegt (`DimPlan.keepWithoutTarget`); ist es weg, geht
  sie aus, sonst läge sie über allem. Eigene Fenster
  (Hilfe) bleiben hell. Abdunkel-Fenster gehören Seams Prozess und fallen damit aus jeder
  Fenstersuche (`ownPID`-Filter in WindowFinder/DragController).
- **STRIDE:** *I* – keine Titel/Inhalte, s. o. *D* – Fenster nimmt keine Ereignisse an; Fehler
  im Einsortieren dunkelt schlimmstenfalls das falsche Fenster ab, Abhilfe: Schalter aus.
  *E* – keine neue Berechtigung, keine Steuerschnittstelle.
- **Umsetzung 09.10. geprüft** (`rafter-code-review`, Sichttest): Lint-Regel `keine_fenstertitel`
  (Positivfall mit Attrappe ausgelöst), `DimPlan` getestet (10 Tests). Gemessen über die
  Fensterliste: einzelnes Fenster vorn → Abdunklung direkt darunter; andere App vorn → Paar
  dahinter abgedunkelt; Paar vorn → beide hell; Schalter über das Menü aus/an wirkt sofort;
  Leerlauf 0,2 % (aus) bzw. 0,6 % CPU (an, Selbstheilung 1×/s). **Nicht gemessen:** Schreibtisch
  vorn, mehrere Bildschirme, Space-/Vollbild-Wechsel. Kein fremdes Fenster wird verändert, keine
  Titel gelesen (Fensterliste nur Nummer/Prozess/Ebene/Lage).
- **Ab 0.6 (16.10.) Abdunkeln je Bildschirm, App und Space** (Michael: „für unterschiedliche
  Monitore wählen“, dazu „Apps nie abdunkeln“, „je Space an/aus“, „alle Fenster der aktiven App
  hell“, „Stärke je Monitor“). Durchgang `rafter-secure-design` vor dem Code:
  - **Je Bildschirm** Art (ganz dunkel / oberstes Fenster hell / aus) und Stärke. Schlüssel ist
    die Bildschirm-UUID von macOS (`CGDisplayCreateUUIDFromDisplayID`, dieselbe wie in E14),
    nicht der Name; der Name (`NSScreen.localizedName`) wird nur angezeigt, nie gespeichert.
    „Oberstes Fenster hell“ (`DimPlan.screenTargets`): Ziel ist das oberste Fenster, das
    überwiegend auf dem Bildschirm liegt, nur normale Apps (`activationPolicy == .regular`),
    mindestens 50 × 50 pt, nicht Seams eigene.
  - **Helle Fenster hinter anderen** (Apps nie abdunkeln, alle Fenster der aktiven App): Das
    Abdunkel-Fenster zeichnet Löcher. Maler-Verfahren von hinten nach vorn (`DimPlan.paints`):
    helles Fenster = Loch, darüberliegendes anderes Fenster = wieder dunkel. Nur Rechtecke aus
    der Fensterliste, kein Bildinhalt.
  - **Gelesen (neu):** die Bundle-ID der App hinter einer Prozessnummer
    (`NSRunningApplication.bundleIdentifier`), nur wenn die Liste „nie abdunkeln“ nicht leer ist,
    nur zum Vergleich mit dieser Liste, im Speicher je Lauf zwischengespeichert, nie protokolliert.
    Je Space nur die Kennung des aktuellen Space je Bildschirm über `SpaceReader` (E14, nur lesend).
    Das Fenster „Abdunkeln“ zeigt zum Hinzufügen die laufenden normalen Apps (`AppChoice.running()`,
    Name + Bundle-ID, nur im Speicher und in der Anzeige, wie E16).
  - **Gespeichert (neu, UserDefaults):** Bildschirm-UUID → Art/Stärke, Bundle-IDs der hell
    bleibenden Apps (von Hand gewählt), Space-Schlüssel ohne Abdunkeln. Keine Namen, keine Titel.
  - **STRIDE:** *T* – von außen veränderte Werte werden beim Laden verworfen: Art nur aus der
    festen Liste, Stärke nur 20/35/50, Bundle-IDs über `LinkRules.isBundleID`, höchstens 50 Apps,
    100 Spaces, 20 Bildschirme, Schlüssel höchstens 80 Zeichen. *I* – keine Titel/Inhalte, keine
    App-Namen im Protokoll. *D* – Löcher werden nur bei geänderter Lage neu gezeichnet
    (Selbstheilung 1×/s vergleicht den Plan). *E* – keine neue Berechtigung, kein AX-Aufruf in
    Hintergrund-Apps; weiter wird kein fremdes Fenster verändert.
  - **Grenzfälle:** Bildschirm ohne Fenster bei „oberstes hell“ → ganz dunkel. Alle Bildschirme
    aus → keine Abdunklung. Kommt eine App ohne Fenster nach vorn, bleibt die Abdunklung stehen,
    solange jedes Ziel noch direkt darüber liegt (0.5.5-Regel, jetzt je Bildschirm).
  - **`rafter-code-review` 16.10.** (unabhängiger Prüfer, nur lesend): 0 kritisch/hoch/mittel,
    6 niedrig, alle vor dem Release behoben — Laden ohne `uniqueKeysWithValues` (Absturz bei
    doppelten Schlüsseln), Obergrenze während des Durchlaufs und über ein Set (vorher quadratisch),
    Schlüssellänge in Bytes und ohne Steuerzeichen, Obergrenze 20 Bildschirme auch beim Schreiben,
    leere Bundle-ID nicht zwischenspeichern, „normale App?“ über die Läufe zwischenspeichern
    (Selbstheilung). `-dumpDim` (Messpunkt) nur unter `#if DEBUG`, nach dem Release am Binary
    geprüft. Die CPU-Angabe oben (0,6 %) stammt aus 0.2 und ist für 0.6 nicht neu gemessen.
- **Ab 0.6.1 (16.10., Blitzen in Browsern):** Ziel ist das Fokusfenster der vorderen App, über
  seine Lage in der Fensterliste gefunden (`AXFocusedWindow` + Rahmen, beides schon E3), nicht mehr
  das oberste Fenster der App. Fenster unter 50 × 50 pt sind nie Ziel. Ohne Fokusfenster bleibt
  das alte Ziel, solange es zur vorderen App gehört (nur der Finder/Schreibtisch hebt auf). Nach
  dem Einsortieren prüft Seam die Lage nach 50 ms, höchstens drei Nachkorrekturen in Folge. Nichts
  Neues gelesen. Gemessen mit Testkopie + Fensterlisten-Messung alle 20 ms (Helium: Linkanzeige,
  Download-Liste, „Sichern unter“ öffnen/abbrechen): Abdunklung nie weg, vorher 130 ms bzw. 0,2–0,3 s.

### E14 – Namen für Spaces (0.3, Durchgang 2026-10-09)

Michael, 09.10.: 5–8 Spaces (Arbeit, Privat, Produktivität, Social, Media, Grafik, Text), Name des
aktuellen Space in der Menüleiste. Vorbilder gelesen: NameSpace (MIT), spaces-renamer (verworfen:
Plugin im Dock, braucht abgeschalteten Systemschutz SIP).

- **Entschieden:** Liste der Spaces und aktiver Space über die **nicht dokumentierte**
  CGS-Schnittstelle (`CGSMainConnectionID`, `CGSCopyManagedDisplaySpaces`), **nur lesend**.
  Gemessen 09.10. unter macOS 27: liefert je Bildschirm die Spaces in Mission-Control-Reihenfolge,
  den aktuellen Space und je Space eine UUID, die macOS in `com.apple.spaces.plist` dauerhaft
  speichert. Alle Aufrufe in einer Datei (`SpaceReader.swift`), Lint-Regel
  `private_schnittstelle_nur_spacereader` (`@_silgen_name` nur dort).
- **Schlüssel für Namen:** UUID des Space (überlebt „Spaces automatisch neu anordnen“, anders als
  NameSpace, das nach Position zählt). Der ursprüngliche Schreibtisch hat eine leere UUID →
  Schlüssel `haupt:<Bildschirmkennung>`.
- **Verworfen:** per Klick zu einem Space wechseln. Ginge nur mit künstlichen Tastendrücken (E2)
  oder schreibenden privaten Aufrufen, die den Dock-Zustand durcheinanderbringen.
- **Ausfall:** Liefert die Schnittstelle nichts (z. B. nach einem macOS-Update), blendet Seam die
  Funktion aus und protokolliert es einmal. Kein Absturz, keine falschen Namen.
- **Daten (E10, erweitert):** Namen sind Eingaben des Nutzers, gespeichert in UserDefaults
  (UUID → Name, höchstens 40 Zeichen, Steuerzeichen entfernt). Nichts von fremden Apps.
- **STRIDE:** *T* – Namen in UserDefaults verändert (gleicher Nutzer) → zeigt nur anderen Text.
  *D* – private Schnittstelle hängt/ändert sich → Aufruf nur bei Space-Wechsel, App-Aktivierung,
  Bildschirmänderung und beim Öffnen von „Spaces benennen“ (gemessen 0,05 ms), Ausfall s. o.
  *E* – keine neue Berechtigung; die Schnittstelle liest nur Kennungen, keine Inhalte.
- **Umsetzung 09.10. geprüft** (`rafter-code-review`, Sichttest): Rohdaten nur über `as?` gelesen,
  fremde Strukturen ergeben eine leere Liste statt Absturz (Test). Namen beim Laden und Setzen
  bereinigt (Test). Lint-Regel `private_schnittstelle_nur_spacereader` (Positivfall ausgelöst).
  Gemessen: Anzeige folgt dem Space-Wechsel (gegengeprüft mit unabhängigem Leser), Menü mit Häkchen
  beim aktuellen, Fenster „Spaces benennen“ mit 4 Feldern, Eingabe landet bereinigt unter der UUID.
  Nicht gemessen: mehrere Bildschirme, Neustart (UUID-Beständigkeit nur aus `com.apple.spaces.plist`
  geschlossen), Vollbild-Spaces.

### E15 – Befehle aus dem Popover (0.4, Durchgang 2026-10-09 nach Code-Audit)

0.4 ersetzt das Systemmenü durch ein Glas-Popover mit Kacheln.

- **Ziel:** Ein Kachel-Klick wirkt auf das Fokusfenster der vorderen fremden App, sonst der
  zuletzt vorderen (`lastTargetPID`). Gemessen 09.10.: Bei offenem Popover bleibt laut
  `NSWorkspace` die App davor vorn, für die Bedienungshilfen hat aber das Popover den Fokus.
- **App-Aktivierung (Ausnahme zu E12, eng):** Nur wenn die Ziel-App nicht ohnehin vorn ist,
  aktiviert Seam sie, damit der Nutzer nach dem Klick dort weiterarbeitet. Nur auf einen Klick
  des Nutzers, nie selbsttätig.
- **Befehl statt Kürzel:** Das Popover übergibt den Befehl selbst (Code-Audit C1). Seine
  Ausrichtung Quer/Hochkant stellt sich beim Öffnen auf den Bildschirm des Zielfensters.
- **Beendete App:** `lastTargetPID` wird bei „App beendet“ gelöscht, eine wiederverwendete
  Prozessnummer trifft nie eine andere App.
- **Eigene Fenster:** weder Kürzel noch Popover wirken auf Seams Fenster (E4, `focusedWindow()`
  schließt die eigene Prozess-ID aus, seit Code-Audit 09.10.).

### E16 – Links verteilen wie Velja (0.5, Durchgang 2026-10-10, VOR dem Code)

Michael, 10.10.: Velja ersetzen und „alles in einem Werkzeug“, bewusst **in Seam** (Rückfrage zur
eigenen App gestellt, Antwort: in Seam). Umfang v1: Regeln nach Website, Regeln nach Quell-App,
Browser-Auswahl bei gedrückter Fn-Taste, Tracking-Parameter entfernen. **Nicht** in v1: Kurzlinks
auflösen, Browser-Profile, Privatfenster, Verlauf, eigenes URL-Schema, Kurzbefehle-Aktionen,
Browser-Erweiterungen, JavaScript-Umschreibregeln.

**Was sich gegenüber E7 ändert:** Seam wird Standardbrowser für `http`/`https`. Damit kann
**jedes** Programm Seam eine Eingabe schicken (`open https://…`). Das ist genau die
Steuerschnittstelle, die E7 ausschließt. Sie ist nur vertretbar, wenn diese Eingabe die
Bedienungshilfen-Freigabe nie erreicht.

```
[beliebige App] ──(7) Apple Event „GetURL“ + Absender-PID ──▶ [Seam: LinkRouter]
                                                              │ kein AX, keine Fenster fremder Apps
[Nutzer: Fn gedrückt?] ──(8) Zustand der Sondertasten ──────▶ │
                                                              ▼
                          ──(9) NSWorkspace.open(url, Browser) ──▶ [Browser]
[Einstellungen] ──(10) Regeln, Standard-Browser ──▶ [UserDefaults]
```

- **E16a – Abschottung (Kern):** Der Link-Weg ist ein eigener Baustein (`LinkRouter`, reine
  Logik ohne AppKit in `LinkRules`). Er ruft **nie** AX auf, bewegt keine Fenster, aktiviert keine
  App außer dem Ziel-Browser über `NSWorkspace.open`. Lint-Regel: `AXUIElement` und
  `AXAccess` sind in den Link-Dateien verboten. Einzige Wirkung eines Links: „diese Adresse in
  diesem Browser öffnen“ — das kann jede App ohnehin selbst.
- **E16b – Nur http/https, Größe begrenzt:** Annahme nur, wenn `URLComponents` die Adresse
  parst, Schema genau `http` oder `https`, Host nicht leer, Länge ≤ 32 768 Zeichen. Alles andere
  wird verworfen und einmal ohne Inhalt protokolliert. Kein `file:`, kein `javascript:`, keine
  fremden Schemata werden je weitergereicht. Kein Shell-Aufruf, kein `Process`.
- **E16c – Keine Schleife:** Ziel ist nur eine App, die macOS selbst für https **und**
  HTML-Dateien meldet (`NSWorkspace.urlsForApplications(toOpen:)`), **ohne Seam selbst** und
  **ohne andere Link-Verteiler wie Velja** (würden zurückreichen). Ausschluss kleingeschrieben
  verglichen — gemessen 10.10.: Velja heißt `com.sindresorhus.Velja`, die erste Liste ließ es
  durch; nur https ließ auch ChatGPT/Codex und Downie als „Browser“ zu. Gespeicherte Regel mit fehlender oder ungültiger
  Ziel-App → Standard-Browser. Fehlt auch der → Auswahlfenster.
- **E16d – Kein Netz:** Seam ruft Links nie selbst ab (keine Kurzlink-Auflösung, keine
  Vorschau, kein Favicon). Netzwerkzugriff bleibt allein die Update-Prüfung (E9). Damit
  entfällt SSRF ganz.
- **E16e – Regeln nach Website:** Vergleich nur über den Host, kleingeschrieben, ohne
  abschließenden Punkt. Eine Regel `cineweb.de` trifft `cineweb.de` und `*.cineweb.de`, nur an
  der Punktgrenze (nicht `evilcineweb.de`, nicht `cineweb.de.evil.com`). Keine regulären
  Ausdrücke (kein ReDoS, keine Überraschung). Erste passende Regel in der Reihenfolge der Liste
  gewinnt; Regel mit Website **und** Quell-App muss beides erfüllen.
- **E16f – Regeln nach Quell-App:** Absender aus dem Apple Event (`keySenderPIDAttr` →
  `NSRunningApplication.bundleIdentifier`). Das ist **Komfort, keine Sicherheitsgrenze**: ein
  lokales Programm kann einen Link auch über eine andere App auslösen lassen. Schlimmster Fall:
  ein Link öffnet im falschen Browser. Fehlt der Absender → nur Website-Regeln gelten.
- **E16g – Fn-Auswahl ohne Tastatur mitzulesen (E1 bleibt):** Seam liest beim Eintreffen des
  Links einmal `NSEvent.modifierFlags` (Zustand, keine Ereignisse, keine Freigabe
  „Eingabeüberwachung“). Das Auswahlfenster ist ein eigenes Fenster; Buchstaben-Tasten wirken
  nur, solange es den Fokus hat. ⌘-Klick auf einen Browser legt eine Website-Regel an. Escape oder
  Fokusverlust → Link wird **nicht** geöffnet (lieber nichts als im falschen Browser).
  Die Adresse wird im Fenster angezeigt, gekürzt, als reiner Text.
- **E16h – Tracking-Parameter:** feste Liste im Code (`utm_*`, `fbclid`, `gclid`, `dclid`,
  `msclkid`, `mc_cid`, `mc_eid`, `igshid`, `twclid`, `ttclid`, `yclid`, `_hsenc`, `_hsmi`,
  `mkt_tok`, `si` nur bei `youtu.be`/`open.spotify.com` …), keine nachgeladene Liste. Nur
  Abfrage-Parameter werden entfernt, Schema/Host/Pfad/Fragment bleiben unverändert. Schalter,
  ab Werk an. Test: signierte Adressen (z. B. `X-Amz-Signature`) bleiben byte-gleich.
- **E16i – Daten (E10, erweitert):** UserDefaults: Liste der Regeln (Codable, höchstens 200,
  Website ≤ 253 Zeichen, nur Bundle-IDs als Ziel), Standard-Browser (Bundle-ID), Schalter. Beim
  Laden unbekannte Felder ignoriert, ungültige Einträge verworfen (Test). Kein Verlauf der
  geöffneten Links.
- **E16j – Protokoll (E11):** nie die Adresse, nie der Host. Protokolliert: „Link angenommen /
  verworfen (Grund)“, Regel-Nummer, Ziel-Bundle-ID.
- **E16k – Standardbrowser setzen/zurückgeben:** Nur auf Klick des Nutzers
  (`NSWorkspace.setDefaultApplication(at:toOpenURLsWithScheme:)`, macOS fragt selbst nach).
  Schaltet Michael die Funktion aus, gibt Seam die Rolle an den gewählten Standard-Browser
  zurück. Läuft Seam nicht, startet macOS es beim nächsten Link — dabei startet nur der
  Link-Weg sofort, Fenster-Funktionen wie bisher.

**STRIDE (Grenze 7–10):**

| | Bedrohung | Antwort |
|---|---|---|
| **S** | App gibt sich als andere Quell-App aus | E16f: Folge ist nur ein anderer Browser |
| **T** | Regeln in UserDefaults manipuliert (gleicher Nutzer) | E16c/E16i: Ziel nur http-fähige App ohne Seam/Velja; nichts Ausführbares gespeichert |
| **R** | – | Einzelnutzer, E16j |
| **I** | Adressen landen im Protokoll | E16j: nie |
| **I** | Tracking-Entfernung verändert Adresse unerwartet | E16h: nur Abfrage-Parameter aus fester Liste, Schalter |
| **D** | Link-Flut (Schleife, 1000 × `open`) | E16c verhindert die Schleife; Auswahlfenster nur eines zur Zeit — seit 0.5.1 ersetzt ein neuer Link die offene Auswahl (vorher Standard-Browser bzw. verloren). Öffnen nur auf Wahl des Nutzers, 0,4 s Sperrzeit |
| **D** | Seam hängt → kein Link öffnet sich | Link-Weg auf dem Hauptthread ohne AX-Aufrufe, Entscheidung < 1 ms (Messung im Test); Ausfall = einmal Velja oder Safari wieder als Standard setzen |
| **E** | fremde App nutzt Seams Bedienungshilfen über einen Link | E16a: Link-Weg hat keinen Zugang zu AX (Lint-Regel), einzige Wirkung ist `NSWorkspace.open` |

**Umsetzung 10.10. geprüft** (`rafter-code-review` über unabhängigen Rafter-Agenten, Sichttest
mit signierter Testkopie per `open -a`, Michaels Standardbrowser unverändert): keine kritischen
oder hohen Befunde. 6 niedrige, alle behoben:
1. E16j: Fehlermeldung von `NSWorkspace` (kann Dateiname/Adresse enthalten) im Protokoll → nur
   Bereich + Nummer.
2. E16a: Lint-Regel `link_weg_ohne_ax` war Namensmuster + Sperrliste mit Lücken → ganzer Ordner
   `Seam/Links/` (auch `LinkAppDelegate`), dazu `kAX…`, `Engine`, alle AX-Bausteine,
   `NSClassFromString`/`dlsym`. Positivfall ausgelöst (3/3).
3. E16e: Host aus `url.host()` war kodiert (`cineweb%2Ede`, IDN) → `LinkRules.urlHost`:
   dekodiert, streng, verwirft statt zu kürzen (`evil%2Ecom%2F.cineweb.de` → kein Host).
   Tests mit userinfo-, `?@`-, `#@`-, Port-, IPv6- und Doppelpunkt-Tricks.
4. E16g: Auswahlfenster nahm sofort Tasten → 0,4 s Sperrzeit für Öffnen, Return als
   Sofortauswahl entfernt.
5. E16c: Schleifenschutz nur per Liste → zusätzlich `RecentHandoffs`: dieselbe Adresse, die
   binnen 2 s von der App zurückkommt, an die Seam sie gab, geht nicht wieder dorthin.
6. E16b: HTML-Dateien → Symlinks aufgelöst, nur reguläre Dateien, Host leer/`localhost`,
   höchstens 20 je Aufruf.
Gemessen beim Sichttest und behoben: Auswahlfenster unsichtbar (NSPanel versteckt sich bei
inaktiver App → nicht aktivierendes Panel), Velja per Groß-V nicht ausgeschlossen, Nicht-Browser
(ChatGPT/Codex, Downie) in der Liste, HTML-Datei öffnete die Einstellungen
(`.handlesExternalEvents(matching: [])`). `rafter run` folgt nach dem Push.

**0.5.1 (10.10., Michaels Test):** Auswahlfenster bricht bei Fokusverlust nicht mehr ab (Obsidian
holte den Fokus zurück → Link verloren); holt sich den Fokus binnen 1,5 s einmal zurück, bleibt
sonst schwebend offen. Neuer Link ersetzt die offene Auswahl. Weiter gilt: geöffnet wird nur auf
Wahl des Nutzers nach 0,4 s Sperrzeit; Esc/Schließen bricht ab (Abbruchgrund im Protokoll, ohne
Adresse). Regel-Editor: „Andere App …“ (`NSOpenPanel`, nur `.app`) liefert nur die Bundle-ID,
geprüft mit `LinkRules.isBundleID`; Regeln laufen weiter durch `sanitize`.

**0.5.2 (10.10.):** Taste für die Auswahl wählbar (Fn, ⌥, ⇧, ⌃⌥; ab Werk Fn + ⌥), weil externe
Tastaturen kein Fn haben. Unverändert E1/E16g: einmal `NSEvent.modifierFlags` (Zustand) beim
Eintreffen des Links, keine Tastatur-Ereignisse, keine neue Berechtigung. Gespeichert als Liste
bekannter Namen, Unbekanntes verworfen (Test).

**Restrisiko (bewusst akzeptiert):** Stürzt Seam ab, öffnen Links erst nach dem Neustart, den
macOS beim nächsten Link selbst auslöst. Fenster- und Link-Funktion teilen einen Prozess und
einen Release-Takt — Michaels Wahl („In Seam“), Rückfrage gestellt.

### E17 – Mediensteuerung in der Notch (0.7, Durchgang 2026-10-18, VOR dem Code)

Spezifikation: `specs/2026-10-18-notch-mediensteuerung.md`. Seam zeigt in der Notch (bzw. als Pille
oben mittig) den laufenden Titel und steuert die Wiedergabe. Apple bietet dafür keine öffentliche
Schnittstelle; Seam nutzt wie Boring Notch/Cyclop `mediaremote-adapter` (BSD-3), der über den
systemeigenen `/usr/bin/perl` an `MediaRemote.framework` kommt. Rückfall: AppleScript für
Spotify/Music.

**Was neu ist:** Seam startet erstmals einen **Kindprozess**, und erstmals fließen **Texte und
Bilder fremder Herkunft** in Seam (Titel, Interpret, Cover – bei Browsern frei von jeder Website
gesetzt).

```
[Websites / Apps] ─(11) Now-Playing-Daten─▶ [MediaRemote] ─▶ [/usr/bin/perl + Adapter (Bundle)]
                                                                 │ (12) JSON-Zeilen, stdout
                                                                 ▼
[Nutzer: Klick in Insel] ─(13)─▶ [Seam: NowPlayingModel / MediaCommands] ─(14) feste Befehle─▶ [Adapter]
                                        │ (15) AppleScript (fest im Code) ─▶ [Spotify / Music]
                                        ▼
                                 [IslandPanel: Text(verbatim:), Cover]
```

- **E17a – Bundle-Signatur und Identität vor jedem Start (Kern).** `/usr/bin/perl` prüft keine
  Signatur und lädt das Framework ohne Bibliotheksprüfung (belegt: die Homebrew-Fassung ist nur
  ad hoc signiert und läuft trotzdem, 18.10.). Seam ist Kind-Prozess-„verantwortlich“;
  **vermutet, nicht gemessen:** TCC rechnet dem Perl-Prozess dann Seams Freigaben zu. Deshalb
  prüft Seam vor jedem Start per `SecStaticCodeCheckValidity` das eigene Bundle (verschachtelter
  Code + Ressourcen, strikt) **gegen eine feste Anforderung**:
  `anchor apple generic and identifier "dev.mwlr.seam" and certificate leaf[subject.OU] = "LTKJ6Z2VYB"`
  (Apple Development und Developer ID tragen beide die Team-OU). *Warum die Identität:*
  Gültigkeit ohne Identität stellt jeder mit Schreibrecht per `codesign -fs -` wieder her –
  gemessen 18.10. Ad hoc signiert besteht die Anforderung nicht (-67050). Ungültig → kein
  Adapter-Start, Rückfall E17f (AppleScript), Hinweis in den Einstellungen, Protokolleintrag mit
  OSStatus (-67050 Anforderung nicht erfüllt: falsches Team, ad hoc, Dev-Build ohne Team;
  -67056/-67062 unsigniert bzw. ohne Siegel; -67054/-67021 verändert).
  *Verworfen:* eingebaute SHA-256-Prüfsumme – das Signieren verändert die Framework-Datei nach
  dem Kompilieren, die Konstante wäre nie gültig (Fund 18.10. beim Planen). *Verworfen:*
  `responsibility_spawnattrs_setdisclaim` – private Schnittstelle. *Restrisiko:* Rennen zwischen
  Prüfung und dem Lesen des Skripts bzw. `dlopen` des Frameworks durch Perl; per Dateiüberwachung
  gewinnbar. Hürde ist das Schreibrecht auf Seam.app (bei notarisierten Apps in /Applications
  zusätzlich der App-Verwaltungs-Schutz von macOS – vermutet, nicht gemessen).
  *Messen im Sichttest:* erbt der Kindprozess die Freigabe? Ergebnis hier nachtragen.
- **E17b – Start ohne Shell.** `Process` mit `executableURL = /usr/bin/perl` (SIP-geschützt) und
  festem Argument-Array; Pfade nur aus `Bundle.main`. Steuerbefehle nur als feste IDs; `seek`
  als ganze Mikrosekunden (Int64), ≥ 0 und endlich; die Obergrenze Dauer setzt die Oberfläche
  (Regler, Spulen erst beim Loslassen). Nie Daten aus dem Strom in Argumente. Jeder Kindprozess (Perl, pgrep) startet mit fester Umgebung `PATH=/usr/bin:/bin` –
  sonst lädt Perl über geerbte `PERL5OPT`/`PERL5LIB` (z. B. per `launchctl setenv`) fremden Code,
  ganz ohne Eingriff ins Bundle (Review 18.10., gemessen).
- **E17c – Strom als nicht vertrauenswürdig lesen.** Zeilenweise, **max. 4 MB je Zeile**
  (längere verwerfen + zählen); `JSONDecoder` in ein `Codable`-Struct mit optionalen Feldern
  (kein `[String: Any]`); Texte auf 300 Zeichen kürzen, Steuerzeichen und
  Richtungs-Überschreibungen (U+202A–202E, U+2066–2069) entfernen.
- **E17d – Anzeige ohne Interpretation.** Titel/Interpret nur über `Text(verbatim:)` – SwiftUI
  würde Markdown in `LocalizedStringKey` auswerten. Kein `AttributedString(markdown:)`, keine
  Links.
- **E17e – Cover begrenzt dekodieren.** Base64 ≤ 2 MB, sonst kein Cover. Dekodieren über
  ImageIO (`CGImageSourceCreateWithData`), nur Typ JPEG/PNG/HEIC akzeptieren,
  `CGImageSourceCreateThumbnailAtIndex` mit max. 256 px. **Nie URLs aus dem Strom laden**
  (kein `artworkURL`-Abruf → kein SSRF, kein Tracking-Pixel).
- **E17f – AppleScript fest im Code.** Rückfall-Skripte sind Konstanten; einzige variable Größe
  ist die Spulposition als formatierte Zahl. Automation-Freigabe nur für Spotify und Music,
  angefragt erst, wenn der Rückfall greift.
- **E17g – Protokoll ohne Inhalte (wie E11).** Ins Protokoll nur Zustandswechsel (Adapter an/aus,
  Rückfall, Signatur ungültig, Zeilen verworfen) und die Bundle-ID der Quelle – **nie Titel,
  Interpret oder Cover**: was Michael hört und sieht, ist privat.
- **E17h – Kindprozess sauber führen.** Beim Beenden `terminate()` + Wartezeit, dann `kill`.
  Neustart nach Abbruch mit Pausen 1 s und 5 s, beim 3. Abbruch in Folge Rückfall (E17f); ein
  Lauf ≥ 30 s setzt den Zähler zurück. `test` mit 10 s Zeitlimit (danach `terminate()`, nach 1 s
  `kill`). Beim Start verwaiste Adapter-Prozesse **dieses** Bundles beenden – Waisen nur per
  `pgrep -P 1 -f '^/usr/bin/perl <escaped Skriptpfad> '` ohne Shell, PID ≤ 1 und eigene PID
  ausgeschlossen – nicht per `pkill -f` auf einen Kurznamen (trifft sonst Fremdes). Gemessen 18.10.:
  ein per `Process` gestartetes, verwaistes Perl erscheint als `/usr/bin/perl <Skript> …` mit Eltern-PID 1.
- **E17i – Fenster stört nichts.** `NSPanel` nicht aktivierend; im Zustand „unsichtbar“
  `ignoresMouseEvents = true`, damit die Menüleiste darunter klickbar bleibt.

**STRIDE für die neuen Grenzen (11–15):**

| | Grenze | Bedrohung | Antwort |
|---|---|---|---|
| **S** | Bundle → Perl | ausgetauschtes Skript/Framework gibt sich als Adapter aus | E17a |
| **T** | Website → Titel | manipulierte Titel (Steuerzeichen, RTL-Tricks, Markdown) | E17c, E17d |
| **R** | – | Wechsel auf Rückfall ohne Spur | E17g: jeder Wechsel einmal protokolliert |
| **I** | Seam → Protokoll | Hörgewohnheiten im Log | E17g |
| **I** | Strom → Netz | Cover-URL lädt Tracking-Pixel | E17e: keine URLs |
| **D** | Adapter → Seam | Flut, Riesenzeilen, Hänger, Absturzschleife | E17c, E17h, `--debounce=100` |
| **E** | Perl als Kind | fremder Code mit Seams Freigaben | E17a, E17b |
| **E** | Seam → Spotify/Music | AppleScript-Einschleusung | E17f |

**Negativraum:** (1) Apple duldet den Perl-Weg weiter – wenn nicht, greift der Rückfall, nichts
bricht. (2) Der Adapter-Autor bleibt vertrauenswürdig – deshalb Quelltext eingespielt statt
geladen, jede neue Version per Diff gelesen (Skript 290 Zeilen, Stand 0.7.7) und vom Build neu signiert.
(3) Schlimmster Einzelfall: Benutzerkonto kompromittiert → kann ohnehin Seam.app ersetzen; dann
bricht die Signatur und TCC entzieht die Freigabe. E17a schließt die Lücke, dass der Perl-Weg
diese Signaturprüfung umgehen würde – aber nur mit der festgenagelten Identität; ohne sie würde
ein Angreifer mit Schreibrecht das Bundle per `codesign -fs -` neu versiegeln. Offen bleibt das
Rennen zwischen Prüfung und Laden (Restrisiko E17a).

### Code-Audit 2026-10-09 (`/code-audit --deep`)

5 Prüfer, 55 Kandidaten, je 2 Skeptiker, 37 bestätigt, alle behoben. Sicherheitsrelevant:
Feed-Signatur (`SURequireSignedFeed`, E9), Release prüft Team und Berechtigungen (E8), Lint-Regeln
gegen AX-Lese-Umgehung und künstliche Eingaben (E1/E2/E3), eigene Fenster ausgeschlossen (E4),
Zurücksetzen beim Herausziehen über die Warteschlange und begrenzt (E5/E6b), globales AX-Zeitlimit
ab Start, Freigabe wird laufend überwacht (Negativraum 4), E15 neu. `rafter run` steht aus.

## Abhängigkeiten

| Abhängigkeit | Entscheidung | Warum |
|---|---|---|
| Sparkle | übernehmen, Version und Commit-SHA in `Package.resolved` festgeschrieben (Kalli-Muster mit eingespieltem Lockfile) | einzige ausgereifte Update-Lösung außerhalb des App Stores, bei Kalli erprobt |
| Tastenkürzel-Bibliothek (z. B. `KeyboardShortcuts`) | **verworfen für Phase 1**, eigener Wrapper um `RegisterEventHotKey` (~100 Zeilen) | Phase 1 nutzt feste Magnet-Kürzel, ein Aufnahmefeld kommt später. Weniger Fremdcode in einer App mit Systemrechten |
| Rectangle (MIT) | **lesen, nicht einbinden**. Einzelne Rechenwege (Zonen, Drittel, Hochkant) dürfen mit Lizenzhinweis in `THIRD-PARTY-LICENSES.md` übernommen werden | ausgereifte Lösung derselben Aufgaben, Lizenz erlaubt es |
| Schrift Plus Jakarta Sans | wie Kalli, SIL OFL | App-Familie |
| `mediaremote-adapter` (BSD-3, `github.com/ungive/mediaremote-adapter`) | **Quelltext eingespielt** (`Vendor/mediaremote-adapter/`, fester Commit-SHA, Lizenz in `THIRD-PARTY-LICENSES.md`), Framework von Seams Build gebaut und mit Seams Developer ID signiert; neue Version nur per gelesenem Diff, die Bundle-Signatur des Builds deckt sie ab (E17a) | einziger bekannter Weg zu systemweiten Now-Playing-Daten seit macOS 15.4; ein Autor, ~290 Sterne → nicht aus der Registry, sondern eingespielt und geprüft. Kein vorgebautes Binary |
| Notch-Apps Boring Notch, DynamicNotch, Atoll, FunNotch, NotchMore (GPL-3.0) | **nur lesen**, kein Code | GPL wäre mit Seams MIT-Lizenz unverträglich |

Kein Paket wird nach einem von einem Sprachmodell vorgeschlagenen Namen installiert, nur nach der
Adresse aus dem offiziellen README (Slopsquat).

## Bedrohungsmodell (STRIDE, je Grenze)

| | Grenze | Bedrohung | Antwort |
|---|---|---|---|
| **S** | Netz → Seam | gefälschtes Update | E9: EdDSA vor dem Entpacken, Schlüssel im Schlüsselbund, nicht auf GitHub |
| **S** | fremde App → Seam | App gibt falsche Fenstermaße an | E5: Seam handelt nur auf Geste, Ziel auf den Bildschirm begrenzt. Schlimmster Fall: ein Fenster sitzt falsch |
| **T** | anderer Prozess → Seam | Code-Einschleusung | E8: Hardened Runtime, Bibliotheksprüfung, keine Plugins |
| **T** | anderer Prozess → Seam | Einstellungen in UserDefaults verändern (gleicher Nutzer kann das) | Einstellungen enthalten nichts, was mehr Macht gibt (keine Skripte, keine Pfade). Ungültige Werte fallen auf Standard zurück |
| **R** | – | Einzelnutzer-App lokal | entfällt. Nachvollziehbarkeit über E11 |
| **I** | Seam → Logs | Titel/Inhalte fremder Apps | E3 + E11: werden nie gelesen |
| **D** | Seam ↔ fremde Apps | Rückkopplung, Flackern, hängender Hauptthread | E6. Zusätzlich AX-Zeitlimit je Aufruf (`AXUIElementSetMessagingTimeout`, 0,25 s), damit eine hängende App Seam nicht einfriert |
| **E** | andere Programme → Seam | Seam als Werkzeug missbrauchen | E7: keine Steuerschnittstelle |
| **E** | Seam → System | mehr Rechte als nötig | E1/E2: keine Eingabeüberwachung, kein aktiver Event-Tap, keine synthetischen Ereignisse |

## Negativraum: was wir stillschweigend annehmen

1. **macOS schützt Sicherheitsdialoge selbst.** Stimmt für `SecurityAgent`; E4 schließt Systemflächen
   trotzdem aus, statt sich darauf zu verlassen.
2. **Die Bedienungshilfen-Freigabe bleibt bei Seam.** TCC bindet sie an die Signatur. Testbuilds
   deshalb wie bei Kalli nur über eine signierte Kopie, nie ad hoc über die Release-App.
3. **Schlimmster Einzelfall:** Michaels GitHub-Konto wird übernommen. Ohne den EdDSA-Schlüssel (nur im
   Schlüsselbund) kann der Angreifer kein Update ausliefern, das Seam annimmt.
4. **Im Ernstfall:** Freigabe in Systemeinstellungen → Datenschutz → Bedienungshilfen entziehen; Seam
   zeigt dann einen Hinweis statt still nichts zu tun (Kalli-Muster).

## Ausstiegskriterien für Phase 1

- [x] `rafter-code-review` gegen E1 bis E11 gelaufen (08.10.): E1/E2/E3/E7/E8 mit Belegen erfüllt;
      E5 nachgezogen (Partner begrenzt), E6 an den ausgebauten Live-Betrieb angepasst
- [x] Test: Positivliste der gelesenen AX-Attribute (E3) — `SeamTests/AXAllowlistTests.swift`
- [x] E6: entfällt durch „Nachbar beim Loslassen“ (keine Schreibvorgänge während der Geste)
- [x] `codesign -d --entitlements` zeigt keine Ausnahme, `flags=0x10000(runtime)` (E8, 08.10.)
- [ ] `rafter run` vor dem ersten Release — braucht das Repo auf GitHub (noch lokal);
      `rafter secrets` meldete „Betterleaks output is not an array“, daher von Hand nachgeprüft
      (keine Schlüsselmuster) → `rafter agent update-betterleaks`
