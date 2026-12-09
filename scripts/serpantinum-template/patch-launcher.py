#!/usr/bin/env python3
"""Perbaikan lokal peluncur Serpantinum (SUPER + A).

1. Emoji di tab Emojis memakai font "Apple Color Emoji" (gaya iPhone).
2. Tombol panah kiri/kanan ‹ › di samping tab Applications / Files / Emojis.
3. Panah kiri/kanan di keyboard pindah tab
   (di tab Emojis: geser emoji dulu, pindah tab saat sampai di ujung baris).

Pakai: python3 patch-launcher.py /jalur/ke/Launcher.qml
Kalau kode Serpantinum berubah dan pola tidak ditemukan, bagian itu dilewati
(peluncur tetap jalan seperti aslinya) dan dicetak peringatan.
"""
import sys

path = sys.argv[1]
src = open(path, encoding="utf-8").read()
ok = []
lewat = []


def ganti(nama, lama, baru):
    global src
    if baru in src:
        ok.append(nama + " (sudah)")
        return
    if src.count(lama) != 1:
        lewat.append(nama)
        return
    src = src.replace(lama, baru)
    ok.append(nama)


# 1. Font emoji
ganti(
    "font-emoji",
    "                                        text: model.emoji\n",
    "                                        text: model.emoji\n"
    "                                        font.family: \"Apple Color Emoji\"\n",
)

# 3. Keyboard: panah kiri/kanan pindah tab (disisipkan di awal handler asli,
#    jadi tetap cocok walau isi handler berubah antar versi)
PINDAH = """                        launcherWindow.currentTabIndex = (launcherWindow.currentTabIndex + %s) %% 3;
                        tabSwitch.currentIndex = launcherWindow.currentTabIndex;
                        event.accepted = true;
                        return;
"""
EI = "((launcherWindow.selectedEmojiIndex !== undefined) ? launcherWindow.selectedEmojiIndex : emojiGrid.currentIndex)"
ganti(
    "panah-kiri",
    "                    Keys.onLeftPressed: function(event) {\n",
    "                    Keys.onLeftPressed: function(event) {\n"
    "                        // [lokal] pindah tab\n"
    "                        if ((launcherWindow.currentTabIndex !== 2 && launcherWindow.appGridActive !== true) || (launcherWindow.currentTabIndex === 2 && (emojiModel.count === 0 || " + EI + " % 5 === 0))) {\n"
    + PINDAH % "2" +
    "                        }\n",
)
ganti(
    "panah-kanan",
    "                    Keys.onRightPressed: function(event) {\n",
    "                    Keys.onRightPressed: function(event) {\n"
    "                        // [lokal] pindah tab\n"
    "                        if ((launcherWindow.currentTabIndex !== 2 && launcherWindow.appGridActive !== true) || (launcherWindow.currentTabIndex === 2 && (emojiModel.count === 0 || " + EI + " % 5 === 4 || " + EI + " >= emojiModel.count - 1))) {\n"
    + PINDAH % "1" +
    "                        }\n",
)

# 2. Tombol ‹ › di kiri-kanan tab
ganti(
    "tombol-panah",
    """                Switch {
                    id: tabSwitch
                    z: 10
                    anchors.left: parent.left
                    anchors.right: parent.right
""",
    """                Switch {
                    id: tabSwitch
                    z: 10
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: launcherWindow.s(32)
                    anchors.rightMargin: launcherWindow.s(32)
""",
)
ganti(
    "tombol-panah-item",
    """                    onToggled: function(index) {
                        launcherWindow.currentTabIndex = index;
                    }
                }
""",
    """                    onToggled: function(index) {
                        launcherWindow.currentTabIndex = index;
                    }
                }

                Repeater {
                    model: [-1, 1]
                    delegate: Rectangle {
                        required property int modelData
                        z: 10
                        width: launcherWindow.s(28)
                        height: tabSwitch.height
                        y: tabSwitch.y
                        x: modelData < 0 ? 0 : (parent ? parent.width - width : 0)
                        radius: ThemeBackend.borderRadius
                        color: panahArea.containsMouse ? ThemeBackend.mauve : ThemeBackend.surface0
                        opacity: ThemeBackend.glassActive && !panahArea.containsMouse ? 0.6 : 1.0
                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData < 0 ? "‹" : "›"
                            font.family: ThemeBackend.fontFamily
                            font.pixelSize: launcherWindow.s(18)
                            font.bold: true
                            color: panahArea.containsMouse ? ThemeBackend.crust : ThemeBackend.text
                        }
                        MouseArea {
                            id: panahArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                launcherWindow.currentTabIndex = (launcherWindow.currentTabIndex + (parent.modelData < 0 ? 2 : 1)) % 3;
                                tabSwitch.currentIndex = launcherWindow.currentTabIndex;
                                searchInput.forceActiveFocus();
                            }
                        }
                    }
                }
""",
)

open(path, "w", encoding="utf-8").write(src)
print("patch-launcher: OK " + ", ".join(ok))
if lewat:
    print("patch-launcher: PERINGATAN, dilewati (kode Serpantinum berubah): " + ", ".join(lewat))
