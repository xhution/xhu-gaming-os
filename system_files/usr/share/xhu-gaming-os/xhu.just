# xhu gaming OS – egna kommandon (ujust ...)

# Installera lokal AI (Ollama + xhu AI-chatt)
xhu-ai:
    /usr/bin/xhu-ai-setup

# Installera Claude Code kopplad till den lokala AI:n
xhu-claude-code:
    /usr/bin/xhu-claude-code-setup

# Ta bort lokal AI (modellerna sparas tills du tar bort mappen)
xhu-ai-remove:
    systemctl --user stop xhu-ai-chat.service ollama.service || true
    rm -f ~/.config/containers/systemd/ollama.container ~/.config/containers/systemd/xhu-ai-chat.container
    rm -f ~/.local/share/applications/xhu-ai.desktop ~/Desktop/xhu-ai.desktop ~/.config/xhu/ai-installed
    rm -f ~/.local/bin/claude-local ~/.local/share/applications/claude-code-local.desktop ~/.config/xhu/claude-code-installed
    systemctl --user daemon-reload
    echo "Lokal AI borttagen. Modellerna ligger kvar i $(cat ~/.config/xhu/ai-dir 2>/dev/null || echo ~/.local/share/xhu-ai) – ta bort mappen för att frigöra plats."

# Starta den lokala AI:n
xhu-ai-start:
    /usr/bin/xhu-ai-start

# Stäng av den lokala AI:n
xhu-ai-stop:
    /usr/bin/xhu-ai-stop

# Inspelning och streaming (läge, mapp, codec, upplösning)
xhu-capture:
    /usr/bin/xhu-capture-setup

# Visa vad spelvakten gör just nu
xhu-gamewatch-log:
    journalctl --user -u xhu-gamewatch -n 50 --no-pager

# Uppdatera xhu gaming OS, program och behållare (xhu Updater)
xhu-update:
    /usr/bin/xhu-updater --start

# xhu Portal – program, inställningar och verktyg
xhu-portal:
    /usr/bin/xhu-portal

# Installera om startmenyn (GRUB) i xhu-stil och leta efter Windows igen
xhu-grub:
    sudo XHU_GRUB_FORCE=1 /usr/libexec/xhu-grub-theme
