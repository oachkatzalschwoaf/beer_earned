# Veröffentlichen im Connect IQ Store

Anleitung für den kostenlosen Store-Release. Die Listing-Texte unten sind fertig zum
Einfügen, in neun Sprachen. Als reiner Text ohne Markdown liegen sie auch in
`store/descriptions/`. Im Store gepflegt werden derzeit nur Englisch und Deutsch.

## Vorher wissen

- **Developer Key sichern.** Jede spätere Version muss mit demselben Schlüssel signiert
  sein (`W:\Code\coding\ConnectIQDevKEy\developer_key`). Geht er verloren, gibt es kein
  Update mehr unter derselben App. Lege eine Kopie außerhalb des Rechners ab. Der Schlüssel
  gehört nicht ins Repo.
- **App-ID.** Sie steht in `manifest.xml` (`f1c3eaf0-…`) und ist ab dem ersten Upload
  dauerhaft die Identität im Store. Nicht mehr ändern.
- **FIT-Felder** (`beers`, `total_beers`, `lap_beers`, `drink`, IDs 0–3): nach dem Release
  nie umnummerieren und keinen anderen Typ geben, sonst passen alte Aktivitäten nicht mehr.
- **Review-Richtlinien.** Garmin lehnt Apps ab, die übermäßigen Alkoholkonsum fördern.
  Die Texte sind deshalb als Spaß formuliert und enthalten „Bitte verantwortungsvoll
  genießen". Diese Zeile drin lassen.

## Adressen

- Upload: <https://apps.garmin.com/en-US/developer/upload>
- Dashboard (eigene Apps, Updates): <https://apps.garmin.com/developer/dashboard>,
  oder auf apps.garmin.com oben rechts **Developer**
- Richtlinien: <https://developer.garmin.com/connect-iq/app-review-guidelines/> und für
  Bilder <https://developer.garmin.com/brand-guidelines/connect-iq/>

## 1. Optional: privat als Beta testen

Eine Beta kann nur dein Konto installieren. Damit lassen sich die Einstellungen in der
Connect-IQ-App und die Diagramme in Garmin Connect prüfen. Sideloadete `.prg`-Dateien können
beides nicht.

