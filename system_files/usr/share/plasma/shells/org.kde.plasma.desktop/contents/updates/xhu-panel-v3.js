// xhu gaming OS: lägg till Terminal (Konsole) i aktivitetsfältet, efter Steam (körs en gång per användare)
var konsole = "applications:org.kde.konsole.desktop";
var allPanels = panels();
for (var i = 0; i < allPanels.length; i++) {
    var widgets = allPanels[i].widgets();
    for (var j = 0; j < widgets.length; j++) {
        var w = widgets[j];
        if (w.type !== "org.kde.plasma.icontasks" && w.type !== "org.kde.plasma.taskmanager") {
            continue;
        }
        w.currentConfigGroup = ["General"];
        var list = String(w.readConfig("launchers", "")).split(",").filter(function (x) { return x.trim() !== ""; });
        if (list.indexOf(konsole) >= 0) { continue; }
        var pos = list.length;
        for (var k = 0; k < list.length; k++) {
            if (list[k].toLowerCase().indexOf("steam") >= 0) { pos = k + 1; }
        }
        list.splice(pos, 0, konsole);
        w.writeConfig("launchers", list.join(","));
    }
}
