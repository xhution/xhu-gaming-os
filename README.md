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

## Anpassa
- `build_files/build.sh` – installera/ta bort program, ändra inställningar
- `system_files/` – egna filer (bakgrunder, configs) kopieras in i systemet

Varje push till `main` bygger en ny version. Något som gick sönder? Välj förra versionen i bootmenyn.
