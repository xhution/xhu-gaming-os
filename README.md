# xhu gaming OS

Ett gaming-OS byggt på [Bazzite](https://bazzite.gg).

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

## Anpassa
- `build_files/build.sh` – installera/ta bort program, ändra inställningar
- `system_files/` – egna filer (bakgrunder, configs) kopieras in i systemet

Varje push till `main` bygger en ny version. Något som gick sönder? Välj förra versionen i bootmenyn.
