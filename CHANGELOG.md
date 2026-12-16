# Changelog

Alle nennenswerten Änderungen an Seam.

## [1.8.0] — 2026-12-16

### Neu

- **Suche im Umschalter.** Ist der Umschalter mit ⌘Tab offen, tipp einfach los: Seam zeigt nur
  noch Fenster, deren App-Name oder Titel passt (Groß-/Kleinschreibung und Akzente egal, mehrere
  Wörter müssen alle passen). Ab dem ersten Buchstaben bleibt der Umschalter offen, auch wenn du ⌘
  loslässt; Return oder Klick holt das Fenster nach vorn, Esc bricht ab, Rückschritt löscht.
  Q beendet die markierte App weiterhin, solange du nicht suchst.

## [1.7.0] — 2026-12-16

### Neu

- **Einstellungen sichern und laden.** Einstellungen → „Allgemein“ → „Einstellungen sichern …“
  legt eine Datei an (Vorschlag: iCloud Drive), „Einstellungen laden …“ übernimmt sie auf dem
  zweiten Mac. Seam fragt vorher nach und startet danach neu. Dabei sind alle Schalter, Abstand,
  Abdunkeln, Supertaste, Umschalter, Dock-Vorschau, Mitteilungen und Link-Regeln; Space-Namen,
  Layouts und Hintergründe gehören zum jeweiligen Mac und bleiben, wie sie sind.

## [1.6.5] — 2026-12-16

### Neu

- **Option beim Ziehen überlässt das Fenster macOS.** Hältst du beim Ziehen die Option-Taste,
  zeigt Seam keine Andockfläche, dockt nicht an und zieht keine Nachbarn mit. So kommen sich das
  Kacheln von macOS (Fenster mit gehaltener Option-Taste ziehen) und Seam nicht mehr in die Quere,
  und Größeziehen mit Option wirkt wieder auf beide Seiten. Ohne Option bleibt alles wie bisher.

## [1.6.4] — 2026-12-16

### Behoben

- **macOS 27.3: Seam geht auch mit einer auf einzelne Apps beschränkten Freigabe.** macOS 27.3
  fragt, ob Seam alle Apps steuern darf oder nur ausgewählte („Apps“). Bei der Auswahl tat Seam
  bisher gar nichts, auch nicht bei den erlaubten Apps, und zeigte keinen Hinweis. Jetzt wirken
  die Kürzel auf die erlaubten Apps. Drückt man ein Kürzel in einer nicht erlaubten App, sagt Seam,
  welche App fehlt und wo man sie erlaubt.
- **Neuer Name der Freigabe.** Ab macOS 27.3 heißt sie „Umgehen von Schutzfunktionen für System
  und Apps“. Hinweise, Einstellungen und Hilfe nennen jetzt den Namen, der zur Systemversion passt.

## [1.6.3] — 2026-12-01

### Behoben

- **Mehrere Hinweise werden unten nicht mehr abgeschnitten (zweiter Anlauf).** Stehen zwei
  bleibende Hinweise übereinander (etwa Erinnerungen oder Rückfragen einer App), meldet macOS eine
  falsche Breite. Seam hielt das für einen Übergang und rückte den Stapel nicht nach. Jetzt rechnet
  Seam dann mit der normalen Bannerbreite und schiebt den Stapel trotzdem ganz ins Bild.

## [1.6.2] — 2026-12-01

### Behoben

- **Mehrere Mitteilungen werden unten nicht mehr abgeschnitten.** Kam ein zweites Banner dazu,
  solange das erste noch zu sehen war, blieb der Stapel auf der Höhe für ein Banner stehen und das
  neue ragte unten aus dem Bild. Seam rückt den Stapel jetzt nach, sobald ein Banner dazukommt oder
  verschwindet.

## [1.6.1] — 2026-12-01

### Behoben

- **Mitteilungen landen gleich am gewählten Platz.** Banner von Mail, Outlook, WhatsApp und anderen
  Apps blieben oben rechts stehen und sprangen erst an den gewählten Platz, wenn man eines wegklickte.
  Seam gab beim Prüfen der Banner zu früh auf, weil macOS beim Aufbau eines Banners langsam antwortet.
  Jetzt wartet Seam bis zu einer Sekunde und blockiert dabei nichts. Ein neues Banner kann noch kurz
  oben rechts aufblitzen, bevor es springt.
- Warum Seam ein Banner nicht verschiebt, steht jetzt im Systemprotokoll (nur Fenstermaße, nie Inhalte).

## [1.6.0] — 2026-11-30

### Neu

- **Mitteilungen an einen anderen Platz.** Einstellungen → Karte „Mitteilungen“: Ein Klick auf einen
  der neun Punkte setzt die Banner von macOS in eine Ecke, an eine Kante oder in die Bildschirmmitte.
  Ab Werk bleibt alles oben rechts, wie macOS es macht. „Testmitteilung zeigen“ zeigt den Platz
  (macOS fragt dabei einmal, ob Seam Mitteilungen senden darf). Die aufgeklappte
  Mitteilungszentrale bleibt immer rechts. Idee nach NotiVacation, eigener Code.

### Geändert

- **Neues Menüleistensymbol** mit eigener Form, damit Seam neben den anderen Apps der Familie gut zu
  unterscheiden ist. Die drei Zustände (normal, durchgestrichen, gefüllt) bleiben.
- **Popover-Kopf** zeigt jetzt dasselbe Symbol wie die Menüleiste statt eines Systemsymbols.

## [1.5.3] — 2026-11-28

### Geändert

- **Einstellungen nach Themen geordnet.** Links alles zu Fenstern (Fenster, Layouts, Abdunkeln,
  Spaces), in der Mitte die Tastatur (Tastenkürzel, Supertaste, Kürzel-Blatt) und „Allgemein“,
  rechts Umschalter, Dock-Vorschau, Vorschaubilder und Links. Vorher lagen Tastenkürzel und
  Supertaste in verschiedenen Spalten, und die rechte Spalte war am MacBook höher als der Bildschirm.
  Das Fenster passt dort jetzt ohne Scrollen.
- **Stream Deck im eigenen Fenster:** Einstellungen → „Allgemein“ → „Stream Deck …“. Die
  Einstellungen sind dieselben wie bisher.

### Behoben

- **⌘Tab beim Start einer zweiten Seam.** Startete eine zweite Seam (etwa eine Testkopie), gab sie
  ⌘Tab kurz an macOS zurück, obwohl die erste Seam den Umschalter noch nutzte. Jetzt nur noch, wenn
  keine andere Seam läuft.

