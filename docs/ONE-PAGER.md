# Seam

**Fenster anordnen in der Menüleiste. Zwei Fenster, eine Naht, und beide gehen mit.**

<img src="../assets/Seam-App_Icon-1024.png" width="128" alt="Seam">

Kostenlos · Open Source (MIT) · für macOS 27 auf Macs mit Apple Silicon · kein Konto, keine Analyse

**Website:** [miwixyz.github.io/Seam](https://miwixyz.github.io/Seam/)

---

## Seam in 30 Sekunden

Seam legt Fenster per Tastenkürzel auf Hälften, Viertel und Drittel, oder du ziehst sie an den Bildschirmrand und eine Fläche zeigt dir vorher, wo sie landen.

Die Besonderheit ist die Naht. Mit ⌃⌥S teilst du den Bildschirm zwischen dem aktiven und dem zuletzt benutzten Fenster. Mit ⌃⌥⇧← und ⌃⌥⇧→ verschiebst du die Kante zwischen beiden in festen Stufen, und beide Fenster gehen im selben Schritt mit. Wird das eine breiter, wird das andere schmaler, ohne dass du es von Hand nachziehen musst.

---

## Neu in 1.8

**Suche im Umschalter.** Bei offenem ⌘Tab einfach lostippen: Es bleiben nur Fenster, deren App-Name
oder Titel passt. Ab dem ersten Buchstaben bleibt der Umschalter offen, Return holt das Fenster nach vorn.

## Neu in 1.7

**Einstellungen mitnehmen.** „Einstellungen sichern …“ schreibt die Einrichtung in eine Datei (Vorschlag
iCloud Drive), „Einstellungen laden …“ übernimmt sie auf dem zweiten Mac, nach Rückfrage und mit Neustart.
Space-Namen, Layouts und Hintergründe bleiben auf dem jeweiligen Mac.

## Neu in 1.6

**Mitteilungen an deinem Platz.** macOS zeigt Mitteilungen immer oben rechts, gern genau über Browser-Tabs und Knöpfen. In den Einstellungen klickst du einen von neun Plätzen an: eine Ecke, eine Kante oder die Bildschirmmitte. Kommen mehrere Mitteilungen auf einmal, stapelt Seam sie dort. Die aufgeklappte Mitteilungszentrale bleibt rechts. Mit „Testmitteilung zeigen“ siehst du gleich, wie es aussieht. Ab Werk aus. Seam liest dafür nur Lage und Größe der Banner, nie Absender oder Text.

**Option gehört macOS (1.6.5).** Hältst du beim Ziehen die Option-Taste, zeigt Seam keine Andockfläche und zieht keine Nachbarn mit. Dann kachelt macOS das Fenster wie gewohnt, und Größeziehen mit Option wirkt auf beide Seiten. Ohne Option bleibt alles wie bisher.

---

## Neu in 1.5

**Neues Aussehen.** Das Seam-Fenster in der Menüleiste und alle Einstellungsfenster liegen jetzt auf einem ruhigen Farbverlauf, und ein buntes Schreibtischbild färbt sie nicht mehr ein. „Quer“ und „Hochkant“ wechselst du mit einer leuchtenden Pille, der aktuelle Space leuchtet genauso, und die runden Knöpfe unten sitzen zusammen in einer schwebenden Glasleiste. Neu ist auch ein kurzer Ton beim Einrasten (ab Werk aus), dazu tragen App und Menüleiste das Maskottchen der App-Familie.

---

## Neu in 1.4

**Stream Deck: Layout und Hintergrund.** „Layout“ speichert das Layout deiner Bildschirm-Kombination oder stellt es wieder her; die Taste löst erst nach 0,8 Sekunden Halten aus, und „Aufräumen“ bricht ab, sobald du die Maus anfasst. „Hintergrund“ wechselt zum nächsten oder vorigen Bild eines Ordners, den du in den Einstellungen wählst, nur lokal und nie aus dem Netz. Die Leiste zeigt die Stelle im Ordner, auf Wunsch (ab Werk aus) auch ein kleines Vorschaubild. Das geht an die Stream-Deck-App von Elgato, auch wenn es ein privates Foto ist, deshalb der eigene Schalter. Zwei neue Profile „Seam Layout“ für Stream Deck + und Neo.

---

## Neu in 1.3

**Stream Deck.** Mit einem Plugin für Elgatos Stream Deck verschiebst du die Naht und setzt Fenster, ohne die Maus zu holen. Der Regler „Naht“ springt durch ⅓ ⅜ ½ ⅝ ⅔ und zeigt die Stufe auf der Leiste, Drücken teilt zwei Fenster. „Platz“ setzt das vordere Fenster auf eine feste Fläche, als Taste oder als Regler: Drehen wählt die Fläche, Drücken wendet sie an. Vier fertige Profile für Stream Deck + und Neo liegen dabei. Ab Werk aus: Einstellungen → „Allgemein“ → „Stream Deck …“, dann „Plugin installieren“. Das Plugin kann nur feste Befehle senden, Seam prüft es und Elgatos App vor dem ersten Byte, und zurück gehen nur Zahlen und Zustände, keine Namen.

---

## Neu in 1.2

**Kürzel-Blatt.** Halte ⌘ allein gedrückt, und nach einem kurzen Moment (ab Werk 0,6 Sekunden) zeigt Seam die Kürzel der App, die gerade vorn ist, nach Menüs geordnet. Das Blatt ist nur zum Ansehen: Du klickst nichts an, und es nimmt dir den Fokus nicht. Es verschwindet, sobald du ⌘ loslässt, klickst oder eine weitere Sondertaste dazunimmst. Dafür liest Seam die Menüleiste der vordersten App, nur Menüpunkte mit Kürzel, nur im Arbeitsspeicher und nur, solange das Blatt zu sehen ist. Von der Tastatur sieht Seam dabei nur, ob ⌘ allein gehalten wird, keine Buchstaben, und es braucht keine zusätzliche Freigabe. Kürzel mit ⌘ und einer Ziffer lässt das Blatt weg, weil dahinter oft Fensterlisten mit Dokumentnamen stehen. Apps, die ihre Kürzel nicht in der Menüleiste führen, zeigen weniger oder nichts. Ab Werk aus: Einstellungen → „Kürzel-Blatt“.

---

## Neu in 1.1

**Wach bei zugeklapptem Deckel.** Klappst du ein MacBook ohne externen Bildschirm zu, schläft es ein. Mit der Tasse unten im Seam-Fenster nicht. Der kleine Helfer SeamWake schaltet dafür den Ruhezustand ab. Und er schaltet ihn selbst wieder ein, wenn der Akku ohne Netzteil auf 20 % fällt oder der Mac zu warm wird, ebenso wenn Seam beendet wird oder der Mac neu startet. Ob es gerade an ist, siehst du am gefüllten Seam-Symbol in der Menüleiste. Beim ersten Einschalten will macOS eine Freigabe unter Anmeldeobjekte → App-Hintergrundaktivitäten.

---

## Neu in 1.0

**Hintergrund auf allen Schreibtischen.** macOS übernimmt ein Hintergrundbild nur für den Schreibtisch, der gerade offen ist. Seam setzt dein Bild deshalb auf jedem weiteren nach, sobald du dorthin wechselst. Du kannst einzelnen Schreibtischen auch ein eigenes Bild geben, die übrigen zeigen das Hauptbild. Und die Dock-Vorschau wartet länger, bevor sie aufgeht (einstellbar bis 2 Sekunden). Wer nur übers Dock fährt, sieht sie nicht mehr.

**Korrekturen.** Kurz ⌘Tab geht zur App, die du davor benutzt hast, nicht mehr zum zweiten Fenster der App vorn. Liegen zwei gleich große Fenster übereinander, holt Seam kein falsches nach vorn. Hält ein Fenster seine Mindestgröße, ragt es nach einem Kürzel nicht mehr aus dem Bildschirm; der Nachbar rückt nach. Die Supertaste legt die Feststelltaste erst um, wenn die Freigabe da ist. Hintergrundbilder schneidet Seam jetzt nebenbei zu, Kürzel und ⌘Tab reagieren dabei weiter.

---

## Neu in 0.12

**Fensterumschalter.** ⌘Tab zeigt jedes Fenster einzeln mit Vorschaubild, auch minimierte und solche auf anderen Schreibtischen. ⌘< zeigt nur die Fenster der vorderen App. Solange du ihn nutzt, schaltet Seam den Umschalter von macOS ab und beim Beenden wieder ein.

**Dock-Vorschau.** Bleibt der Zeiger kurz auf einem App-Symbol im Dock, zeigt Seam deren Fenster als Bilder. Ein Klick holt das Fenster nach vorn. Ein neuer Schalter hält außerdem die Spaces in deiner Reihenfolge.

**Supertaste.** Die Feststelltaste gehalten wirkt wie ⇧⌃⌥⌘. Das erledigt ein kleiner Helfer namens SeamKeys mit eigener Freigabe; Seam selbst liest weiter keine Tastatur mit.

Umschalter und Dock-Vorschau brauchen für die Bilder die Freigabe „Bildschirmaufnahme“. Alle drei sind ab Werk aus.

---

## Neu in 0.11

**Alles öffnen.** Neben „Aufräumen“ steht im Seam-Fenster jetzt „Alles öffnen“. Der Knopf startet die Apps aus deinem Layout, die noch nicht offen sind, und räumt danach auf. „Aufräumen“ und ⌃⌥⌘L sortieren weiter nur Fenster, die schon offen sind. Apps startet Seam nur über diesen Knopf, nie von selbst. Tipp: Weise jeder App im Dock über Optionen → „Zuweisen zu“ ihren Schreibtisch zu. Dann legt macOS sie schon beim Öffnen richtig ab, und Seam muss nur noch die Größe setzen.

---

## Neu in 0.10

**Hintergründe online aussuchen, für hell und für dunkel.** Im Fenster „Hintergrund“ öffnet „Online aussuchen …“ kostenlose Fotos und Videos von Pixabay, Pexels und Wikimedia Commons. Ein Klick auf „Für hell“ oder „Für dunkel“ lädt die Datei und setzt sie, und schaltet macOS um, wechselt der Hintergrund mit. Für das Gesamtbild über mehrere Monitore gibt es je Monitor einen Ausgleich in 2-mm-Schritten, falls einer tiefer steht als gedacht. Außerdem behoben: Ein kleinerer Monitor neben einem großen rutschte im Gesamtbild um ein paar Zentimeter nach unten.

---

## Neu in 0.9

**Ein Hintergrund über alle Monitore.** Im neuen Fenster „Hintergrund“ wählst du ein Video oder ein Bild. Das Video läuft ohne Ton in Endlosschleife hinter den Schreibtisch-Symbolen, das Bild wird ein ganz normaler macOS-Hintergrund. Mit mehreren Monitoren kann es auch ein Gesamtbild sein. Dafür rechnet Seam in Millimetern. Nach Bildpunkten verteilt, würde das Bild an der Kante springen, sobald ein Monitor feiner auflöst als sein Nachbar. So läuft es gerade weiter.

---

## Neu in 0.8

**Aufräumen, das auch mit drei Bildschirmen sitzt.** Unter macOS 27.2 brach Seam das Aufräumen manchmal mittendrin ab, und Fenster blieben auf dem falschen Schreibtisch liegen. Das ist behoben. Neu dazu: Fenster, die auf allen Schreibtischen eines Bildschirms liegen, gehören jetzt zum Layout, zum Beispiel ein Finder-Fenster auf einem kleinen Zusatzbildschirm. Schiebt macOS so ein Fenster beim Aufwachen weg, setzt Seam es zurück. Maus und Tastatur braucht es dafür nicht.

---

## Neu in 0.7

**Layouts pro Schreibtisch.** Seam merkt sich, welche App auf welchem Schreibtisch liegt und wie groß ihre Fenster sind. Nach einem Neustart, wenn macOS wieder alles durcheinandergeworfen hat, räumt Seam von selbst auf, oder du drückst ⌃⌥⌘L. Hat macOS Schreibtische auf den falschen Bildschirm geschoben, sagt Seam dir genau, welche, und macht den Rest, sobald du sie in Mission Control zurückgezogen hast. Seam bewegt dafür sichtbar die Maus und bricht ab, sobald du eingreifst.

---

## Neu in 0.6

**Abdunkeln je Bildschirm.** Jeder Bildschirm bekommt seine eigene Einstellung: ganz abdunkeln, das oberste Fenster hell lassen oder gar nicht abdunkeln, dazu eine eigene Stärke. Einzelne Apps und Spaces kannst du ganz ausnehmen. Die Fenster dieser Apps bleiben hell, auch wenn sie hinten liegen. Und wer mag, lässt alle Fenster der aktiven App hell statt nur das oberste. Du findest das alles im neuen Fenster „Abdunkeln“.

---

## Neu in 0.5

**Links an den richtigen Browser.** Seam kann jetzt dein Standardbrowser sein. Klickst du in Mail, Slack oder einer anderen App auf einen Link, landet er in dem Browser, den du dafür festgelegt hast, nach Website oder nach der App, aus der er kommt. Die Idee kennst du vielleicht von Velja. Hältst du beim Klick Fn oder ⌥ gedrückt, wählst du den Browser selbst. Welche Taste das ist, stellst du ein, auch für externe Tastaturen ohne Fn. Tracking-Anhänge wie utm_source schneidet Seam vorher ab. Es ruft die Links nicht selbst ab und führt keinen Verlauf. Dazu: Die Einstellungen stehen in zwei Spalten, und „Bei Anmeldung starten“ lässt sich wieder einschalten. Seit 0.5.4 zeigt ein Schild an der Naht, wenn ein Fenster nicht kleiner geht.

---

## Neu in 0.4

**Neues Gesicht.** Ein Klick auf das Seam-Symbol öffnet ein Glas-Fenster im Stil von macOS 27: oben der aktuelle Space, darunter alle Anordnungen als Kacheln mit Piktogramm, unten Knöpfe für Abdunkeln, Spaces, Einstellungen und Hilfe. Die Einstellungen haben ein eigenes Fenster. Dazu ein neues App-Symbol aus zwei Hälften mit einer Lichtnaht, das macOS passend in Hell, Dunkel, Klar und Getönt zeigt.

**Nur der Space-Name.** Wer mag, blendet das Seam-Symbol aus, solange ein Space-Name in der Menüleiste steht. Auf Spaces ohne Namen bleibt das Symbol, damit Seam immer erreichbar ist. Seit 0.4.1 stehen im Seam-Fenster unter den Kacheln wieder alle Spaces, der aktuelle ist hervorgehoben. Seit 0.4.2 sehen die Einstellungen aus wie das Seam-Fenster und öffnen sich im Space, in dem du gerade bist.

---

## Neu in 0.3

**Namen für Spaces.** Gib deinen Schreibtischen Namen wie „Arbeit“, „Privat“ oder „Grafik“. Der Name des aktuellen Space steht neben dem Seam-Symbol in der Menüleiste. Unter „Spaces benennen“ siehst du alle, der aktuelle ist markiert. Die Namen hängen am Space selbst, nicht an seiner Position. Ordnet macOS die Spaces neu an, stimmen sie weiter. Wechseln geht wie gewohnt mit ⌃← und ⌃→ oder über Mission Control.

---

## Neu in 0.2

**Geteilt bleibt zusammen.** Zwei Fenster, die du mit ⌃⌥S geteilt hast, gelten als Paar. Holst du eines nach vorn, kommt das andere mit, auch wenn ein drittes Fenster darüber lag. Der Fokus bleibt dort, wo du geklickt hast. Minimierst du eines, folgt das andere. Das Paar löst sich von selbst, sobald ein Fenster schließt, die App endet oder die beiden nicht mehr nebeneinander stehen.

**Hintergrund abdunkeln.** Alle Fenster außer dem aktiven treten zurück, bei einem Paar bleiben beide hell. Drei Stärken, ab Werk aus. Wer schon HazeOver nutzt, lässt nur eines von beiden abdunkeln.

---

## Die Naht

Mit ⌃⌥S teilen sich das aktive Fenster und das Fenster, das du davor benutzt hast, den Bildschirm. Jedes bleibt auf seiner Seite, beide in voller Höhe. ⌃⌥⇧← und ⌃⌥⇧→ verschieben die Naht zwischen den Stufen ⅓, ⅜, ½, ⅝ und ⅔. Auf einem hochkant gestellten Bildschirm wandert sie nach oben und unten.

Auch die normalen Kürzel nehmen den Nachbarn mit: Legst du ein Fenster auf eine Hälfte, ein Drittel oder ein Viertel, rückt das Fenster gegenüber an die Naht. Ziehst du die gemeinsame Kante mit der Maus, bewegt sich zunächst nur dein Fenster. Beim Loslassen setzt Seam das Nachbarfenster bündig an die neue Kante.

Es ziehen nur sichtbare Nachbarn mit. Stößt ein Fenster an seine Mindestgröße, bleibt die Kante dort stehen, und ein Schild an der Naht sagt kurz, welches Fenster nicht kleiner geht. Passen zwei Fenster gar nicht nebeneinander, etwa Edge und Outlook mit Ordnerbereich auf einem MacBook, sagt das Schild auch das.

---

## Was Seam kann

| Was du willst | So macht es Seam |
|---|---|
| Zwei Fenster nebeneinander | ⌃⌥S teilt den Bildschirm zwischen dem aktiven und dem zuletzt benutzten Fenster |
| Ein Fenster breiter, das andere schmaler | ⌃⌥⇧← und ⌃⌥⇧→ verschieben die Naht in festen Stufen, beide Fenster gehen mit |
| Ein Fenster auf eine Hälfte oder in eine Ecke | Je ein Kürzel für jede Hälfte und jedes Viertel |
| Drittel und zwei Drittel | Je ein Kürzel für links, Mitte und rechts, als Drittel oder als zwei Drittel |
| Bildschirm füllen oder Fenster mittig setzen | Maximieren mit ⌃⌘↩, zentrieren mit ⌃⌘↖ |
| Zurück zur alten Größe | ⌃⌥⌫, oder ein angedocktes Fenster einfach herausziehen |
| Ohne Tastatur anordnen | Fenster an den Bildschirmrand ziehen, eine Vorschaufläche zeigt das Ziel |
| Mit mehreren Bildschirmen arbeiten | ⌃⌥⌘← und ⌃⌥⌘→ schicken das Fenster auf den vorherigen oder nächsten Bildschirm |
| Einen Bildschirm hochkant nutzen | Ein eigener Satz Kürzel, Drittel teilen dann von oben nach unten |
| Etwas Luft zwischen den Fenstern | Abstand wählbar: 0, 5, 10 oder 20 Punkt |
| Zwei Fenster gemeinsam nach vorn holen | Ein Klick auf eines der geteilten Fenster holt beide nach vorn, Minimieren gilt für beide |
| Wissen, auf welchem Space du bist | Namen für Spaces: der Name des aktuellen Space steht in der Menüleiste |
| Links im passenden Browser öffnen | Seam als Standardbrowser: Regeln nach Website oder Quell-App, Fn oder ⌥ beim Klick zeigt eine Auswahl (Taste wählbar) |
| Ein Video oder Bild über alle Monitore | Fenster „Hintergrund“: Video ohne Ton hinter den Schreibtisch-Symbolen oder Bild als macOS-Hintergrund, als Gesamtbild nach echter Monitorgröße oder auf jedem Bildschirm ganz |
| Sehen, wo du tippst | Hintergrund abdunkeln: alles außer dem aktiven Fenster tritt zurück, je Bildschirm einstellbar, Apps und Spaces lassen sich ausnehmen (ab Werk aus) |
| Zwischen Fenstern wechseln | ⌘Tab zeigt alle Fenster mit Bild, ⌘< die der vorderen App (ab Werk aus) |
| Fenster einer App im Dock sehen | Dock-Vorschau: Zeiger aufs Symbol, Fenster als Bilder, Klick holt es nach vorn (ab Werk aus) |
| Kürzel nachsehen | Kürzel-Blatt: ⌘ halten zeigt die Kürzel der vordersten App, nur zum Ansehen (ab Werk aus) |
| Mitteilungen woanders anzeigen | Neun Plätze für die Banner von macOS, mit Testmitteilung (ab Werk aus) |
| Mit Stream Deck steuern | Plugin: Regler „Naht“ und „Platz“, vier Profile für Stream Deck + und Neo (ab Werk aus) |
| Mehr freie Kürzel | Supertaste: Feststelltaste gehalten = ⇧⌃⌥⌘ (ab Werk aus) |
| Ohne Kürzel anordnen | Ein Klick auf das Seam-Symbol zeigt alle Anordnungen als Kacheln, ein Klick auf eine Kachel wirkt auf das vordere Fenster. Fährst du darüber, siehst du Name und Kürzel (nach deiner Tastaturbelegung). Quer und Hochkant passen sich dem Bildschirm an |

---

## Für wen

Für alle, die am Mac meistens mit zwei Fenstern nebeneinander arbeiten: Mail neben Kalender oder Text neben Recherche. Wer das Verhältnis zwischen den beiden oft ändert, spart sich mit Seam das Nachziehen des zweiten Fensters.

Seam läuft nur auf Macs mit Apple Silicon und macOS 27.

---

## Deine Daten bleiben auf deinem Mac

- Seam braucht eine Freigabe von macOS: ab 27.3 „Umgehen von Schutzfunktionen für System und Apps“, davor „Gerätesteuerung und Datenzugriff“. Von anderen Fenstern liest es nur Lage, Größe und Rolle, keine Fenstertitel und keine Inhalte. Dazu kommt, nur wenn du das Kürzel-Blatt einschaltest, die Menüleiste der vordersten App: nur Menüpunkte mit Kürzel samt Titel, nur im Arbeitsspeicher und nur, solange das Blatt zu sehen ist. Fürs Abdunkeln schaut es nur nach, welches Fenster vorn liegt, für die Space-Namen nur, welcher Space aktiv ist. Hast du einen eigenen Platz für Mitteilungen gewählt, liest Seam von den Bannern nur Lage und Größe, nie Absender oder Text. Hast du Apps vom Abdunkeln ausgenommen, vergleicht Seam die App-Kennung der Fenster mit dieser Liste. Titel und Bilder der Fenster sieht Seam nur, wenn du Umschalter oder Dock-Vorschau einschaltest. Dann braucht es die Freigabe „Bildschirmaufnahme“ und macht die Bilder nur im Moment von ⌘Tab oder dem Zeigen aufs Dock, nur im Arbeitsspeicher.
- Tastatureingaben liest Seam nicht mit. Die Supertaste läuft im getrennten Helfer SeamKeys, der die Tasten sieht, aber nichts speichert und nichts anderes kann. Es bekommt von macOS nur seine eigenen Kürzel gemeldet, die Maus beobachtet es nur passiv. Fürs Kürzel-Blatt sieht Seam nur, ob ⌘ allein gehalten wird, keine Buchstaben. Mit eingeschaltetem Stream Deck nimmt es nur feste Befehle des eigenen, signaturgeprüften Plugins an. Einzige Ausnahme: Beim Aufräumen der Layouts bewegt Seam selbst die Maus und drückt ⌃← / ⌃→, nur dafür und mit Abbruch, sobald du eingreifst.
- Gespeichert werden nur deine Einstellungen und, wenn du eins speicherst, dein Layout: welche App auf welchem Schreibtisch liegt und wie groß ihre Fenster sind, ohne Fenstertitel und ohne Zeiten. Welche Fenster ein Paar bilden, weiß Seam nur bis zum Beenden. Deine Space-Namen bleiben in Seams Einstellungen auf deinem Mac. Es gibt kein Konto, keine Analyse und keine Kennungen.
- Ist Seam dein Standardbrowser, gibt es jeden Link an einen Browser weiter, mehr nicht. Es lädt keine Seite, schreibt keine Adresse ins Protokoll und führt keinen Verlauf. Gespeichert sind nur deine Regeln, auf deinem Mac.
- Ins Netz geht Seam nur für Updates bei GitHub (die erlaubst du beim ersten Mal selbst) und, wenn du Hintergründe online aussuchst, zu Pixabay, Pexels oder Wikimedia Commons. Jedes Update ist signiert.

---

## So bekommst du Seam

1. Lade das neueste Release unter **[github.com/miwixyz/Seam/releases/latest](https://github.com/miwixyz/Seam/releases/latest)** herunter.
2. Öffne die ZIP-Datei per Doppelklick und zieh **Seam.app** in den Ordner *Programme*.
3. Starte Seam und gib es in den Systemeinstellungen unter *Datenschutz & Sicherheit → Umgehen von Schutzfunktionen für System und Apps* frei (bis macOS 27.2: „Gerätesteuerung und Datenzugriff“).

Seam aktualisiert sich danach selbst, wenn du es erlaubst. Voraussetzung ist ein Mac mit Apple Silicon und macOS 27.
