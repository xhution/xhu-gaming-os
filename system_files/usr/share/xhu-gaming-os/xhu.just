# xhu gaming OS – egna kommandon (ujust ...)

# Installera lokal AI (Ollama + xhu AI-chatt)
xhu-ai:
    /usr/bin/xhu-ai-setup

# Ta bort lokal AI (modellerna sparas tills du tar bort mappen)
xhu-ai-remove:
    systemctl --user stop xhu-ai-chat.service ollama.service || true
    rm -f ~/.config/containers/systemd/ollama.container ~/.config/containers/systemd/xhu-ai-chat.container
    rm -f ~/.local/share/applications/xhu-ai.desktop ~/Desktop/xhu-ai.desktop ~/.config/xhu/ai-installed
    systemctl --user daemon-reload
    echo "Lokal AI borttagen. Modellerna ligger kvar i ~/.local/share/xhu-ai – ta bort mappen för att frigöra plats."
