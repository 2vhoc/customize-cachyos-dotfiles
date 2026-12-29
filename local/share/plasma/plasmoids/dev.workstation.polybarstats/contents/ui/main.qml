import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation

    Sensors.Sensor {
        id: cpuSensor
        sensorId: "cpu/all/usage"
        updateRateLimit: 2000
    }

    Sensors.Sensor {
        id: memSensor
        sensorId: "memory/physical/used"
        updateRateLimit: 2000
    }

    Sensors.Sensor {
        id: diskSensor
        sensorId: "disk/all/free"
        updateRateLimit: 5000
    }

    function fmtCpu(val) {
        if (val === undefined || val === null || isNaN(val)) {
            return "--%"
        }
        return Math.round(val) + "%"
    }

    function fmtSize(str) {
        if (!str) {
            return "--"
        }
        return String(str)
            .replace(/[\s\u00a0\u202f]+/g, "")
            .replace(",", ".")
            .replace(/TiB/gi, "T")
            .replace(/GiB/gi, "G")
            .replace(/MiB/gi, "M")
            .replace(/KiB/gi, "K")
            .replace(/TB/gi, "T")
            .replace(/GB/gi, "G")
            .replace(/MB/gi, "M")
            .trim()
    }

    compactRepresentation: Item {
        implicitWidth: row.implicitWidth + 16
        implicitHeight: parent ? parent.height : 28

        Layout.minimumWidth: row.implicitWidth + 16
        Layout.preferredWidth: row.implicitWidth + 16
        Layout.maximumWidth: row.implicitWidth + 24
        Layout.fillHeight: true

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 12

            RowLayout {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter
                PlasmaComponents.Label {
                    text: "\uf2db"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pointSize: 8.5
                    color: "#8fbcbb"
                    verticalAlignment: Text.AlignVCenter
                }
                PlasmaComponents.Label {
                    text: root.fmtCpu(cpuSensor.value)
                    font.family: "JetBrainsMono Nerd Font"
                    font.pointSize: 8.5
                    color: "#dce2ea"
                    verticalAlignment: Text.AlignVCenter
                }
            }

            RowLayout {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter
                PlasmaComponents.Label {
                    text: "\uefc5"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pointSize: 8.5
                    color: "#88c0d0"
                    verticalAlignment: Text.AlignVCenter
                }
                PlasmaComponents.Label {
                    text: root.fmtSize(memSensor.formattedValue)
                    font.family: "JetBrainsMono Nerd Font"
                    font.pointSize: 8.5
                    color: "#dce2ea"
                    verticalAlignment: Text.AlignVCenter
                }
            }

            RowLayout {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter
                PlasmaComponents.Label {
                    text: "\uf0a0"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pointSize: 8.5
                    color: "#88a4bc"
                    verticalAlignment: Text.AlignVCenter
                }
                PlasmaComponents.Label {
                    text: root.fmtSize(diskSensor.formattedValue)
                    font.family: "JetBrainsMono Nerd Font"
                    font.pointSize: 8.5
                    color: "#dce2ea"
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    fullRepresentation: Item {}
}
