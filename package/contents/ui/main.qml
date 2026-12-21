// BioPagerLinux: virtual desktop switcher for KDE Plasma 6
// Copyright (c) 2026 Jong Bhak. BioLicense 1.0, see LICENSE.

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.pipewire as PipeWire
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    readonly property color cellColor: "#3a3537"
    readonly property color activeColor: "#337598"
    readonly property real screenW: Math.max(1, Screen.width)
    readonly property real screenH: Math.max(1, Screen.height)
    readonly property real cellH: height
    readonly property real cellW: Math.round(cellH * screenW / screenH)
    readonly property int count: info.numberOfDesktops

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    Layout.minimumWidth: count * cellW + Math.max(0, count - 1)
    Layout.preferredWidth: Layout.minimumWidth
    Layout.maximumWidth: Layout.minimumWidth
    Layout.fillHeight: true

    function switchTo(index) {
        if (index < 0 || index >= count) return;
        DBus.SessionBus.asyncCall({
            service: "org.kde.KWin", path: "/KWin", iface: "org.kde.KWin",
            member: "setCurrentDesktop", arguments: [new DBus.int32(index + 1)], signature: "(i)"
        });
    }

    TaskManager.VirtualDesktopInfo { id: info }
    TaskManager.ActivityInfo { id: activityInfo }

    fullRepresentation: Item {
        Layout.minimumWidth: root.Layout.minimumWidth
        Layout.preferredWidth: root.Layout.minimumWidth
        Layout.maximumWidth: root.Layout.minimumWidth

        WheelHandler {
            property real acc: 0
            onWheel: event => {
                acc += event.angleDelta.y;
                if (Math.abs(acc) < 120) return;
                root.switchTo(info.desktopIds.indexOf(info.currentDesktop) + (acc > 0 ? -1 : 1));
                acc = 0;
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 1

            Repeater {
                model: info.desktopIds

                Rectangle {
                    id: cell
                    required property int index
                    required property var modelData
                    readonly property bool current: modelData === info.currentDesktop

                    width: root.cellW
                    height: root.cellH
                    clip: true
                    color: current ? root.activeColor : (tap.containsMouse ? Qt.lighter(root.cellColor, 1.4) : root.cellColor)
                    Accessible.name: info.desktopNames[index] ?? ""
                    Accessible.role: Accessible.Button

                    TaskManager.TasksModel {
                        id: tasks
                        virtualDesktop: cell.modelData
                        filterByVirtualDesktop: true
                        activity: activityInfo.currentActivity
                        filterByActivity: true
                        groupMode: TaskManager.TasksModel.GroupDisabled
                    }

                    Repeater {
                        model: tasks

                        Rectangle {
                            id: win
                            required property var model
                            readonly property rect g: model.Geometry ?? Qt.rect(0, 0, 0, 0)
                            visible: model.IsWindow === true && model.IsMinimized !== true && model.SkipPager !== true
                            z: model.StackingOrder ?? 0
                            x: (g.x - Screen.virtualX) * cell.width / root.screenW
                            y: (g.y - Screen.virtualY) * cell.height / root.screenH
                            width: Math.max(4, g.width * cell.width / root.screenW)
                            height: Math.max(4, g.height * cell.height / root.screenH)
                            color: model.IsActive ? "#7fb2cc" : "#625d5f"
                            border.width: 1
                            border.color: "#b5b0b2"

                            // Live, scaled-down window contents
                            PipeWire.PipeWireSourceItem {
                                id: thumb
                                // Draw large, then shrink through mipmaps so the
                                // tiny preview is averaged instead of pixelated
                                readonly property int oversample: 16
                                x: 1
                                y: 1
                                width: Math.max(1, parent.width - 2) * oversample
                                height: Math.max(1, parent.height - 2) * oversample
                                scale: 1 / oversample
                                transformOrigin: Item.TopLeft
                                smooth: true
                                layer.enabled: ready
                                layer.smooth: true
                                layer.mipmap: true
                                nodeId: cast.nodeId
                                opacity: ready ? 1 : 0

                                TaskManager.ScreencastingRequest {
                                    id: cast
                                    uuid: win.visible && win.model.WinIdList && win.model.WinIdList.length > 0
                                          ? String(win.model.WinIdList[0]) : ""
                                }
                            }

                            // Program icon in the top-left corner
                            Kirigami.Icon {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.margins: 1
                                width: Math.min(Math.round(root.cellH * 0.36), parent.width - 2, parent.height - 2)
                                height: width
                                visible: width >= 5
                                source: win.model.decoration
                            }
                        }
                    }

                    MouseArea {
                        id: tap
                        z: 1000000
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.switchTo(cell.index)
                    }
                }
            }
        }
    }
}
