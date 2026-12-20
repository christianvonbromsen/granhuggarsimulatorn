# Granhuggarsimulatorn

Fäll granar i en snöig 3D-skog, lasta släden och sälj på julgransmarknaden. I staden får du dubbelt betalt, men håll ett öga på Surnissen medan du fyller släden.

## Starta spelet

Öppna [index.html](index.html) lokalt i en webbläsare med WebGL och välj **Börja hugga** eller **Fortsätt hugga**. Du behöver internet för att hämta Three.js från cdnjs.

## Från första hugget till första försäljningen

1. Gå nära en gran. Vänsterklicka eller tryck på **Hugg** flera gånger tills granen faller.
2. Vänta tills granen ligger still. Fortsätt hugga för att kvista den.
3. När **Kvistad!** visas, hugg en gång till för att lasta. Den första släden rymmer tre granar.
4. Gå till julgransmarknaden eller ta bilen till marknaden i staden. Hela lasset säljs automatiskt när du kommer nära.
5. Gå fram till dörren på butiksstugan för att köpa uppgraderingar.

| Träd | Vid skogen | I staden |
| --- | ---: | ---: |
| Gran | 40 kr | 80 kr |
| Storgran | 120 kr | 240 kr |
| Drömgran | 400 kr | 800 kr |

**Tips för första lasset**
Tre vanliga granar ger 120 kr vid skogen. Det räcker till en släde med sex platser. I staden ger samma lass 240 kr, vilket räcker till järnyxan för 150 kr.

## Skogen och butiken

Du börjar i Hemmaskogen. Lås upp Granbacken för 500 kr och därefter Djupa skogen för 2 500 kr. Drömgranar växer i båda de nya områdena och är vanligast i Djupa skogen.

I butiken kan du också köpa starkare yxor, snabbare kängor, större slädar och snabbare återväxt. Den största släden rymmer 25 granar. När du har lastat en gran börjar en ny växa på samma plats efter en kort stund.

## Surnissen och natten

Surnissens nedräkning börjar på tre minuter och pausas på natten. Han dyker bara upp när du är i skogen. Under ett besök på upp till fem sekunder kan han stjäla träd direkt från skogen eller ta upp till två granar åt gången från släden. Lasten är skyddad medan du sitter i bilen.

Träffa honom tre gånger med yxan för att skrämma bort honom. Du får 100 kr i grundbelöning, 200 kr om du låst upp Granbacken och 300 kr om du låst upp Djupa skogen. Varje gran i hans säck ger ytterligare 40 kr.

Dagen varar ungefär fem minuter och natten två. Mellan kl. 21.00 och 06.00 kan du gå till dörren på ditt hus för att sova till 06.30.

## Kontroller

| Dator | Funktion |
| --- | --- |
| W, A, S, D | Gå eller kör |
| Dra med musen eller använd piltangenterna | Vrid och luta kameran |
| Mushjul | Zooma i tredjepersonsvy |
| Vänsterklick, mellanslag eller J | Hugg, kvista, lasta eller tuta i bilen |
| E | Kliv i eller ur bilen. Stanna först när du ska kliva ur |
| V | Växla mellan första- och tredjepersonsvy |
| Esc eller E | Stäng butiken |
| M | Slå av eller på ljudet |

På **mobil och surfplatta** styr du med spaken till vänster. Dra på skärmen för att vrida kameran och använd **Hugg**, **Bil** och **Vy** till höger. Ljudknappen sitter uppe till höger.

## Spara och börja om

Spelet sparar automatiskt pengar, uppgraderingar, upplåsta områden, statistik, dag och klockslag i webbläsarens `localStorage`, bland annat när du säljer eller handlar.

**Sälj lasset innan du stänger eller laddar om sidan.** Lasten, fällda träd på marken och din position följer inte med i den vanliga sparningen.

Sparningen är lokal för webbläsaren och synkas inte mellan enheter. Om du rensar webbplatsens data försvinner sparningen. För att börja om i spelet väljer du **Börja om från början** i butiken och bekräftar inom fyra sekunder.

## Teknik

All HTML, CSS och spelkod finns i [index.html](index.html). Inget byggsteg behövs. Spelet använder [Three.js](https://threejs.org/) r128 för 3D-grafiken och Web Audio API för ljudet. Modeller och ljudeffekter skapas i koden.
