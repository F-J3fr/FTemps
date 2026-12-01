import QtQuick
import Quickshell.Io
import qs.Ui
import qs.Commons

// FTemps: CPU, RAM and GPU in the bar. Each reading is tinted amber when it
// runs warm and red (and bold) when it runs hot, and has its own tooltip with
// the details. The numbers come from the ftemps-stats script beside this file.
BarWidget {
  id: root
  moduleName: "ftemps.stats"

  readonly property string script: decodeURIComponent(Qt.resolvedUrl("ftemps-stats").toString().replace(/^file:\/\//, ""))
  readonly property int interval: Math.max(1, Number(setting("interval", 3))) * 1000
  readonly property string onClick: String(setting("onClick", "omarchy-launch-or-focus-tui btop"))

  // Thresholds: [warm, hot]
  readonly property var tempLimits: [70, 85]
  readonly property var loadLimits: [75, 90]
  readonly property var ramLimits: [80, 90]
  readonly property color warmColor: "#e5a84b"
  readonly property color hotColor: "#e5534b"
  readonly property color normalColor: bar ? bar.barForeground : Color.foreground

  property var d: null

  function level(value, limits) { return value >= limits[1] ? 2 : value >= limits[0] ? 1 : 0 }
  function tint(lvl) { return lvl >= 2 ? hotColor : lvl === 1 ? warmColor : normalColor }
  function gib(kb) { return (kb / 1048576).toFixed(1) }

  readonly property int cpuLevel: d ? Math.max(level(d.cpu, loadLimits), level(d.cpuTemp, tempLimits)) : 0
  readonly property int ramLevel: d ? level(d.ram, ramLimits) : 0
  readonly property int gpuLevel: d && d.gpuState === "on" ? Math.max(level(d.gpu, loadLimits), level(d.gpuTemp, tempLimits)) : 0

  readonly property string cpuTip: !d ? "" :
    "CPU  " + d.cpu + "%\n" +
    "Temp  " + d.cpuTemp + "°C (hottest core " + d.coreMax + "°C)\n" +
    "Clock  " + d.cpuMhz + " MHz avg · " + d.cores + " threads\n" +
    "Load  " + d.load +
    (d.fans ? "\nFans  " + d.fans.split(",").join(" / ") + " RPM" : "\nFans  idle")
  readonly property string ramTip: !d ? "" :
    "RAM  " + gib(d.ramUsedKb) + " / " + gib(d.ramTotalKb) + " GiB (" + d.ram + "%)\n" +
    "Swap  " + gib(d.swapUsedKb) + " / " + gib(d.swapTotalKb) + " GiB"
  readonly property string gpuTip: !d ? "" :
    (d.gpuState === "on"
      ? (d.gpuName || "NVIDIA") + "\n" +
        "Usage  " + d.gpu + "%\n" +
        "Temp  " + d.gpuTemp + "°C\n" +
        "VRAM  " + d.vramUsed + " / " + d.vramTotal + " MiB\n" +
        "Power  " + d.gpuPower + " W"
      : d.gpuState === "off" ? "NVIDIA  suspended (not polled, saves battery)" : "No discrete GPU") +
    (d.igpuMhz > 0 ? "\nIntel iGPU  " + d.igpuMhz + " MHz" : "")

  implicitWidth: row.implicitWidth + 12
  implicitHeight: barSize

  Process {
    id: proc
    command: ["bash", root.script]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try { root.d = JSON.parse(text) } catch (e) {}
      }
    }
  }
  Timer {
    interval: root.interval
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!proc.running) proc.running = true
  }

  component Segment: Item {
    id: seg
    property string icon
    property string label
    property int lvl: 0
    property string tip
    property bool tooltipHovered: false
    implicitWidth: segText.implicitWidth + 10
    implicitHeight: root.implicitHeight

    onTipChanged: if (tooltipHovered && root.bar) root.bar.showTooltip(seg, tip)

    Text {
      id: segText
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: seg.icon + " " + seg.label
      color: root.tint(seg.lvl)
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.body
      font.bold: seg.lvl >= 2
      Behavior on color { ColorAnimation { duration: Style.duration(250) } }
    }
    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onEntered: { seg.tooltipHovered = true; if (root.bar) root.bar.showTooltip(seg, seg.tip) }
      onExited: { seg.tooltipHovered = false; if (root.bar) root.bar.hideTooltip(seg) }
      onClicked: if (root.bar && root.onClick) root.bar.run(root.onClick)
    }
  }

  Row {
    id: row
    anchors.centerIn: parent
    Segment {
      icon: "󰻠"
      label: root.d ? root.d.cpu + "% " + root.d.cpuTemp + "°" : "…"
      lvl: root.cpuLevel
      tip: root.cpuTip
    }
    Segment {
      icon: "󰍛"
      label: root.d ? root.d.ram + "%" : "…"
      lvl: root.ramLevel
      tip: root.ramTip
    }
    Segment {
      icon: "󰢮"
      label: !root.d ? "…" : root.d.gpuState === "on" ? root.d.gpu + "% " + root.d.gpuTemp + "°" : "off"
      lvl: root.gpuLevel
      tip: root.gpuTip
    }
  }
}
