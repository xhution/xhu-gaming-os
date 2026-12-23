// (Starta/Stäng av AI läggs till av xhu-ai-ui när AI är installerad)
// xhu gaming OS: rensat aktivitetsfält (körs en gång per användare)
// Kvar blir: Firefox, Steam, Terminal och xhu AI-installationen.
var allPanels = panels();
for (var i = 0; i < allPanels.length; i++) {
    var widgets = allPanels[i].widgets();
    for (var j = 0; j < widgets.length; j++) {
        var w = widgets[j];
        if (w.type !== "org.kde.plasma.icontasks" && w.type !== "org.kde.plasma.taskmanager") {
            continue;
        }
        w.currentConfigGroup = ["General"];
        var current = String(w.readConfig("launchers", "")).split(",");
        var firefox = "applications:org.mozilla.firefox.desktop";
        var steam = "applications:steam.desktop";
        // Behåll Firefox och Steam exakt som Bazzite har dem (namnen kan skilja sig)
        for (var k = 0; k < current.length; k++) {
            var item = current[k].trim();
            if (item.toLowerCase().indexOf("firefox") >= 0) { firefox = item; }
            if (item.toLowerCase().indexOf("steam") >= 0) { steam = item; }
        }
        w.writeConfig("launchers", [
            firefox,
            steam,
            "applications:org.kde.konsole.desktop",
            "applications:xhu-ai-installer.desktop"
        ].join(","));
    }
}