1. Eine per USB installierte `.prg` aus `GARMIN\Apps\` löschen, sonst ist das Feld doppelt
   auf der Uhr.
2. In `manifest.xml` die `id` vorübergehend auf die Beta-ID setzen:
   `d6b7b203-5652-4231-9b24-8026f0f21b43`
3. *Monkey C: Export Project* ausführen. Im Assistenten reicht **Finish**. Das erzeugt eine
   `.iq`-Datei.
4. Auf der Upload-Seite die `.iq` wählen und auf derselben ersten Seite **Beta App**
   anhaken.
5. Mit demselben Garmin-Konto über die Connect-IQ-App auf die Uhr installieren. Eine
   Aktivität aufzeichnen und speichern, dann in Garmin Connect prüfen: das Diagramm „Beers
   Earned", Summe und Getränk in der Zusammenfassung und die Biere pro Runde.
6. Danach die `id` in `manifest.xml` wieder auf `f1c3eaf0-6044-4f43-9e94-b4e38eb170b0`
   zurücksetzen.

Eine Beta lässt sich nicht in eine normale App umwandeln. Sie bleibt eine eigene App mit
eigener ID und kann im Dashboard gelöscht werden.

## 2. Release

1. `.iq` mit der richtigen App-ID (`f1c3eaf0-…`) exportieren: in VS Code *Monkey C: Export
   Project*, oder über die Kommandozeile
   `monkeyc -e -r -f monkey.jungle -o bin/BeersEarned.iq -y <developer_key>`.
2. Auf der Upload-Seite die `.iq` hochladen, **ohne** Beta-Haken. Beim ersten Mal das
   Developer Agreement akzeptieren. Garmin prüft das Paket; die Geräteliste kommt aus dem
   Manifest.
3. Danach öffnet sich der Editor für die App-Details:
   - **Titel, Beschreibung, Neuigkeiten** je Sprache mit den Texten unten
   - **Icon:** `store/store_icon_500.png`
   - **Screenshots:** höchstens 5, also `store/screenshots/1_…` bis `5_…`
   - **Cover Image & Icons**, optional: Hero-Bild `store/hero_1440x720.png`. Unter **Yes**
     die On-Device-Icons: `store/ondevice_icon_amoled_128.png` für Farbgeräte wie epix und
     Venu, `store/ondevice_icon_mip_128.png` für 64-Farben-Geräte wie fēnix. Das MIP-Icon
     muss eine indizierte PNG sein. Haben beide Icons dieselbe Größe und Pixeltiefe, lehnt
     Garmin das zweite ab („existing app icon … pixel size“).
   - **Activity Types:** die Sportarten, zu denen das Feld passt, z. B. Laufen, Radfahren,
     Wandern
   - **Preis:** kostenlos, also nicht als zahlungspflichtig markieren
4. Absenden. Neben „Verified" zeigt die Upload-Seite beim ersten Upload eventuell
   „Signature check failed". Das ist ein bekannter Store-Fehler (CIQQA-4716) und blockiert
   nicht. Die App steht dann auf *pending*: Du kannst sie schon selbst laden, öffentlich
   ist sie noch nicht. Garmin prüft sie laut SDK-Doku meist innerhalb von 72 Stunden. Das
   Ergebnis kommt per E-Mail, bei Ablehnung mit Begründung.

Für Updates: dieselbe App-ID, derselbe Schlüssel. Neue `.iq` exportieren und im Dashboard
bei der App als neue Version hochladen; die Versionsnummer (z. B. 1.1.0) fragt das
Upload-Formular ab. Für eine neue Sprache im Listing-Editor die Sprache hinzufügen und
Titel, Beschreibung und Neuigkeiten aus dem passenden Abschnitt unten einfügen.

## Listing-Texte

### English

**Title:** Beers Earned

**Description:**

> Turn your workout into beers! Beers Earned converts the calories you burn into beers and
> shows a glass filling up toward your next one, with foam and rising bubbles. Every whole
> beer earned gets a "Cheers!" pop-up.
>
> • Nine drinks, each with its own look: beer in a mug or bottle, Pilsner, wheat beer,
>   alcohol-free wheat beer, stout, cola, Spezi or herbal soda
> • Fits any data screen layout, from 1 to 8 fields, on round and rectangular screens
> • A tally beside the glass: a small glass for every drink earned, wherever the screen
>   has room
> • Automatic, black or white background
> • Optional vibration and tone for each beer
> • Each drink counts with its preset, or set your own kcal for all drinks, on the watch
>   with a number pad
> • Count with one decimal, in whole drinks or rounded
> • Saved with your activity: Garmin Connect shows a beers chart, the total and your drink
>   in the summary, and beers per lap
> • Give the drink your own name for Garmin Connect, if you like
> • Settings in the Connect IQ app or right on the watch
>
> Presets per drink:
> • Beer 0.5 l: 210 kcal
> • Pilsner 0.33 l: 140 kcal
> • Wheat beer 0.5 l: 215 kcal
> • Alcohol-free wheat beer 0.5 l: 160 kcal
> • Stout 0.33 l: 115 kcal
> • Cola 0.33 l: 139 kcal
> • Spezi 0.5 l: 200 kcal
> • Herbal soda 0.33 l: 109 kcal
>
> A free continuation of the idea behind the discontinued "Beers Earned Plus".
> Just for fun: calorie values are estimates. Please drink responsibly.

**What's new (1.6.0):** New: a drink tally. Every drink earned shows as a small glass beside the big one, wherever the data screen has room; tight spots get dots, and after 10 (5 on the Forerunner 255) a "+" follows. On by default; switch it off with "Drink tally" in the settings.

### Deutsch

**Titel:** Beers Earned

**Beschreibung:**

> Mach aus deinem Training Bier! Beers Earned rechnet die verbrannten Kalorien in Biere um
> und zeigt ein Glas, das sich bis zum nächsten Bier füllt, mit Schaumkrone und
> aufsteigenden Bläschen. Für jedes volle Bier gibt es ein „Prost!"-Pop-up.
>
> • Neun Getränke mit eigenem Aussehen: Bier im Krug oder aus der Flasche, Pils, Weizen,
>   Weizen alkoholfrei, Stout, Cola, Spezi oder Kräuterlimo
> • Passt in jedes Datenseiten-Layout, von 1 bis 8 Feldern, auf runden und eckigen Displays
> • Strichliste neben dem Glas: ein kleines Glas für jedes verdiente Getränk, wo Platz
>   ist
> • Hintergrund automatisch, schwarz oder weiß
> • Auf Wunsch Vibration und Ton bei jedem Bier
> • Jedes Getränk zählt mit seiner Vorgabe, oder du stellst eigene kcal für alle Getränke
>   ein, auf der Uhr über ein Tastenfeld
> • Zählweise mit einer Nachkommastelle, in ganzen Getränken oder gerundet
> • Wird mit der Aktivität gespeichert: Garmin Connect zeigt ein Bier-Diagramm, Summe und
>   Getränk in der Zusammenfassung und die Biere pro Runde
> • Auf Wunsch eine eigene Bezeichnung für das Getränk in Garmin Connect
> • Einstellungen in der Connect-IQ-App oder direkt auf der Uhr
>
> Vorgaben je Getränk:
> • Bier 0,5 l: 210 kcal
> • Pils 0,33 l: 140 kcal
> • Weizen 0,5 l: 215 kcal
> • Weizen alkoholfrei 0,5 l: 160 kcal
> • Stout 0,33 l: 115 kcal
> • Cola 0,33 l: 139 kcal
> • Spezi 0,5 l: 200 kcal
> • Kräuterlimo 0,33 l: 109 kcal
>
> Kostenlose Fortsetzung der Idee hinter dem eingestellten „Beers Earned Plus".
> Nur zum Spaß: Kalorienwerte sind Schätzungen. Bitte verantwortungsvoll genießen.

**Neuigkeiten (1.6.0):** Neu: die Strichliste. Jedes verdiente Getränk erscheint als kleines Glas neben dem großen, wo die Datenseite Platz hat; wo es eng ist, als Punkt, und nach 10 (auf der Forerunner 255 nach 5) folgt ein „+“. Standardmäßig an; abschalten mit „Strichliste“ in den Einstellungen.

### Français

**Titre :** Beers Earned

**Description :**

> Transforme ton entraînement en bières ! Beers Earned convertit les calories brûlées en
> bières et affiche un verre qui se remplit jusqu'à la prochaine, avec mousse et bulles qui
> montent. Chaque bière entière gagnée déclenche un pop-up « Santé ! ».
>
> • Neuf boissons, chacune avec son style : bière en chope ou en bouteille, pils, blanche,
>   blanche sans alcool, stout, cola, Spezi ou soda aux herbes
> • S'adapte à toutes les pages de données, de 1 à 8 champs, sur écrans ronds et
>   rectangulaires
> • Un pointage à côté du verre : un petit verre pour chaque boisson gagnée, là où
>   l'écran a de la place
> • Fond automatique, noir ou blanc
> • Vibration et son en option pour chaque bière
> • Chaque boisson compte avec sa valeur par défaut, ou règle tes propres kcal pour toutes
>   les boissons, sur la montre avec un pavé numérique
> • Compte avec une décimale, en boissons entières ou arrondi
> • Enregistré avec ton activité : Garmin Connect affiche un graphique des bières, le
>   total et ta boisson dans le résumé et les bières par circuit
> • Donne si tu veux ton propre nom à la boisson dans Garmin Connect
> • Réglages dans l'application Connect IQ ou directement sur la montre
>
> Valeurs par défaut : bière 0,5 l 210 kcal, pils 0,33 l 140 kcal, blanche 0,5 l 215 kcal,
> blanche sans alcool 0,5 l 160 kcal, stout 0,33 l 115 kcal, cola 0,33 l 139 kcal,
> Spezi 0,5 l 200 kcal, soda aux herbes 0,33 l 109 kcal.
>
> Suite gratuite de l'idée du « Beers Earned Plus », qui n'est plus disponible.
> Juste pour le plaisir : les calories sont des estimations. À consommer avec modération.

**Nouveautés (1.6.0) :** Nouveau : le pointage. Chaque boisson gagnée s'affiche en petit verre à côté du grand, là où la page de données a de la place ; quand c'est serré, en point, et après 10 vient un « + ». Activé par défaut ; à désactiver avec « Boissons gagnées » dans les réglages.

### Español

**Título:** Beers Earned

**Descripción:**

> ¡Convierte tu entrenamiento en cervezas! Beers Earned convierte las calorías que quemas
> en cervezas y muestra un vaso que se llena hasta la siguiente, con espuma y burbujas que
> suben. Cada cerveza entera ganada trae un aviso de «¡Salud!».
>
> • Nueve bebidas, cada una con su aspecto: cerveza en jarra o en botella, pilsner, trigo,
>   trigo sin alcohol, stout, cola, Spezi o refresco de hierbas
> • Se adapta a cualquier pantalla de datos, de 1 a 8 campos, en pantallas redondas y
>   rectangulares
> • Un recuento junto al vaso: un vasito por cada bebida ganada, donde la pantalla tenga
>   sitio
> • Fondo automático, negro o blanco
> • Vibración y tono opcionales con cada cerveza
> • Cada bebida cuenta con su valor predefinido, o ajusta tus propias kcal para todas las
>   bebidas, en el reloj con un teclado numérico
> • Cuenta con un decimal, en bebidas enteras o redondeadas
> • Se guarda con tu actividad: Garmin Connect muestra un gráfico de cervezas, el total y
>   tu bebida en el resumen y las cervezas por vuelta
> • Si quieres, da a la bebida tu propio nombre en Garmin Connect
> • Ajustes en la app Connect IQ o directamente en el reloj
>
> Valores predefinidos: cerveza 0,5 l 210 kcal, pilsner 0,33 l 140 kcal, trigo 0,5 l
> 215 kcal, trigo sin alcohol 0,5 l 160 kcal, stout 0,33 l 115 kcal, cola 0,33 l 139 kcal,
> Spezi 0,5 l 200 kcal, refresco de hierbas 0,33 l 109 kcal.
>
> Continuación gratuita de la idea del ya retirado «Beers Earned Plus».
> Solo por diversión: las calorías son estimaciones. Bebe con moderación.

**Novedades (1.6.0):** Novedad: el recuento. Cada bebida ganada aparece como un vasito junto al grande, donde la pantalla de datos tenga sitio; si hay poco espacio, como un punto, y después de 10 sigue un «+». Activado por defecto; se desactiva con «Bebidas ganadas» en los ajustes.

### Italiano

**Titolo:** Beers Earned

**Descrizione:**

> Trasforma il tuo allenamento in birre! Beers Earned converte le calorie bruciate in birre
> e mostra un bicchiere che si riempie fino alla prossima, con schiuma e bollicine che
> salgono. Ogni birra intera guadagnata fa comparire un pop-up «Cin cin!».
>
> • Nove bevande, ognuna con il suo aspetto: birra in boccale o in bottiglia, pils, weizen,
>   weizen analcolica, stout, cola, Spezi o bibita alle erbe
> • Si adatta a ogni pagina dati, da 1 a 8 campi, su schermi rotondi e rettangolari
> • Un conteggio accanto al bicchiere: un bicchierino per ogni bevanda guadagnata, dove
>   lo schermo ha spazio
> • Sfondo automatico, nero o bianco
> • Vibrazione e tono opzionali per ogni birra
> • Ogni bevanda conta con il suo valore predefinito, oppure imposta le tue kcal per tutte
>   le bevande, sull'orologio con un tastierino
> • Conta con un decimale, in bevande intere o arrotondate
> • Salvato con l'attività: Garmin Connect mostra un grafico delle birre, il totale e la
>   tua bevanda nel riepilogo e le birre per giro
> • Se vuoi, dai alla bevanda un nome tuo in Garmin Connect
> • Impostazioni nell'app Connect IQ o direttamente sull'orologio
>
> Valori predefiniti: birra 0,5 l 210 kcal, pils 0,33 l 140 kcal, weizen 0,5 l 215 kcal,
> weizen analcolica 0,5 l 160 kcal, stout 0,33 l 115 kcal, cola 0,33 l 139 kcal,
> Spezi 0,5 l 200 kcal, bibita alle erbe 0,33 l 109 kcal.
>
> Continuazione gratuita dell'idea alla base di «Beers Earned Plus», non più disponibile.
> Solo per divertimento: le calorie sono stime. Bevi responsabilmente.

**Novità (1.6.0):** Novità: il conteggio. Ogni bevanda guadagnata appare come un bicchierino accanto a quello grande, dove la pagina dati ha spazio; se lo spazio è poco, come un punto, e dopo 10 segue un «+». Attivo di default; si disattiva con «Bevande guadagnate» nelle impostazioni.

### Nederlands

**Titel:** Beers Earned

**Beschrijving:**

> Maak van je training bier! Beers Earned rekent de verbrande calorieën om in bier en toont
> een glas dat volloopt tot het volgende, met schuimkraag en opstijgende belletjes. Elk vol
> bier dat je verdient levert een "Proost!"-pop-up op.
>
> • Negen drankjes met elk een eigen uiterlijk: bier uit een pul of een flesje, pils,
>   weizen, weizen alcoholvrij, stout, cola, Spezi of kruidenfris
> • Past in elke datapagina, van 1 tot 8 velden, op ronde en rechthoekige schermen
> • Een turflijst naast het glas: een klein glas voor elk verdiend drankje, waar het
>   scherm ruimte heeft
> • Achtergrond automatisch, zwart of wit
> • Optioneel trillen en een toon bij elk bier
> • Elk drankje telt met zijn standaardwaarde, of stel je eigen kcal in voor alle
>   drankjes, op het horloge met een cijferblok
> • Tel met één decimaal, in hele drankjes of afgerond
> • Opgeslagen bij je activiteit: Garmin Connect toont een biergrafiek, het totaal en je
>   drankje in de samenvatting en de bieren per ronde
> • Geef het drankje desgewenst een eigen naam in Garmin Connect
> • Instellingen in de Connect IQ-app of direct op het horloge
>
> Standaardwaarden: bier 0,5 l 210 kcal, pils 0,33 l 140 kcal, weizen 0,5 l 215 kcal,
> weizen alcoholvrij 0,5 l 160 kcal, stout 0,33 l 115 kcal, cola 0,33 l 139 kcal,
> Spezi 0,5 l 200 kcal, kruidenfris 0,33 l 109 kcal.
>
> Gratis voortzetting van het idee achter het niet meer beschikbare "Beers Earned Plus".
> Alleen voor de lol: calorieën zijn schattingen. Geniet, maar drink met mate.

**Nieuw (1.6.0):** Nieuw: de turflijst. Elk verdiend drankje verschijnt als een klein glas naast het grote, waar het gegevensscherm ruimte heeft; waar het krap is als een stip, en na 10 volgt een "+". Standaard aan; uit te zetten met "Turflijst" in de instellingen.

### Čeština

**Název:** Beers Earned

**Popis:**

> Proměň svůj trénink v pivo! Beers Earned převádí spálené kalorie na piva a ukazuje
> sklenici, která se plní k dalšímu pivu, s pěnou a stoupajícími bublinkami. Za každé celé
> vydělané pivo vyskočí okno „Na zdraví!“.
>
> • Devět nápojů, každý s vlastním vzhledem: pivo v korbelu nebo z láhve, pils, pšeničné,
>   pšeničné nealko, stout, cola, Spezi nebo bylinná limonáda
> • Hodí se do každého rozvržení datové obrazovky, od 1 do 8 polí, na kulatých
>   i obdélníkových displejích
> • Čárky vedle sklenice: malá sklenička za každý získaný nápoj, kde je na displeji
>   místo
> • Pozadí automatické, černé nebo bílé
> • Volitelně vibrace a tón za každé pivo
> • Každý nápoj se počítá se svou výchozí hodnotou, nebo si nastavte vlastní kcal pro
>   všechny nápoje, v hodinkách na číselné klávesnici
> • Počítání s jedním desetinným místem, v celých nápojích nebo zaokrouhleně
> • Ukládá se s aktivitou: Garmin Connect zobrazí graf piv, součet a váš nápoj v přehledu
>   a piva za okruh
> • Volitelně vlastní název nápoje v Garmin Connect
> • Nastavení v aplikaci Connect IQ nebo přímo v hodinkách
>
> Výchozí hodnoty: pivo 0,5 l 210 kcal, pils 0,33 l 140 kcal, pšeničné 0,5 l 215 kcal,
> pšeničné nealko 0,5 l 160 kcal, stout 0,33 l 115 kcal, cola 0,33 l 139 kcal,
> Spezi 0,5 l 200 kcal, bylinná limonáda 0,33 l 109 kcal.
>
> Bezplatné pokračování nápadu, na kterém stála již nedostupná aplikace „Beers Earned Plus“.
> Jen pro zábavu: hodnoty kalorií jsou odhady. Pijte zodpovědně.

**Novinky (1.6.0):** Novinka: čárky. Každý získaný nápoj se ukáže jako malá sklenička vedle velké, kde má datová obrazovka místo; kde je těsno, jako tečka, a po 10 následuje „+“. Ve výchozím stavu zapnuto; vypnete to položkou „Získané nápoje“ v nastavení.

### Polski

**Tytuł:** Beers Earned

**Opis:**

> Zamień trening na piwo! Beers Earned przelicza spalone kalorie na piwa i pokazuje
> szklankę, która napełnia się do następnego piwa, z pianą i unoszącymi się bąbelkami. Za
> każde pełne zarobione piwo pojawia się okienko „Na zdrowie!”.
>
> • Dziewięć napojów, każdy z własnym wyglądem: piwo w kuflu lub z butelki, pils,
>   pszeniczne, pszeniczne bezalkoholowe, stout, cola, Spezi lub napój ziołowy
> • Pasuje do każdego układu ekranu danych, od 1 do 8 pól, na okrągłych i prostokątnych
>   ekranach
> • Licznik obok szklanki: mała szklanka za każdy zdobyty napój, gdzie na ekranie jest
>   miejsce
> • Tło automatyczne, czarne lub białe
> • Opcjonalnie wibracja i dźwięk przy każdym piwie
> • Każdy napój liczy się ze swoją wartością domyślną albo ustaw własne kcal dla
>   wszystkich napojów, na zegarku na klawiaturze numerycznej
> • Liczenie z jednym miejscem po przecinku, w całych napojach lub z zaokrągleniem
> • Zapisywane z aktywnością: Garmin Connect pokazuje wykres piw, sumę i twój napój w
>   podsumowaniu oraz piwa na okrążenie
> • Opcjonalnie własna nazwa napoju w Garmin Connect
> • Ustawienia w aplikacji Connect IQ lub bezpośrednio na zegarku
>
> Wartości domyślne: piwo 0,5 l 210 kcal, pils 0,33 l 140 kcal, pszeniczne 0,5 l 215 kcal,
> pszeniczne bezalkoholowe 0,5 l 160 kcal, stout 0,33 l 115 kcal, cola 0,33 l 139 kcal,
> Spezi 0,5 l 200 kcal, napój ziołowy 0,33 l 109 kcal.
>
> Darmowa kontynuacja pomysłu wycofanej aplikacji „Beers Earned Plus”.
> Tylko dla zabawy: wartości kalorii są szacunkowe. Pij odpowiedzialnie.

**Nowości (1.6.0):** Nowość: licznik. Każdy zdobyty napój pojawia się jako mała szklanka obok dużej, gdzie na ekranie danych jest miejsce; gdy jest ciasno, jako kropka, a po 10 pojawia się „+”. Domyślnie włączone; wyłączysz to opcją „Zdobyte napoje” w ustawieniach.

### Português

**Título:** Beers Earned

**Descrição:**

> Transforme seu treino em cerveja! O Beers Earned converte as calorias queimadas em
> cervejas e mostra um copo que se enche até a próxima, com espuma e bolhas subindo. Cada
> cerveja inteira conquistada traz um pop-up de "Saúde!".
>
> • Nove bebidas, cada uma com seu visual: cerveja na caneca ou na garrafa, pilsen, trigo,
>   trigo sem álcool, stout, cola, Spezi ou refrigerante de ervas
> • Cabe em qualquer layout de tela de dados, de 1 a 8 campos, em telas redondas e
>   retangulares
> • Uma contagem ao lado do copo: um copinho por cada bebida ganha, onde a tela tiver
>   espaço
> • Fundo automático, preto ou branco
> • Vibração e som opcionais a cada cerveja
> • Cada bebida conta com seu valor padrão, ou defina suas próprias kcal para todas as
>   bebidas, no relógio com um teclado numérico
> • Conte com uma casa decimal, em bebidas inteiras ou arredondadas
> • Salvo com a atividade: o Garmin Connect mostra um gráfico de cervejas, o total e sua
>   bebida no resumo e as cervejas por volta
> • Se quiser, dê à bebida um nome próprio no Garmin Connect
> • Configurações no app Connect IQ ou direto no relógio
>
> Valores padrão: cerveja 0,5 l 210 kcal, pilsen 0,33 l 140 kcal, trigo 0,5 l 215 kcal,
> trigo sem álcool 0,5 l 160 kcal, stout 0,33 l 115 kcal, cola 0,33 l 139 kcal,
> Spezi 0,5 l 200 kcal, refrigerante de ervas 0,33 l 109 kcal.
>
> Continuação gratuita da ideia por trás do descontinuado "Beers Earned Plus".
> Só por diversão: as calorias são estimativas. Beba com moderação.

**Novidades (1.6.0):** Novidade: a contagem. Cada bebida ganha aparece como um copinho ao lado do grande, onde a tela de dados tiver espaço; onde estiver apertado, como um ponto, e depois de 10 vem um "+". Ativado por padrão; desative com "Bebidas ganhas" nas configurações.

## Store-Material

Die Maße folgen Garmins Brand Guidelines.

| Datei | Inhalt |
|---|---|
| `store/store_icon_500.png` | Store-Icon 500×500, sRGB, opaker Hintergrund, über 10 px Rand. Quelle: `store/store_icon.svg` |
| `store/hero_1440x720.png` | Hero- bzw. Cover-Bild 1440×720, ohne Text, gilt also für alle Sprachen |
| `store/ondevice_icon_amoled_128.png` | On-Device-Store-Icon 128×128 für Farbdisplays |
| `store/ondevice_icon_mip_128.png` | dasselbe auf die 64-Farben-Palette der MIP-Displays reduziert, als indizierte PNG |
| `store/screenshots/` | Simulator-Screenshots: `1_` bis `5_` für den Store (fēnix 8 47 mm): Getränke, Strichliste, drei Felder, Spezi, Pop-up. Reserve: drei Felder auf der fēnix 8 Solar 51 mm, alle Getränke und die Strichliste im Edge-1040-Rahmen |
