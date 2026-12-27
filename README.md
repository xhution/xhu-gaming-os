# xhu gaming OS

Ett gaming-OS byggt på [Bazzite](https://bazzite.gg).

## Live-ISO
Under **Actions → Bygg xhu live-ISO** finns färdiga ISO-filer att ladda ner (en för AMD/Intel och en för Nvidia).
Skriv ISO:n till ett USB-minne med t.ex. [Fedora Media Writer](https://fedoraproject.org/workstation/download) eller Ventoy,
starta datorn från USB-minnet och välj **Installera xhu gaming OS**.

> **Nvidia-versionen** använder Nvidias öppna drivrutin. Den krävs för RTX 50-serien och fungerar med GTX 16-serien, RTX 20-serien och nyare. Äldre kort (GTX 10-serien och tidigare) stöds inte av den.

## Snabb nedladdning (Cloudflare R2)

GitHub skickar stora filer långsamt. När R2 är inställt laddar varje ISO-bygge upp ISO:n till Cloudflare,
och du får en vanlig, snabb direktlänk. Det är gratis upp till 10 GB. Båda ISO:erna kostar några kronor i månaden.

1. Skapa ett konto på [dash.cloudflare.com](https://dash.cloudflare.com/sign-up). R2 kräver ett betalkort för att aktiveras, även när du håller dig inom det gratis utrymmet.
2. **R2 Object Storage → Create bucket**, namn `xhu-gaming-os` → Create.
3. I bucketen: **Settings → Public access → R2.dev subdomain → Allow**. Kopiera adressen, `https://pub-….r2.dev`.
4. **R2 → Manage API tokens → Create API token**. Välj behörigheten **Object Read & Write**, och bara bucketen `xhu-gaming-os`. Kopiera **Access Key ID** och **Secret Access Key** (de visas bara en gång), plus **Account ID** från R2-översikten.
5. På GitHub: **Settings → Secrets and variables → Actions**
   - *Secrets:* `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`
   - *Variables:* `R2_PUBLIC_URL` = adressen från steg 3
6. **Actions → Bygg xhu live-ISO → Run workflow.** När bygget är klart står länkarna överst i körningen:
   - `…r2.dev/xhu-gaming-os-nvidia-live-amd64.iso` (Nvidia)
   - `…r2.dev/xhu-gaming-os-live-amd64.iso` (AMD/Intel)

Klistra aldrig in nycklarna i en chatt eller i koden. De ska bara ligga under GitHubs Secrets.

## Secure Boot
Med Secure Boot på läggs en nyckel till under installationen. Vid nästa start visas en blå skärm:
välj **Enroll MOK → Continue → Yes** och skriv lösenordet `universalblue`.

## Kom igång
1. Skapa repot `xhu-gaming-os` på GitHub och ladda upp alla filer.
2. Gå till fliken **Actions** och vänta tills bygget är klart (grön bock).
3. Gå till din profil → **Packages** → `xhu-gaming-os` → **Package settings** → gör paketet **Public**.
4. Installera vanliga Bazzite på datorn och kör sedan:

   AMD/Intel:
   ```
   sudo bootc switch ghcr.io/xhution/xhu-gaming-os:latest
   ```
   Nvidia:
   ```
   sudo bootc switch ghcr.io/xhution/xhu-gaming-os-nvidia:latest
   ```
5. Starta om. Klart!

## Utseende
- Bakgrund: `system_files/usr/share/wallpapers/xhu-gaming/` (sätts automatiskt första gången du loggar in)
- Uppstartsskärm: `system_files/usr/share/plymouth/themes/xhu/`
- Loggan i systeminfo: `system_files/usr/share/pixmaps/xhu-gaming-os.png`

Byta logga? Ersätt PNG-filerna med nya i samma storlek.

## Lokal AI
Första gången du loggar in öppnas guiden **xhu AI – installation** (finns även i menyn).
Du får då Ollama + en färdig AI-chatt (**xhu AI**, http://localhost:3000), anpassad efter ditt grafikkort (Nvidia, AMD eller processor).

- Installera senare: `ujust xhu-ai`
- Claude Code mot lokala AI:n: `ujust xhu-claude-code`, starta med `claude-local`
- Ta bort: `ujust xhu-ai-remove`
- Ollama i terminalen: `xhu-ollama list`
- API för t.ex. OpenCode: `http://127.0.0.1:11434`

## Spelläge: AI-paus, inspelning och streaming
- **Spelvakten** känner av när ett spel startar (Steam, Lutris, Heroic). Då pausas den lokala AI:n och inspelning eller streaming startar automatiskt om du valt det. När spelet stängs stoppas inspelningen.
- **Inspelning & streaming** (menyn, skrivbordet eller `ujust xhu-capture`): välj Inget / Spela in / Streama, mapp, plattform (Twitch, YouTube, Kick, egen RTMP), codec (H.264/HEVC/AV1), upplösning och bilder per sekund.
- **Starta AI / Stäng av AI** finns som knappar på skrivbordet (`ujust xhu-ai-start`, `ujust xhu-ai-stop`).
- Logg: `ujust xhu-gamewatch-log`

## xhu Tema och ljud

**xhu Tema** byter färg på hela systemet: lime, röd, cyan, lila eller orange, plus ett lime-tema med rutnät. Färgen gäller menyer, fönster, bakgrund, låsskärm och terminal.

xhu-ljuden hör till samma tema: inloggning, notiser, inspelning start och stopp, markerat klipp och PT-påminnelser. De slås av i samma fönster.

## xhu Mobil

Slå på **xhu Mobil** i xhu Portal → Spelläge och öppna *xhu Mobil* i menyn. Skanna QR-koden med mobilen (samma wifi). Där har du:
- status och reglage
- snabbknappar: markera klipp, Gaming Mode, AI av och på, CS2-server, PT-pass, lås datorn
- dina klipp och montage, som går att ladda ner direkt till mobilen
- chatt med xhu AI

Länken innehåller en hemlig kod, och *Ny kod* gör gamla länkar ogiltiga. Lägg sidan på mobilens hemskärm, så fungerar den som en app.

## Hemsida

Hemsidan ligger i `docs/`. Den publiceras med GitHub Pages: **Settings → Pages → Deploy from a branch → main / docs**. Adressen blir https://xhution.github.io/xhu-gaming-os/

## xhu Gaming Mode

**xhu Gaming Mode** i menyn öppnar Steam i konsolläge (Big Picture) i helskärm. Där styr du allt med handkontrollen, och när du stänger Big Picture är du tillbaka på skrivbordet.

I **xhu Portal → Spelläge** finns två reglage:
- **Starta i Gaming Mode** öppnar konsolläget direkt när du loggar in.
- **Logga in automatiskt** gör att datorn startar rakt in utan lösenord. Då kommer vem som helst vid datorn in.

## xhu Spelprofiler

Här väljer du ett Steam-spel och ställer in det med snabbval (*Max FPS*, *Balanserat*, *Tyst och svalt*, *Låg upplösning + FSR*) eller med egna val:
- GameMode
- FPS-visning (MangoHud)
- FPS-gräns
- Nvidia DLSS/Reflex (NVAPI)
- Gamescope med FSR-uppskalning
- CS2 med obegränsad FPS
- egna startargument

Profilen sparas som startalternativ i Steam. Steam stängs automatiskt först, och en säkerhetskopia av `localconfig.vdf` sparas.

**FPS-mätning:** bocka i *Mät FPS i 60 sekunder* och spela en minut. Byt sedan profil och mät igen. Fliken *FPS-mätningar* visar snitt-FPS, 1 % low och skillnaden mot förra mätningen.

## CS2-server

**CS2-server** i menyn startar en egen Counter-Strike 2-server i en behållare (`joedwards32/cs2`). Du väljer:
- läge: Competitive, Wingman, Casual, Deathmatch eller Övning
- karta, lösenord och antal spelare
- bottar

Fönstret visar raden som kompisarna klistrar in i CS2-konsolen.

- **LAN** fungerar utan token.
- **Över internet** krävs en token för app-ID 730 från [steamcommunity.com/dev/managegameservers](https://steamcommunity.com/dev/managegameservers), och port 27015 (TCP+UDP) måste öppnas i routern.

Första starten laddar ner ungefär 40–60 GB. Knappen *Öppna brandväggen* öppnar portarna i datorn.

**Plugins:** lägena *AIM (Embrace AIM Loadouts)*, *Duels 1v1 (CS2Duels)* och *Retake* använder CounterStrikeSharp-plugins.
1. Starta servern en gång.
2. Klicka *Installera plugin-stöd*. Då hämtas Metamod och CounterStrikeSharp, och Metamod slås på igen automatiskt efter varje CS2-uppdatering.
3. Klicka *Lägg till plugin …* och välj pluginets `.zip` eller mapp.

Workshop-kartor, till exempel aim_ak-colt, anger du med ID i fältet *Workshop-karta*.

## xhu Coach (CS2)

Efter varje CS2-match analyserar xhu Coach din statistik runda för runda och ger dig tre konkreta saker att jobba på till nästa match. Du får en notis när analysen är klar. Öppna **xhu Coach** i menyn för att se rapporten.

- K/D, ADR och headshot-procent jämförs med ditt snitt.
- En rundgraf visar vunna och förlorade rundor och dina kills.
- CT- och T-sidan visas var för sig.
- Tipsen bygger på bland annat tidiga dödsfall, rundor utan skada, dödsfall när du var bländad och fullköp.
- Har du lokal AI installerad kan du trycka **Fråga AI-coachen** för egna tips från AI:n.

Starta om CS2 en gång efter installationen, så börjar spelet skicka sin statistik.

**Dota 2:** xhu Coach analyserar också Dota 2-matcher, med KDA, GPM, XPM, last hits vid 10 min och tidiga dödsfall. Kills blir autoklipp. Dota 2 kräver startalternativet `-gamestateintegration`, och det lägger du till med ett klick i **xhu Spelprofiler** (bocka i *Dota 2: skicka statistik till xhu Coach*).

## PT-läge

PT-läge påminner dig om paus, vatten och rörlighet medan du spelar. I CS2 väntar påminnelsen alltid tills rundan är slut.

- **Paus:** var 60:e minut, med ett rörlighetspass på 3,5 minuter och timer (nacke, axlar, bröst, handleder, höftböjare och ögon). Det finns också en snabbpaus på 1 minut.
- **Vatten:** var 45:e minut.
- **Efter spelet:** speltid för passet och för dagen, plus ett erbjudande om ett avslutande pass.

Slå på eller av i **xhu Portal → Spelläge** eller med `xhu-toggle pt on|off`. Intervallen ändras i `~/.config/xhu/features.conf` (`XHU_PT_BREAK=60`, `XHU_PT_WATER=45`).

## Montage

Montaget börjar med en animerad xhu-intro (spelets namn och datum). Varje klipp får en etikett (ACE, 4K, 3K, 2K), och montaget slutar med en xhu-outro.

- **Musik:** lägg egen musik i `Musik/xhu-montage`, så väljs en låt slumpvis och mixas under spelljudet.
- **Montage_9x16.mp4:** en stående version på högst cirka 55 sekunder med suddig bakgrund, färdig för TikTok, Instagram och Shorts.

## Autoklipp

När du spelar in klipper xhu gaming OS ut höjdpunkterna automatiskt när spelet är slut.
Klippen hamnar i `<inspelningsmappen>/Klipp/<session>/`.

- **CS2:** varje kill blir ett klipp (10 s före, 5 s efter). Kills nära varandra slås ihop, och 2K/3K/4K/ACE får högst prioritet. xhu lägger själv in CS2:s Game State Integration-fil. Starta om CS2 en gång efter första inloggningen.
- **Rocket League:** spelets Stats API slås på automatiskt. Dina mål, räddningar, demos och vinster blir klipp (motståndarnas mål räknas inte).
- **Dota 2:** multikills blir *Double/Triple/Ultra Kill* och *Rampage*.
- **Andra spel:** xhu letar efter ögonblick där både ljudet (skott, explosioner, jubel) och bilden (mycket rörelse) sticker ut. Har du lokal AI med en bildmodell (till exempel `gemma3:12b`) tittar den på tre bildrutor vid varje ögonblick och väljer de bästa. AI:n vet vad en höjdpunkt är i just ditt spel, till exempel *knock* och *squad wiped* i Apex, *ENEMY FELLED* i Elden Ring och *K.O.* i Street Fighter. AI:n startas en stund efter spelet och stängs av igen.
- **Spelprofiler:** cirka 20 spel har egna inställningar för hur höjdpunkter hittas, hur långt klippen ska vara och vilka hashtags som används: Apex, Overwatch 2, Marvel Rivals, THE FINALS, PUBG, Deadlock, TF2, Call of Duty, Battlefield, Halo, Helldivers 2, Rust, Elden Ring, Street Fighter 6, Tekken 8, Forza och Minecraft. Övriga spel får en allmän profil. Egna profiler lägger du i `~/.config/xhu/clip-games.json`, med samma format som `/usr/share/xhu-gaming-os/clip-games.json`.
- **Meta+Alt+K** markerar ett eget klipp mitt i spelet.
- **Montage.mp4:** de bästa klippen i ordning.
- **Stående (TikTok, Instagram, Shorts):** de tre bästa klippen i 9:16 plus en färdig beskrivning med hashtags. TikTok och Instagram tillåter inte att man laddar upp automatiskt utan godkänd app, så de här klippen laddar du upp själv.
- **YouTube:** montaget laddas upp automatiskt när du har kopplat ditt konto:
  1. Gå till [Google Cloud Console](https://console.cloud.google.com/), skapa ett projekt och slå på **YouTube Data API v3**.
  2. Under *Google Auth Platform*: lägg till dig själv som testanvändare och skapa ett **OAuth-klient-ID** av typen **Skrivbordsapp**. Ladda ner JSON-filen.
  3. Öppna *Inspelning & streaming* → steg 3 → **Koppla YouTube…** och välj filen (eller kör `xhu-youtube login fil.json`).

  Google gör videor från egna, ogranskade API-projekt **privata**. Du gör dem offentliga i YouTube Studio. Inloggningen för en app i testläge gäller i 7 dagar, sedan kopplar du igen.

Status under spelet visas med `status` i terminalen och i xhu Portal.

## xhu Updater
Uppdatera systemet, Flatpak-program och Distrobox-behållare med **xhu Updater** i menyn (eller `ujust xhu-update`). Bazzites egen uppdaterare är dold. Automatiska uppdateringar i bakgrunden fungerar som förut.

## Rensning
Skrivare, Waydroid, SSH-server, KDE Connect, felrapportering m.m. är borttagna, och onödiga bakgrundstjänster är avstängda (se `build_files/debloat.sh`). Bluetooth finns kvar.
Behöver du en tjänst igen: `sudo systemctl unmask <tjänst>`.

## Anpassa
- `build_files/build.sh` – installera/ta bort program, ändra inställningar
- `system_files/` – egna filer (bakgrunder, configs) kopieras in i systemet

Varje push till `main` bygger en ny version. Något som gick sönder? Välj förra versionen i bootmenyn.

## Discord (Vesktop)
xhu gaming OS levereras med **Vesktop**, en Discord-app som är lättare än den officiella och som fungerar bättre på Linux (skärmdelning med ljud, Wayland).
- På datorer som redan har xhu installerat hämtas Vesktop automatiskt vid nästa inloggning.
- Vesktop får temat **xhu gaming** (svart och lime, med xhu-loggan på hem-knappen, i titelraden och svagt i chatten) och en startbild i xhu-färger. Du kan stänga av temat under Vencord → Themes.
- **Medan du spelar** får Discord mindre CPU- och diskprioritet, så att spelet får datorkraften. Röst fungerar som vanligt. Stäng av det med `XHU_CHAT_LOWPRIO=no` i `~/.config/xhu/capture.conf`.

## xhu Overlay (Meta+Alt+O)
Tryck **Meta+Alt+O** mitt i spelet, så visas allt från xhu gaming OS ovanpå spelet:
- **Session:** speltid, om inspelningen är igång, antal höjdpunkter, knappen *Markera klipp* och auto-inspelning av och på.
- **PT-läge:** hälsopoäng, vatten, rörlighet och pauser. Där finns också +1 glas vatten och ett pass på 2 minuter.
- **Datorn:** GPU-last, temperatur, effekt, VRAM, CPU och RAM. Starta eller stäng av AI, och öppna Spelprofiler.
- **xhu Coach:** senaste matchen för spelet du spelar, tipset till nästa match, veckans fokus och veckans mål.
- **Klipp och chatt:** de senaste klippen, xhu Media och Discord (Vesktop).
- **Fråga xhu AI:** en kort spelfråga besvaras direkt, när lokal AI är igång.

Overlayn startar först när du trycker på snabbtangenten och gör ingenting medan den är dold. Spela i *borderless* eller fönsterläge om overlayn inte syns ovanpå ett spel i exklusivt helskärmsläge.

## xhu Tune: automatiskt bästa FPS
Under **Portal → xhu Tune och Spelprofiler** bockar du i dina spel och trycker **Spara i Steam**. Sedan spelar du som vanligt.
- Varje gång du spelar minst 2,5 minuter provar xhu Tune nästa variant och mäter snitt-FPS och 1 % low med MangoHud, utan att något syns på skärmen.
  - **Standard:** NVAPI och stor shader-cache.
  - **NTSync:** snabbare trådhantering i Windows-spel.
  - **Wayland-läge:** för Windows-spel.
  - **Prestandaläge:** processorn på max medan du spelar.
  - **NTSync och prestandaläge** tillsammans.
- När alla varianter är mätta två gånger väljs den som ger jämnast bild, med 60 % vikt på 1 % low. Du får en notis med resultatet, och sedan används den varianten varje gång.
- En variant som får spelet att krascha hoppas över automatiskt.
- Byter du Nvidia-drivrutin testar Tune om, eftersom det kan ändra vad som är bäst.
- I terminalen visar `xhu-tune status` läget för alla spel.

## Inspelning i alla spel och replay-läge
xhu känner igen spel från **Steam** (även icke-Steam-spel som du lagt till), **Heroic** (Epic, GOG, Amazon), **Lutris**, **Wine och Bottles** (till exempel Battle.net-spel), **emulatorer** (RetroArch, Dolphin, PCSX2, RPCS3 med flera) och **Minecraft**. Varje spel får sitt riktiga namn, så autoklipparen hittar rätt spelprofil.

**Replay-läge** (xhu Media → Inspelning och streaming → *Replay*) fungerar som ShadowPlay:
- Datorn håller hela tiden de senaste 30 sekunderna, 60 sekunderna, 2 minuterna eller 5 minuterna i minnet. Inga stora filer sparas.
- **Meta+Alt+K** sparar dem direkt som ett klipp i xhu Media.
- I CS2, Dota 2 och Rocket League sparas kills, multikills, mål och vinster automatiskt. Flera kills i rad blir ett klipp.

## Hela matcher
Välj **Spela in** i xhu Media → Inspelning och streaming, så spelas hela spelsessionen in, och videofilen sparas alltid.
- I **CS2, Dota 2 och Rocket League** sparas dessutom varje match som en egen fil i mappen `Matcher`, med datum, karta och resultat i namnet, till exempel *2026-12-24 21.14 Mirage 13-9 Vinst.mp4*.
- Uppdelningen görs utan omkodning, så den tar bara några sekunder och bilden blir lika bra som originalet.
- Är hela sessionen en enda match tar matchfilen ingen extra plats på disken.
- Matcher kortare än 5 minuter, till exempel warmup eller när du lämnat direkt, sparas inte separat.
- Både hela inspelningar och hela matcher syns i **xhu Media**.

## Streama när du byter spel
När du streamar och stänger ett spel fortsätter streamen i 10 minuter, så att du hinner starta nästa spel utan att gå offline. Startar nästa spel inom tiden fortsätter samma stream. Annars avslutas den.
- Väntetiden ställer du in under xhu Media → Inspelning och streaming: 0 minuter, 5 minuter, 10 minuter, 20 minuter eller 1 timme.
- **Avsluta direkt:** tryck Meta+Alt+O och välj **■ Avsluta stream**.
- Medan du byter spel ser tittarna en "Snart tillbaka"-skärm med xhu-loggan i stället för ditt skrivbord. På den skärmen väljer du nästa spel. Den går att stänga av i inställningarna.

## Windows-bryggan
Vissa spel har anti-cheat som stänger ute Linux, till exempel Destiny 2, Apex, PUBG, Rainbow Six, Call of Duty, GTA Online, Rust och EA-spel. Med Windows-bryggan spelar du dem med ett klick.
- **Portal → Hantera xhu → Windows-bryggan** visar dina Windows-spel. Med **Spela i Windows** startar datorn om direkt till Windows, utan att du behöver välja i startmenyn, och spelet startar av sig själv.
- Startar du ett sådant spel i Steam frågar spelvakten om du vill starta om till Windows.
- **I Windows, en gång:** ladda ner mappen `windows/` och dubbelklicka på **Installera XHU Brygga.cmd**. Då startar spelet av sig självt, och ikonen **Starta om till xhu gaming OS** hamnar på skrivbordet.
- Egna spel lägger du till med Steam-AppID i fönstret, eller i `~/.config/xhu/windows-games.json`.
- Så fungerar det: UEFI:s *BootNext* gör att Windows startar en enda gång, och en liten lapp på EFI-partitionen talar om vilket spel som ska startas. Endast `steam://rungameid/<nummer>` godkänns.

## Styr datorn med mobilen (xhu Mobil)
Det finns fyra sätt att öppna QR-koden:
- knappen **📱 Mobilen** högst upp i Portal
- snabbkommandot **Meta+Alt+M**
- knappen **📱 Mobilen** i xhu Overlay (Meta+Alt+O)
- **xhu Mobil** i startmenyn

Skanna koden med telefonens kamera. Telefonen måste vara på samma Wi-Fi som datorn.

## Välj var AI:n installeras
I guiden för xhu AI väljer du under **Installera i** var modellerna och chatten ska ligga. Det kan vara i hemmappen (standard), på en annan Linux-disk eller i en mapp du väljer själv.
- Guiden visar hur mycket ledigt utrymme det finns och varnar om det inte räcker.
- Windows-diskar (NTFS och exFAT) fungerar inte och stoppas.
- Byter du plats senare flyttas modellerna dit, så du slipper ladda ner dem igen.
- Platsen sparas i `~/.config/xhu/ai-dir`.

## xhu Diskar

Portal → **xhu Diskar** (eller sök "Diskar" i menyn) visar alla diskar och hur full systemdisken är.

- **Var hamnar dina filer:** välj mapp för inspelningar och klipp, skärmdumpar, Bilder, Videor, Musik, Nedladdningar och Dokument – eller "Allt till en disk". Det som redan finns kan flyttas med, och inget skrivs över.

- **Frigör plats** tar bort oanvända Flatpak-delar, stoppade behållare och gamla systemversioner. AI:n får vara kvar.
- **Montera vid start** gör att disken alltid finns på `/var/mnt/<namn>` efter omstart. Den monteras med `nofail`, så datorn startar även om en USB-disk inte sitter i.
- **Gör redo för spel (ext4)** formaterar disken. Steam med Proton fungerar dåligt på NTFS och exFAT. Allt på disken raderas, så du måste skriva diskens namn för att bekräfta.
- **Lägg till i Steam** skapar `SteamLibrary` på disken och lägger in den i Steam. Steam måste vara stängt.

Systemdisken, Windows och startpartitionerna går aldrig att formatera, och den kontrollen görs igen av root-delen.


## Shaders sparas
NVIDIA får spara upp till 12 GB shaders och rensar dem aldrig (`/usr/lib/environment.d/60-xhu-shadercache.conf`). Spel som CS2 behöver då inte bygga om dem vid varje start, bara när spelet eller drivrutinen uppdateras.

## xhu Server
Portal → **xhu Server** (eller sök "Server" i menyn) hittar din [xhu gaming server](https://github.com/xhution/xhu-gaming-server) i hemnätverket. Du parar ihop med den sexsiffriga koden som syns på serverns skärm och ser sedan processor, minne och disk. Kopplingen är krypterad och låst till serverns fingeravtryck, och sparas i `~/.config/xhu/server.json`, som bara du kan läsa. Bakgrundstjänsten `xhu-server-link` hittar servern igen om adressen ändras och visar serverns besked direkt. Under **Felsök** kollas allt mellan datorerna, och du kan byta namn på, uppdatera, starta om och stänga av servern samt låta den väcka speldatorn (Wake-on-LAN). Portal → **Installera xhu gaming server** gör en gammal dator till server direkt från xhu-USB:n. Serverns filer finns som **xhu Server** i Dolphin, och du högerklickar → **Skicka till xhu Server** för att skicka filer dit.
