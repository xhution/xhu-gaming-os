// xhu gaming OS: egen startmeny och eget aktivitetsfält (körs en gång per användare)
var allPanels = panels();
for (var i = 0; i < allPanels.length; i++) {
    var p = allPanels[i];
    if (p.location !== "bottom") {
        continue;
    }
    p.height = 52;
    try { p.floating = true; } catch (e) {}

    var widgets = p.widgets();
    for (var j = 0; j < widgets.length; j++) {
        var w = widgets[j];

        // Startknappen: xhu-loggan
        if (w.type === "org.kde.plasma.kickoff" || w.type === "org.kde.plasma.kicker") {
            w.currentConfigGroup = ["General"];
            w.writeConfig("icon", "xhu-gaming-os");
        }

        // Aktivitetsfältet: fäst xhu AI-guiden
        if (w.type === "org.kde.plasma.icontasks" || w.type === "org.kde.plasma.taskmanager") {
            w.currentConfigGroup = ["General"];
            var current = String(w.readConfig("launchers", ""));
            var add = "applications:xhu-ai-installer.desktop";
            if (current.indexOf("xhu-ai-installer.desktop") < 0) {
                w.writeConfig("launchers", current.length > 0 ? current + "," + add : add);
            }
        }
    }
}