## [1.5.2] — 2026-11-28

### Behoben

- **Einstellungsfenster passt auf kleine Bildschirme.** Auf dem MacBook waren die drei Spalten höher
  als der Bildschirm, die Karte „Stream Deck“ lag unter dem Dock. Das Fenster ist jetzt höchstens so
  hoch wie der sichtbare Bildschirm, der Rest lässt sich scrollen. Auf großen Bildschirmen bleibt
  alles wie bisher.
- **Supertaste bleibt beim Beenden einer zweiten Seam an.** Wurde eine zweite Seam beendet (etwa eine
  Testkopie), stoppte sie auch den Supertasten-Helfer der laufenden Seam. Jede Seam stoppt jetzt nur
  noch ihren eigenen Helfer.

## [1.5.1] — 2026-11-28

### Behoben

- **Supertaste: Freigabe für die falsche Kopie.** Lag eine weitere SeamKeys-Kopie im Programme-Ordner
  (z. B. von Hand hineingezogen), galt die Freigabe oft für diese Kopie. Gestartet wird aber immer der
  Helfer in Seam, also blieb „SeamKeys wartet auf die Freigabe“ stehen. Seam nennt solche Kopien
  jetzt in den Einstellungen unter „Supertaste“, mit Pfad und Abhilfe: Kopie in den Papierkorb, den
  Eintrag „SeamKeys“ in der Freigabeliste mit − entfernen, Seam neu starten.

## [1.5.0] — 2026-11-27

### Neu

- **Ton beim Einrasten** (ab Werk aus): Einstellungen → „Fenster“ → „Ton beim Einrasten“. Ein kurzer
  Einrast-Ton, sobald ein Fenster auf seiner Fläche sitzt: nach dem Andocken per Ziehen, nach einem
  Kürzel oder einer Kachel für eine feste Fläche (Hälfte, Viertel, Drittel …) und nach ⌃⌥S. Beim
  Verschieben der Naht, beim Mitziehen und beim Zentrieren bleibt es still.

### Geändert

- **Glas-Sprache der App-Familie** (wie Kalli 0.20.0 und Qotti 1.7.0): Popover und alle Fenster
  (Einstellungen, Abdunkeln, Hintergrund, Layout, Link-Regeln, Online-Auswahl, Browser-Auswahl) liegen
  auf einem ruhigen Verlauf statt auf Systemglas bzw. dem festen Familien-Verlauf. Ein buntes
  Schreibtischbild färbt das Popover nicht mehr ein. „Quer“/„Hochkant“ ist eine gleitende, leuchtende
  Pille, der aktuelle Space leuchtet in derselben Pille, und die runden Knöpfe unten im Popover sitzen
  zusammen in einer schwebenden Glaskapsel. Bei „Transparenz reduzieren“ und „Kontrast erhöhen“ bleibt
  der Hintergrund ein fester Verlauf, bei „Bewegung reduzieren“ steht er still.
- **Neues App-Symbol:** das Seam-Maskottchen der App-Familie statt des Glas-Symbols.
- **Neues Menüleisten-Symbol:** Kopf mit Panda-Ohren und Fenster mit Naht. Die Zustände bleiben:
  durchgestrichen, solange die Freigabe „Gerätesteuerung und Datenzugriff“ fehlt; Fenster gefüllt,
  solange der Mac zugeklappt wach bleibt.

### Intern

- `Seam/UI/FamilyGlassKit.swift`: Kopie des Glas-Kits aus der Vault-Vorlage, **ohne Teil I**
  (`FamilyFloatingPanel` fängt `keyDown` ab; SwiftLint `keine_synthetischen_ereignisse`, SECURE-DESIGN
  E1/E2). `Seam/UI/SeamChrome.swift`: `familyAmbientBackground()` und `islandButton()`.
- `-renderPreview`: Im hellen Modus zeichnet der Renderer ohne Bildschirm Flächen mit Glas weiß
  (gemessen 27.11.), dunkel stimmt es. Liquid Glass ist offscreen ohnehin nicht echt.

## [1.4.0] — 2026-11-23

### Neu

- **Stream Deck: Layout.** Die Aktion „Layout“ speichert das Layout deiner Bildschirm-Kombination oder stellt
  es wieder her. Beides löst erst aus, wenn du die Taste mindestens 0,8 Sekunden hältst, und höchstens
  einmal alle 3 Sekunden. „Aufräumen“ bewegt wie bisher für einige Sekunden Maus und Tastatur und bricht
  ab, sobald du eingreifst; alle bisherigen Sperren gelten (gesperrter Bildschirm, Vollbild, fehlende
  Kurzbefehle für Spaces). Die Taste zeigt die Zahl der gespeicherten Apps, „läuft …“ oder den Grund, warum
  nichts passierte.
- **Stream Deck: Hintergrund.** Regler oder Taste „Hintergrund“ wechseln zum nächsten oder vorigen Bild eines
  Ordners, den du in den Einstellungen unter „Stream Deck“ wählst (ohne Wahl: die Online-Auswahl). Es werden
  nur Dateien direkt in diesem Ordner genommen (Bilder und Videos, höchstens 200), nichts wird aus dem Netz
  geladen, und der Ordner lässt sich nur dort, nie vom Gerät aus, ändern. Höchstens ein Wechsel alle 1,5
  Sekunden. Die Leiste zeigt „3/12“.
- **Stream Deck: Vorschau auf der Leiste** (ab Werk aus, eigener Schalter). Seam schickt ein kleines Bild
  (200 × 100) des gerade geltenden Hintergrunds an die Stream-Deck-App von Elgato, auch wenn es ein privates
  Foto ist. Für Videos gibt es keine Vorschau.
- Zwei neue Profile „Seam Layout“ für Stream Deck + und Neo (Layout, Bild ←/→, Teilen, Hälften, Regler).

### Geändert

- Plugin und Seam müssen zusammen aktualisiert werden (Einstellungen → „Stream Deck“ → „Plugin installieren …“).

## [1.3.0] — 2026-11-23

### Neu

