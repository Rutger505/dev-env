import QtQuick
import Quickshell.Io
import qs.Ui

BarWidget {
  id: root
  moduleName: "rutger.desktop-status"

  readonly property string host: "192.168.178.190"
  property bool up: false

  visible: up
  implicitWidth: up ? button.implicitWidth : 0
  implicitHeight: button.implicitHeight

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
    tooltipText: "Desktop is on (" + root.host + ")"
    active: true
  }
}
