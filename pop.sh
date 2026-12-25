#!/bin/bash
TARGET="MicroCAT" # Matches window title or app class (case-insensitive)

JS=$(mktemp /tmp/focus-win-XXXXXX.js)
cat << EOF > "$JS"
const target = "$TARGET".toLowerCase();

const pos = workspace.cursorPos;
const cursorScreen = workspace.screens.find(function (s) {
    const g = s.geometry;
    return pos.x >= g.x && pos.x < g.x + g.width &&
           pos.y >= g.y && pos.y < g.y + g.height;
});

const clients = workspace.windowList();
for (let i = 0; i < clients.length; i++) {
    const w = clients[i];
    if ((w.caption && w.caption.toLowerCase().includes(target)) ||
        (w.resourceClass && w.resourceClass.toLowerCase().includes(target))) {
        if (w.activities.length > 0) {
            w.activities = [workspace.currentActivity];
        }
        if (!w.onAllDesktops) {
            w.desktops = [workspace.currentDesktop];
        }
        w.minimized = false;

        if (cursorScreen && w.output !== cursorScreen) {
            workspace.sendClientToScreen(w, cursorScreen);
        }

        workspace.activeWindow = w;
    }
}
EOF

# Plasma 6
QDBUS=$(command -v qdbus6 || command -v qdbus)
ID=$($QDBUS org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$JS")
$QDBUS org.kde.KWin /Scripting/Script"$ID" run
$QDBUS org.kde.KWin /Scripting/Script"$ID" stop
rm -f "$JS"