- **Stream Deck** (ab Werk aus, Einstellungen → „Stream Deck“): Ein Plugin für Elgatos Stream Deck
  steuert Seam. Der Regler „Naht“ verschiebt die Naht in den Stufen ⅓ ⅜ ½ ⅝ ⅔ und zeigt die Stufe
  auf der Leiste; Drücken teilt zwei Fenster. Die Aktion „Platz“ setzt das vordere Fenster auf eine
  feste Fläche (Hälften, Drittel, Zweidrittel, Viertel, Maximieren, Zentrieren, Ursprüngliche Größe,
  Bildschirm wechseln), als Taste oder als Regler: Drehen wählt die Fläche, Drücken wendet sie an.
  Dazu vier fertige Profile für Stream Deck + und Neo.
- **Wie es abgesichert ist:** Das Plugin ist mit Developer ID signiert und hat keine Berechtigungen.
  Seam öffnet erst mit dem Schalter einen lokalen Socket (Ordner nur für dich lesbar) und nimmt nur
  Verbindungen an, bei denen sowohl das Plugin als auch Elgatos Stream-Deck-App echt signiert sind.
  Es gibt nur feste Befehle (Naht eine Stufe weiter oder zurück, Fläche aus einer festen Liste),
  keine Fenster- oder App-Namen, keine Pfade. Zurück zum Gerät gehen nur Zahlen und Zustände. Ohne
  die Freigabe „Gerätesteuerung und Datenzugriff“ passiert am Gerät nichts.

## [1.2.0] — 2026-11-22

### Neu

- **Kürzel-Blatt** (ab Werk aus, Einstellungen → „Kürzel-Blatt“): Hältst du ⌘ allein gedrückt
  (Standard 0,6 s, wählbar bis 1,5 s), zeigt Seam die Kürzel der vordersten App, nach Menüs geordnet.
  Das Blatt ist nur zum Ansehen: kein Klick, kein Fokus. Seam liest dafür die Menüleiste der App,
  nur Menüpunkte mit Kürzel, nur im Arbeitsspeicher und nur, solange das Blatt sichtbar ist. Von der
  Tastatur sieht Seam dabei nur, ob ⌘ allein gehalten wird, nie Buchstaben. Kürzel mit ⌘ und einer
  Ziffer lässt das Blatt weg (das sind meist Fensterlisten mit Dokumentnamen).

## [1.1.1] — 2026-11-21

### Behoben

- **Seam stürzte ab, wenn der Wach-Helfer nicht antwortete** (Tassen-Knopf nach dem Update auf
  1.1.0). Seam zeigt jetzt einen Hinweis.
- **Nach einem Update lief der alte Wach-Helfer weiter,** und Seam lehnte ihn ab. Der Helfer beendet
  sich jetzt selbst, sobald der Knopf aus ist, und startet beim nächsten Einschalten aus der neuen
  Version. Steht „Alter Wach-Helfer: Mac neu starten“ im Fenster, läuft noch der Helfer aus 1.1.0:
  einmal den Mac neu starten.

## [1.1.0] — 2026-11-20

### Neu

- **Wach bei zugeklapptem Deckel** (Tassen-Knopf unten im Seam-Fenster): Das MacBook arbeitet
  zugeklappt weiter, auch ohne externen Bildschirm. Ein kleiner Helfer namens **SeamWake** schaltet
  dafür den Ruhezustand ab und von allein wieder ein: bei 20 % Akku ohne Netzteil, wenn der Mac zu
  warm wird, wenn Seam beendet wird und nach einem Neustart. Solange es an ist, ist das
  Seam-Symbol in der Menüleiste gefüllt. Beim ersten Einschalten fragt macOS einmal nach einer
  Freigabe unter Anmeldeobjekte → App-Hintergrundaktivitäten.

## [1.0.0] — 2026-11-18

### Neu

- **Hintergrund auf allen Schreibtischen.** Ein Bild stand bisher nur auf dem Schreibtisch, der
  beim Setzen offen war. Jetzt setzt Seam es beim Wechsel auf jeden weiteren Schreibtisch nach.
- **Je Schreibtisch ein eigenes Bild** (Fenster „Hintergrund“ → „Schreibtische“): Für einzelne
  Schreibtische wählst du ein anderes Bild, die übrigen zeigen das Hauptbild.
- **Dock-Vorschau mit längerer Wartezeit:** „Öffnungsverzögerung“ jetzt bis 2 s, ab Werk 0,5 s
  statt 0,2 s. Fährst du nur über das Dock, bleibt die Vorschau weg.

### Behoben

- **Kurz ⌘Tab springt zur zuletzt benutzten App,** nicht mehr zum zweiten Fenster der App vorn.
- **Zweimal schnell ⌘Tab springt nicht mehr zum dritten Fenster.** Lässt du ⌘ los, bevor die Liste
  da ist, ist die Geste zu Ende.
- **⌘Tab hängt nicht mehr,** wenn die Bildschirmaufnahme von macOS nicht antwortet: Die Liste kommt
  nach höchstens einer halben Sekunde, notfalls ohne Titel.
- **Gleich große Fenster:** Umschalter und Dock-Vorschau holen kein falsches Fenster mehr nach vorn,
  wenn zwei Fenster genau übereinander liegen. ⌃⌥S findet ein gleich großes Fenster als Partner.
- **Mindestgröße:** Bleibt ein Fenster nach einem Kürzel größer als verlangt (z. B. Outlook auf
  dem MacBook), schiebt Seam es zurück in den Bildschirm, rückt den Nachbarn nach und zeigt den
  Hinweis wie beim Teilen.
- **Paar:** Minimierst du ein Fenster eines geteilten Paars, das nicht mehr neben seinem Partner
  steht, löst sich das Paar, statt den Partner mitzunehmen.
- **Ursprüngliche Größe beim Herausziehen** nur noch, solange das Fenster so angedockt ist, wie Seam
  es gesetzt hat. Hast du es zwischendurch selbst größer gezogen, bleibt deine Größe.
- **Dock-Vorschau nach der Anmeldung:** Startet Seam vor dem Dock, versucht es die Verbindung nach
  2, 5 und 15 s erneut.
- **Supertaste:** Die Feststelltaste wird erst umgelegt, wenn SeamKeys die Freigabe hat; bis dahin
  bleibt sie eine normale Feststelltaste. Die Einstellungen zeigen „wartet auf die Freigabe“.
  SeamKeys startet nur, wenn die Supertaste eingeschaltet ist.
- **Links:** Gibst du die Browser-Rolle zurück, öffnen .html-Dateien wieder mit dem Programm von
  vorher, statt dauerhaft im Browser.
- **Hintergrund ohne Stocken:** Laden und Zuschneiden laufen im Hintergrund; ⌘Tab und Kürzel
  reagieren währenddessen. Fertige Bildstücke verwendet Seam wieder.
