import QtQuick
import Quickshell.Io
import qs.Ui

// Grey monitor while the desktop is off; red monitor with a warning badge
// while it answers ping, so it doesn't stay on by accident.
BarWidget {
  id: root
  moduleName: "rutger.desktop-status"

  readonly property string host: "192.168.178.190"
  property bool up: false

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onUpChanged: console.info("rutger.desktop-status: desktop " + (up ? "on" : "off"))

  Process {
    id: ping
    command: ["ping", "-c", "1", "-W", "2", root.host]
    onExited: function(exitCode) { root.up = exitCode === 0 }
  }

  Timer {
    interval: 15000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!ping.running) ping.running = true
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\uDB80\uDF79"
    tooltipText: root.up ? "Desktop is still on — don't forget to shut it down" : "Desktop is off"
    active: root.up
    dimmed: !root.up
    pressable: false
  }

  // md-alert badge on the monitor's bottom-right corner.
  Text {
    visible: root.up
    text: "\uDB80\uDC26"
    color: button.activeColor
    font.family: button.fontFamily
    font.pixelSize: 9
    renderType: Text.NativeRendering
    x: button.width / 2 + 2
    y: button.height / 2 - 1
  }
}