- **Weniger Speicher für Vorschaubilder:** so groß wie die Kachel statt 1280 px, höchstens 60.

### Intern

- `release.sh`: Appcast wird vor Tag und Release erzeugt und geprüft; die Prüfung der
  Berechtigungen bricht ab, wenn `codesign` scheitert.
- Neue Tests für alle Fixes (311 Tests). README nennt die Messwerkzeuge in `tools/`.

## [0.12.1] — 2026-11-18

### Behoben

- **Die Feststelltaste funktioniert nach dem Beenden wieder normal.** Mit eingeschalteter
  Supertaste blieb sie nach dem Beenden von Seam bis zum Neustart des Macs ohne Funktion. Jetzt
  gibt SeamKeys sie beim Beenden frei. Ist sie von einer älteren Version noch belegt, gibt Seam
  sie beim nächsten Start frei, sofern die Supertaste aus ist. Eigene Tastenbelegungen bleiben
  unberührt.
- **Q im Fensterumschalter beendet die markierte App, nicht mehr Seam.** Weil dabei ⌘ gehalten
  ist, kam Q als ⌘Q an und beendete Seam selbst.
- **Kein Absturz mehr, wenn die Fensterliste kürzer wird.** Schloss sich ein Fenster, während
  Umschalter oder Dock-Vorschau offen waren, konnte Seam abstürzen.

### Intern

- Neue Tests für Kachelliste, ⌘Q im Umschalter und die Belegungs-Prüfung (290 Tests).

## [0.12.0] — 2026-11-18

### Neu

- **Fensterumschalter** (ab Werk aus): ⌘Tab zeigt alle Fenster mit Vorschaubild, auch minimierte
  und Fenster auf anderen Schreibtischen; ⌘< zeigt nur die Fenster der vorderen App. Tab
  wiederholen geht weiter, ⇧ zurück, Pfeile bewegen, Esc bricht ab, Q beendet die App des
  markierten Fensters. Kurz ⌘Tab springt ohne Aufblitzen zur App, die du davor benutzt hast. Die
  Reihenfolge folgt deiner Nutzung, nicht der Fensterliste von macOS. Solange der
  Umschalter an ist, schaltet Seam den Umschalter von macOS ab und beim Ausschalten oder Beenden
  wieder ein.
- **Dock-Vorschau** (ab Werk aus): Ruht der Zeiger auf einem App-Symbol im Dock, zeigt Seam deren
  Fenster; ein Klick holt das Fenster nach vorn. Verzögerung und „Nur den aktuellen Schreibtisch“
  einstellbar, Vorschaugröße Klein bis Sehr groß.
- **Supertaste** (ab Werk aus): Die Feststelltaste gehalten wirkt wie ⇧⌃⌥⌘ (wählbar). Kurz gedrückt
  macht sie nichts oder Escape. Läuft im eigenen kleinen Helfer „SeamKeys“ mit eigener Freigabe;
  Seam selbst liest weiter keine Tastatur mit.
- **Spaces in fester Reihenfolge halten:** verhindert, dass macOS die Spaces nach der letzten
  Nutzung umsortiert. Beim Ausschalten kehrt die vorherige Einstellung zurück; das Dock startet
  dafür einmal neu.

### Berechtigung

- Umschalter und Dock-Vorschau brauchen für die Bilder die Freigabe **Bildschirmaufnahme**. Seam
  fragt erst, wenn du eine der beiden einschaltest. Ohne Freigabe zeigen sie App-Symbole. Bilder
  und Fenstertitel bleiben im Arbeitsspeicher und stehen nie im Protokoll.
- Die Supertaste braucht für „SeamKeys“ die Freigabe Bedienungshilfen. SeamKeys enthält nur
  Tastatur-Code, speichert und protokolliert keine Tasten und läuft nur, solange Seam läuft.

## [0.11.1] — 2026-11-15

### Behoben

- **Links mit `\` vor dem Fragezeichen reicht Seam nicht mehr weiter.** Ein Browser liest `\` wie
  `/`, Seam las es als Teil einer Benutzerangabe. So sah `evil.com\@cineweb.de` für Seam wie
  `cineweb.de` aus und bekam dessen Regel, also den dafür gewählten Browser. Solche Links werden
  jetzt verworfen. Normale Links ändern sich nicht; ein `\` hinter `?` oder `#` bleibt erlaubt.
- **Online-Hintergründe laden sauberer.** macOS lädt die Datei jetzt blockweise statt Byte für Byte.
  Seam bricht ab, sobald mehr als das Limit kommt oder der Server nicht mit „200“ antwortet, auch
  wenn er keine Größe ankündigt. Eine schon vorhandene Datei bleibt, bis die neue komplett da ist.

### Intern

- Sparkle 2.10.1 (Fehlerkorrekturen und Übersetzungen).
- Neue Tests für Link-Annahme und Datei-Ladung gegen einen Server auf 127.0.0.1 (268 Tests).
- Compiler-Warnung in `DeskExecutor` behoben.

## [0.11.0] — 2026-11-11

### Neu

- **„Alles öffnen“.** Neben „Aufräumen“ im Seam-Fenster: öffnet die Apps aus dem Layout, die noch
  nicht offen sind, und räumt danach auf. „Aufräumen“ und ⌃⌥⌘L sortieren weiter nur Fenster, die
  schon offen sind. Apps öffnet Seam nur auf diesen Knopf, nie von selbst.

## [0.10.0] — 2026-11-10

### Neu

- **Hintergründe online aussuchen.** „Online aussuchen …“ im Fenster „Hintergrund“ zeigt kostenlose
  Fotos und Videos von Pixabay, Pexels und Wikimedia Commons. Suchen, anklicken, „Für hell“ oder
  „Für dunkel“: Seam lädt die Datei und setzt sie. Pixabay und Pexels brauchen einen kostenlosen
  Schlüssel, den Seam in deinem Schlüsselbund ablegt.
- **Eigener Hintergrund für hell und dunkel.** Schaltet macOS um, wechselt Seam die Datei mit.
- **Ausgleich je Monitor.** Mit ↑ und ↓ setzt du einen Monitor in 2-mm-Schritten höher oder tiefer,
  bis das Gesamtbild über die Kante gerade weiterläuft — auch wenn ein Monitor tiefer steht.
- **Die runden Knöpfe im Seam-Fenster sagen, was sie tun.** Fährst du darüber, steht es darunter.
  Die Hinweise von macOS erscheinen in diesem Fenster nicht.

### Behoben

- **Gesamtbild auf unterschiedlich großen Monitoren versetzt.** Seam richtete nebeneinander stehende
  Monitore an ihrer Mitte aus; ein kleinerer, hochkant gestellter Monitor rutschte dadurch um mehrere
  Zentimeter nach unten. Jetzt zählt die Oberkante.

## [0.9.0] — 2026-11-10

### Neu

- **Eigener Hintergrund: Video oder Bild, auch als ein Gesamtbild über alle Monitore.** Neuer
  Bild-Knopf unten im Seam-Fenster öffnet „Hintergrund“. Ein Video läuft ohne Ton in Endlosschleife
  hinter den Schreibtisch-Symbolen, ein Bild setzt Seam als normalen macOS-Hintergrund. Das
  Gesamtbild verteilt Seam nach der echten Größe der Monitore, damit Linien über die Kante gerade
  weiterlaufen, auch wenn ein Monitor feiner auflöst. Einzelne Bildschirme lassen sich ausnehmen.
  Braucht keine zusätzliche Freigabe.

### Geändert

- **Neuer Name der Freigabe in allen Texten.** macOS nennt die Liste unter Datenschutz & Sicherheit
  inzwischen „Gerätesteuerung und Datenzugriff“ statt „Bedienungshilfen“. Hinweis im Seam-Fenster,
  Meldung beim Aufräumen, Hilfe, README und Website nennen jetzt den neuen Namen.

## [0.8.0] — 2026-11-06

### Neu

- **Fenster auf allen Schreibtischen gehören jetzt zum Layout.** Ein Fenster, das auf allen
  Schreibtischen eines Bildschirms liegt (z. B. ein Finder-Fenster auf einem kleinen Zusatzbildschirm),
  merkt sich Seam mit Bildschirm und Größe und holt es zurück, wenn macOS es verschoben hat. Anlass:
  Beim Aufwachen meldet sich ein Bildschirm kurz ab, macOS schiebt solche Fenster auf einen anderen
  und verkleinert sie. Zurückgeholt wird nur per Rahmen, ohne Maus und Tastatur. Danach einmal neu
  speichern, damit das Fenster ins Layout kommt.
- **Das Update-Fenster zeigt, was neu ist.** Findet Seam ein Update, steht im Fenster direkt der
  passende Abschnitt aus dieser Liste.

### Geändert

- **„Kontrast erhöhen“ wird beachtet.** Ist in den Systemeinstellungen → Bedienungshilfen → Anzeige
  „Kontrast erhöhen“ an, nutzt Seam kräftigere Farben für Akzente, Text und Kartenränder.
  Ohne den Schalter bleibt alles wie bisher.

### Behoben

- **Aufräumen brach mitten drin ab und ließ Fenster auf falschen Schreibtischen liegen.** Seam hielt
  seinen eigenen Tastendruck ⌃→ für deine Eingabe — unter macOS 27.2 liefert die Zeitabfrage, auf
  die es sich verließ, um bis zu 0,4 s verschobene Werte. Jetzt zählt Seam Tastendrücke statt Zeiten:
  Mehr Tastendrücke als die eigenen heißt, du hast getippt. Sondertasten allein (⇧ ⌘ ⌥ ⌃) brechen
  wie bisher nicht ab, Mausbewegung und jede andere Taste schon.
- **Fenster landeten einen Schreibtisch zu früh.** Ein Schreibtischwechsel dauert unter macOS 27.2
  länger als die 0,9 s, die Seam nach jedem ⌃←/⌃→ wartete; ein Druck ging verloren. Seam wartet jetzt,
  bis der Wechsel wirklich passiert ist.
- **Mit drei Bildschirmen parkte Seam Fenster zufällig auf dem kleinsten.** Beim Wechsel auf demselben
  Bildschirm parkt Seam ein Fenster kurz auf einem anderen — jetzt immer auf dem größten, auf den es
  ohne Verkleinern passt.

Geprüft mit drei Bildschirmen (Ultrawide, Hochkant, kleiner Zusatzbildschirm): Fenster zwischen
Schreibtischen und Bildschirmen 6 von 6 am Ziel, Finder-Fenster nach dem Verschieben 3 von 3 zurück.
Der automatische Lauf nach dem Aufwachen ist mit dieser Version noch nicht über Nacht beobachtet.

## [0.7.0] — 2026-10-19

### Neu

- **Layouts pro Schreibtisch.** Seam merkt sich, welche App auf welchem Schreibtisch liegt und wie
  groß ihre Fenster sind, und stellt es wieder her — per Knopf, mit ⌃⌥⌘L und ab Werk automatisch
  nach der Anmeldung und wenn ein Bildschirm dazukommt. Anlass (Michael, 19.10.): „Es wirft nach
  jedem Neustart alles durcheinander.“ Gemessen: macOS legt die Schreibtische eines zweiten
  Bildschirms am USB-C-Kabel nach jedem Neustart neu an oder schiebt sie auf den Hauptbildschirm;
  die Dock-Zuweisung „Diesem Schreibtisch zuweisen“ zeigt danach ins Leere. Liegen Schreibtische
  auf dem falschen Bildschirm, sagt Seam genau, welche, und räumt auf, sobald du sie in Mission
  Control zurückgezogen hast. Seam bewegt dafür sichtbar Maus und Tastatur (nur ⌃←/⌃→) und bricht
  sofort ab, wenn du eingreifst. Layout ändern: neu speichern oder Einstellungen → Layouts →
  „Layout bearbeiten …“. Sicherheitsentwurf: E17.
  Geprüft mit zwei Bildschirmen (Neustart: 16 von 16 Apps wieder am Platz). Mit zwei Bildschirmen
  bewegt Seam Fenster ganz ohne Klick; mit nur einem greift es das Fenster an der Titelleiste —
  bei Apps, deren Kopfzeile eine Web-Oberfläche ist, kann das scheitern, Seam nennt die App dann.
  Seam räumt auch 10 Sekunden nach seinem eigenen Start auf, also auch nach einem Update.

### Behoben

- **Space-Namen gingen nach einem Neustart verloren.** macOS legt beim Neustart manche
  Schreibtische neu an, vor allem auf einem zweiten Bildschirm am USB-C-Kabel (gemessen 19.10.:
  bei jedem Neustart). Der neue Schreibtisch hatte keinen Namen mehr, man musste neu benennen.
  Jetzt merkt sich Seam auch, an welcher Stelle (Bildschirm + Position) ein Name stand, und gibt
  ihn einem neu angelegten Schreibtisch an dieser Stelle zurück — nie doppelt. Schreibtische, die
  macOS nur verschiebt, behalten ihren Namen wie bisher.

### Intern

- Tests hinterlassen keine Einstellungsdateien mehr in `~/Library/Preferences` (vorher eine je
  Testlauf).

## [0.6.1] — 2026-10-16

### Behoben

- **Bildschirm blitzte in Browsern kurz hell (Abdunklung an).** Fuhr man über einen Link, öffnete
  die Download-Liste oder schloss „Sichern unter“, war der ganze Hintergrund 0,1 bis 0,3 Sekunden
  hell (Video und Messung 16.10., Helium). Seam legte die Abdunklung unter das oberste Fenster der
  App, und das war oft ein flüchtiges Zusatzfenster wie die Linkanzeige unten im Browser.
  Verschwand es, ging die Abdunklung aus oder rutschte nach unten. Jetzt liegt sie unter dem
  Fenster, in dem du arbeitest, und bleibt dort, solange macOS kurz kein aktives Fenster meldet.
  Kleine Fenster wie Linkanzeigen und Tooltips zählen nie. Seam prüft außerdem nach dem
  Einsortieren, ob die Abdunklung richtig liegt. Der Fehler bestand schon vor 0.6.

## [0.6.0] — 2026-10-16

### Neu

- **Abdunkeln je Bildschirm.** Neues Fenster „Abdunkeln“ (Einstellungen → Hintergrund abdunkeln →
  „Bildschirme, Stärke, Apps, Spaces …“). Für jeden Bildschirm wählst du: ganz dunkel (wie
  bisher), oberstes Fenster hell (auf jedem Bildschirm bleibt dessen oberstes Fenster hell, zum
  Beispiel Teams unten und Outlook oben) oder nicht abdunkeln. Dazu die Stärke je Bildschirm.
- **Apps nie abdunkeln.** Fenster der gewählten Apps bleiben hell, auch wenn sie hinten liegen.
  Liegt ein anderes Fenster darüber, ist dieses weiter abgedunkelt.
- **Spaces ohne Abdunkeln.** Je Space ein Schalter, zum Beispiel aus für einen Grafik-Space.
- **Alle Fenster der aktiven App hell** (Schalter in den Einstellungen, ab Werk aus). Bisher blieb
  nur ihr oberstes Fenster hell.

### Geändert

- Die Stärke steht jetzt je Bildschirm im Fenster „Abdunkeln“. Bildschirme ohne eigene Wahl
  behalten die bisher eingestellte Stärke.

## [0.5.6] — 2026-10-12

### Behoben

- **Bildschirm blitzte bei jedem App-Wechsel (Abdunklung an).** Klickte man auf eine andere App,
  machte Seam die schon stehende Abdunklung kurz unsichtbar und blendete sie neu ein, der ganze
  Hintergrund war dabei etwa 0,3 Sekunden hell (Video und Messung 12.10.: Deckkraft fiel bei
  Outlook ↔ Edge jedes Mal auf 30 %). Jetzt wird sie nur unter das neue Fenster geschoben. Sanft
  eingeblendet wird nur noch, wenn sie vorher ganz aus war. 0.5.5 hatte nur den Fall „App ohne
  Fenster“ behoben.

## [0.5.5] — 2026-10-12

### Behoben

- **Bildschirm flackerte bei eingeschalteter Abdunklung.** Kam ein Programm ohne eigenes Fenster
  nach vorn (etwa aus der Menüleiste) oder hatte die vordere App kurz kein aktives Fenster, nahm
  Seam die Abdunklung weg und setzte sie mit der nächsten App wieder, der ganze Hintergrund wurde
  also kurz hell und wieder dunkel. Gemessen bis zu 25-mal in der Stunde. Jetzt bleibt die
  Abdunklung in diesem Fall stehen. Sie geht nur noch aus, wenn der Schreibtisch vorn liegt oder
  das abgedunkelte Fenster geschlossen wurde.

### Intern

- Datenschutzerklärung, README und Sicherheitsdesign (E13) nennen jetzt auch die Prüfung, ob die
  vordere App der Finder ist. Das Protokoll nennt dabei nur die Prozessnummer.

## [0.5.4] — 2026-10-10

### Neu

- **Hinweis an der Naht, wenn ein Fenster nicht kleiner wird.** Bisher blieb Seam still, wenn
  ein Fenster an seiner Mindestgröße stand: Die Naht sprang zurück oder die Fenster überlappten,
  und es sah aus, als funktioniere das Mitziehen nicht. Jetzt erscheint für einige Sekunden ein
  Schild an der Naht, etwa „Outlook geht nicht schmaler als 980 pt“. Passen beide Fenster nicht
  nebeneinander (gemessen: Edge mindestens 500 pt + Outlook 980 pt auf einem 1470 pt breiten
  MacBook), nennt das Schild beide Mindestbreiten und den Tipp, eine Seitenleiste einzuklappen.

## [0.5.3] — 2026-10-10

### Behoben

- **Fenster „Link-Regeln“ schnitt links und rechts ab** („ue Regel“, „Hinzufüge“, Nummer und
  Papierkorb fehlten). Das Fenster war noch auf die alte Breite festgelegt. Jetzt ist es so breit
  wie sein Inhalt (gemessen: 652 statt 560 Punkt).

## [0.5.2] — 2026-10-10

### Neu

- **Taste für die Browser-Auswahl wählbar.** Externe Tastaturen haben oft keine Fn-Taste. Unter
  Einstellungen → „Links“ → „Auswahl beim Klick mit“ schaltest du Fn, ⌥, ⇧ und ⌃⌥ einzeln ein.
  Ab Werk wirken Fn und ⌥. ⌃⌥ verlangt beide Tasten zusammen.

## [0.5.1] — 2026-10-10

### Geändert

- **Link-Regeln: neuer Bereich „Neue Regel“.** Du wählst Website oder App (z. B. Links aus
  Outlook in Edge), dazu den Browser, und fügst die Regel hinzu. Apps, die gerade nicht laufen,
  findest du über „Andere App …“.

### Behoben

- **Fenster „Link-Regeln“ war zu klein.** Die Liste schrumpfte auf eine halbe Zeile. Jetzt hat das
  Fenster eine feste Größe und die Liste scrollt.
- **Eine getippte Website ging verloren**, wenn du nicht Return gedrückt hast. Jetzt gilt sie,
  sobald sie gültig ist.
- **Das Auswahlfenster schloss sich sofort**, wenn die App, aus der der Link kam (z. B. Obsidian),
  sich den Fokus zurückholte. Der Link öffnete dann gar nicht. Jetzt bleibt das Fenster offen, bis
  du wählst, Esc drückst oder es schließt. Ein neuer Link ersetzt ein offenes Auswahlfenster,
  statt verloren zu gehen.

## [0.5.0] — 2026-10-10

### Neu

- **Links an den richtigen Browser.** Seam kann dein Standardbrowser sein und gibt jeden Link an
  den Browser weiter, den du dafür bestimmt hast: nach Website (`cineweb.de` → Chrome, gilt auch
  für `www.cineweb.de`) oder nach der App, aus der der Link kommt. Hältst du beim Klick die
  Fn-Taste, erscheint ein kleines Fenster mit deinen Browsern: Ziffer 1–9 oder Klick öffnet,
  mit ⌘ merkt sich Seam die Website als Regel, Esc bricht ab. Bekannte Tracking-Anhänge wie
  `utm_source` oder `fbclid` schneidet Seam vorher ab (abschaltbar). HTML-Dateien öffnet Seam im
  Standard-Browser. Einschalten unter Einstellungen → „Links“. Seam lädt keine Seite selbst,
  schreibt keine Adresse ins Protokoll und führt keinen Verlauf.

### Geändert

- **Einstellungen in zwei Spalten.** Mit dem neuen Bereich „Links“ wäre das Fenster höher als
  ein MacBook-Bildschirm geworden.

### Behoben

- **„Bei Anmeldung starten“ war ausgegraut** mit dem Hinweis „Nur möglich, wenn Seam im Ordner
  Programme liegt“, obwohl Seam dort lag. macOS meldet vor der allerersten Anmeldung „nicht
  gefunden“, Seam hielt das für „geht nicht“. Jetzt lässt sich der Schalter einschalten.

## [0.4.3] — 2026-10-09

### Behoben

- **Space-Name in der Menüleiste überlappte manchmal mit dem Symbol daneben.** Wurde der Name nach
  einem Space-Wechsel länger (z. B. von „Arbeit“ zu „Produktivität“), behielt das Seam-Symbol seine
  alte Breite und der Text lief unter das nächste Symbol. Jetzt passt sich die Breite bei jedem
  Wechsel an (gemessen: 59 → 100 pt für „Produktivität“).

## [0.4.2] — 2026-10-09

### Geändert

- **Einstellungen im Seam-Look:** Das Einstellungsfenster hat jetzt dieselben Karten, Farben und
  die Schrift wie das Seam-Fenster. Die Schalter sind in Seams Farbe und werden nicht mehr grau,
  wenn du in ein anderes Fenster klickst.

### Behoben

- **Einstellungen, Hilfe und „Spaces benennen“ erscheinen im Space, in dem du gerade bist.**
  Vorher sprang macOS beim erneuten Öffnen in den Space, in dem das Fenster zuerst aufging.

## [0.4.1] — 2026-10-09

### Geändert

- **Spaces-Liste wieder im Seam-Fenster:** Unter den Kacheln stehen alle Spaces mit Nummer und
  Namen, der aktuelle ist farbig hervorgehoben. Ein Klick öffnet „Spaces benennen“; wechseln geht
  weiter mit ⌃← / ⌃→ oder Mission Control. Mit mehreren Bildschirmen gibt es je Bildschirm eine Zeile.
- Das Seam-Fenster ist etwas breiter, damit alle Kacheln mit vollem Rand hineinpassen.

## [0.4.0] — 2026-10-09

### Neu

- **Neues Design:** Ein Klick auf das Seam-Symbol öffnet statt des Systemmenüs ein Glas-Fenster
  im Stil von macOS 27. Oben der aktuelle Space, darunter alle Anordnungen als Kacheln mit
  Piktogramm (Quer/Hochkant umschaltbar, beim Überfahren Name und Kürzel), unten Knöpfe für
  Abdunkeln, Spaces, Einstellungen, Hilfe und Beenden. Ein Klick auf eine Kachel wirkt auf das
  vordere Fenster der App, die du zuletzt benutzt hast.
- **Einstellungen im eigenen Fenster**, nach Themen gegliedert (Fenster, Tastenkürzel,
  Abdunkeln, Spaces, Allgemein).
- **Neues App-Symbol:** zwei Hälften mit Lichtnaht, als Ebenen-Symbol aus Icon Composer. macOS
  zeigt es passend in Hell, Dunkel, Klar und Getönt.
- Schrift Plus Jakarta Sans wie in den anderen Apps der Familie (Lizenz in „Hilfe“ → „Fremdcode“).
- **Nur den Space-Namen zeigen:** Unter „Einstellungen“ → „Symbol ausblenden, wenn ein Space-Name
  steht“ verschwindet das Seam-Symbol aus der Menüleiste, solange dort ein Name steht. Spaces ohne
  eigenen Namen zeigen weiter das Symbol, damit Seam immer anklickbar bleibt. Fehlt die
  Bedienungshilfen-Freigabe, bleibt das durchgestrichene Symbol als Warnung sichtbar.

### Geändert

- Die Liste aller Spaces steht nicht mehr im Menü, sondern unter „Spaces benennen“ (Knopf unten
  im Seam-Fenster oder Klick auf den Space-Namen oben). Der aktuelle Space ist dort markiert.
- „Nach Updates suchen …“ liegt in den Einstellungen (Zahnrad) unter „Allgemein“. Ein gefundenes
  Update steht oben im Seam-Fenster.

### Behoben (Code-Prüfung)

- **Andocken per Ziehen ging manchmal nicht:** Packte man ein Fenster knapp unter der Oberkante
  der Titelleiste, hielt Seam das Verschieben für ein Größeziehen. Dann erschien keine
  Andockfläche, und bei kurzem Ziehen wurde das Fenster beim Loslassen niedriger.
- **Kacheln auf Hochkant-Bildschirmen** taten teils nichts oder das Falsche. Jetzt passen sie
  sich dem Bildschirm des Fensters an.
- **Tastenkürzel verschoben Seams eigene Fenster** (Einstellungen, Spaces benennen). Jetzt nicht mehr.
- **„Bei Anmeldung starten“** zeigt an, wenn macOS noch eine Freigabe braucht, mit Knopf dorthin,
  und meldet Fehler, statt sie zu verschlucken.
- **Entzieht man Seam die Bedienungshilfen** im laufenden Betrieb, zeigt es das jetzt an.
- **Geteilte Fenster:** Ein Paar löst sich nicht mehr, nur weil eine App kurz nicht antwortet oder
  man gleich nach dem Teilen klickt. Zweimal schnell die Naht verschieben verliert keine Stufe mehr.
- **Weniger Last:** Beim Ziehen, bei jedem Mausklick und beim Abdunkeln fragt Seam andere Apps
  deutlich seltener ab. Eine hängende App kann Seam nicht mehr sekundenlang einfrieren.
- **Sicherheit:** Auch der Update-Feed ist jetzt signiert, nicht nur das Update selbst.

## [0.3.0] — 2026-10-09

### Neu

- **Namen für Spaces:** Gib deinen Schreibtischen Namen wie „Arbeit“ oder „Grafik“. Der Name des
  aktuellen Space steht neben dem Seam-Symbol in der Menüleiste, im Menü unter „Spaces“ siehst
  du alle mit Häkchen beim aktuellen. Benennen über „Spaces“ → „Spaces benennen …“. Die Namen
  bleiben auch, wenn macOS die Spaces neu anordnet. Zu einem Space springen kann Seam nicht,
  dafür bleiben ⌃← / ⌃→ und Mission Control. Abschalten der Anzeige: „Einstellungen“ →
  „Space-Namen in der Menüleiste“.

## [0.2.1] — 2026-10-09

### Behoben

- **„Nach Updates suchen …“ blieb ausgegraut.** Beim Start prüft Seam kurz selbst auf Updates,
  in dieser Zeit ist der Eintrag gesperrt. Das Menü merkte sich diesen Zustand und gab den
  Eintrag danach nicht mehr frei. Jetzt folgt der Eintrag dem tatsächlichen Zustand.
  Wer 0.1.x oder 0.2.0 nutzt, installiert 0.2.1 einmal von Hand (ZIP laden, Seam.app in
  *Programme* ersetzen), danach klappt das Update über das Menü wieder.

## [0.2.0] — 2026-10-09

### Neu

- **Geteilte Fenster bleiben zusammen:** Zwei Fenster, die du mit ⌃⌥S geteilt hast, gelten als
  Paar. Holst du eines nach vorn, kommt das andere mit, auch wenn es von einem dritten Fenster
  verdeckt war. Minimierst du eines oder holst es zurück, folgt das andere. Der Fokus bleibt
  dabei auf dem Fenster, das du angeklickt hast.
- Das Paar löst sich von selbst, wenn ein Fenster geschlossen wird, die App endet oder
  ausgeblendet wird, ein neues ⌃⌥S eines der Fenster erfasst oder die beiden nicht mehr
  nebeneinander stehen. Abschalten: „Einstellungen“ → „Geteilte Fenster bleiben zusammen“.
- **Hintergrund abdunkeln:** Seam dunkelt alle Fenster außer dem aktiven ab, damit du sofort
  siehst, wo du tippst. Bei einem geteilten Paar bleiben beide hell. Stärke leicht, mittel oder
  stark. Ab Werk aus: „Einstellungen“ → „Hintergrund abdunkeln“. Nutzt du HazeOver, beende es
  vorher, sonst wird doppelt abgedunkelt.

## [0.1.1] — 2026-10-08

### Geändert

- **Menü aufgeräumt:** Die Tastenkürzel fürs Querformat stehen jetzt direkt im Menü und sind mit
  einem Klick erreichbar. Einstellungen, die Kürzel für Hochkant-Bildschirme, „Bei Anmeldung
  starten“, „Nach Updates suchen …“ und die Hilfe liegen im Untermenü „Einstellungen“. Hinweise
  (Freigabe fehlt, Kürzel belegt, Update verfügbar) bleiben oben im Menü.

## [0.1.0] — 2026-10-08

Erste öffentliche Version.

### Neu

- **Fenster per Tastenkürzel anordnen:** Hälften, Viertel, Drittel, zwei Drittel, maximieren,
  zentrieren, ursprüngliche Größe, nächster und vorheriger Bildschirm. Hochkant gestellte
  Bildschirme haben einen eigenen Satz (oben, Mitte, unten). Welcher gilt, entscheidet der
  Bildschirm, auf dem das Fenster liegt.
- **Zwei Fenster teilen (⌃⌥S):** Das aktive Fenster und das zuletzt benutzte zweite teilen sich
  den Bildschirm, beide in voller Höhe. Jedes bleibt auf seiner Seite.
- **Naht verschieben (⌃⌥⇧← / ⌃⌥⇧→):** Die gemeinsame Kante springt zwischen festen Stufen
  (⅓ · ⅜ · ½ · ⅝ · ⅔). Beide Fenster gehen in einem Schritt mit. Hochkant: nach oben und unten.
- **Kürzel setzen den Nachbarn mit:** Setzt du ein Fenster per Kürzel auf eine Hälfte, ein Drittel
  oder ein Viertel, rückt das gegenüberliegende Fenster an die Naht. Neben einer Hälfte bekommt
  es die volle Höhe.
- **Mitziehen beim Loslassen:** Ziehst du die gemeinsame Kante zweier Fenster mit der Maus, setzt
  Seam das Nachbarfenster beim Loslassen bündig an die neue Kante. Erreicht der Nachbar seine
  Mindestgröße, bleibt die Kante dort stehen. Nur sichtbare Nachbarn ziehen mit.
- **Andocken per Ziehen** an den Bildschirmrand mit Vorschaufläche: Seitenmitte für Hälften,
  Ecken für Viertel, oberer Rand zum Maximieren, unterer Rand für Drittel und zwei Drittel.
  Ziehst du ein angedocktes Fenster wieder heraus, bekommt es seine ursprüngliche Größe zurück.
- **Abstand zwischen Fenstern** wählbar: kein Abstand, 5, 10 oder 20 pt.
- **Menü mit allen Kürzeln:** anklickbar, mit Piktogramm der Zielfläche. Die Tasten sind nach der
  eingestellten Tastaturbelegung beschriftet.
- **Updates** über Sparkle. Beim ersten Mal fragt Seam, ob es automatisch suchen darf. Findet
  eine Prüfung ein Update, steht es im Menü.
- **Hilfe** im Menü: Bedienung, Änderungen und Lizenzen.
