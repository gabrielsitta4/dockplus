import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons as Commons

PanelWindow {
  id: win

  property var dock
  property bool opened: false
  property int tab: 0
  property bool confirmReset: false

  readonly property var config: dock.config
  readonly property int borderWidth: Math.max(1, Commons.Style.space(2))
  readonly property int tabWidth: 190
  readonly property int contentWidth: 420
  readonly property var tabs: [
    { key: "tabAppearance", glyph: String.fromCodePoint(0xF03D8) },
    { key: "tabPosition", glyph: String.fromCodePoint(0xF0379) },
    { key: "tabBehavior", glyph: String.fromCodePoint(0xF037D) },
    { key: "tabAnimations", glyph: String.fromCodePoint(0xF05D8) },
    { key: "tabItems", glyph: String.fromCodePoint(0xF0570) }
  ]
  readonly property var positionChoices: [
    { value: "bottom", label: dock.tr("positionBottom") },
    { value: "left", label: dock.tr("positionLeft") },
    { value: "right", label: dock.tr("positionRight") }
  ]
  readonly property var clickChoices: [
    { value: "smart", label: dock.tr("clickSmart") },
    { value: "cycle", label: dock.tr("clickCycle") },
    { value: "launch", label: dock.tr("clickLaunch") }
  ]
  readonly property var middleChoices: [
    { value: "newWindow", label: dock.tr("newWindow") },
    { value: "close", label: dock.tr("closeWindow") },
    { value: "minimize", label: dock.tr("minimize") }
  ]
  readonly property var scrollChoices: [
    { value: "cycle", label: dock.tr("clickCycle") },
    { value: "none", label: dock.tr("scrollNone") }
  ]
  readonly property var folderChoices: [
    { value: "stack", label: dock.tr("folderStack") },
    { value: "open", label: dock.tr("folderOpen") }
  ]
  readonly property var indicatorChoices: [
    { value: "default", label: dock.tr("indicatorDefault") },
    { value: "dots", label: dock.tr("indicatorDots") },
    { value: "dashes", label: dock.tr("indicatorDashes") },
    { value: "segments", label: dock.tr("indicatorSegments") }
  ]
  readonly property var revealChoices: [
    { value: "slide", label: dock.tr("revealSlide") },
    { value: "fade", label: dock.tr("revealFade") },
    { value: "none", label: dock.tr("revealNone") }
  ]
  readonly property var monitorChoices: {
    var choices = [{ value: "", label: dock.tr("allMonitors") }]
    var screens = Quickshell.screens
    for (var i = 0; i < screens.length; i++) choices.push({ value: screens[i].name, label: screens[i].name })
    return choices
  }

  function stepTab(step) {
    tab = (tab + step + tabs.length) % tabs.length
  }

  onOpenedChanged: {
    confirmReset = false
    if (!opened) return
    screen = dock.focusedScreen()
    keys.forceActiveFocus()
  }

  visible: opened
  color: "transparent"
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "dockplus-settings"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

  Rectangle {
    id: keys
    anchors.fill: parent
    color: Commons.Color.menu.scrim
    focus: true

    Keys.onEscapePressed: win.opened = false
    Keys.onPressed: function(event) {
      if (!(event.modifiers & Qt.ControlModifier)) return
      if (event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab) return
      var back = event.key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier)
      win.stepTab(back ? -1 : 1)
      event.accepted = true
    }

    MouseArea {
      anchors.fill: parent
      onClicked: win.opened = false
    }
  }

  Rectangle {
    id: card
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - (height - pages.height + pages.tallest)) / 2)
    width: 24 + win.tabWidth + 24 + win.contentWidth + 24
    height: footer.y + footer.height + 24
    radius: win.dock.radius(18)
    color: Commons.Color.popups.background
    border.width: win.borderWidth
    border.color: Commons.Color.popups.border

    MouseArea { anchors.fill: parent }

    Column {
      id: tabColumn
      x: 24
      y: win.dock.styled ? 24 : 24 + header.height + 12
      width: win.tabWidth
      spacing: win.dock.styled ? 2 : 4

      Text {
        visible: win.dock.styled
        textFormat: Text.PlainText
        leftPadding: 10
        bottomPadding: 6
        text: win.dock.tr("settingsTitle")
        color: Commons.Util.alpha(Commons.Color.popups.text, 0.6)
        font.family: win.dock.fontFamily
        font.pixelSize: Commons.Style.fontPx(0.85)
        font.bold: true
      }

      Repeater {
        model: win.tabs.length

        Rectangle {
          id: tabButton
          required property int index
          readonly property bool active: win.tab === index

          width: parent.width
          height: win.dock.styled ? 30 : tabLabel.implicitHeight + 18
          radius: win.dock.radius(7)
          color: active ? (win.dock.styled ? Commons.Color.accent : Commons.Util.alpha(Commons.Color.accent, 0.18))
            : tabMouse.containsMouse ? Commons.Util.alpha(Commons.Color.popups.text, 0.08) : "transparent"

          Rectangle {
            visible: tabButton.active && !win.dock.styled
            x: 0
            y: 6
            width: 3
            height: parent.height - 12
            radius: 1
            color: Commons.Color.accent
          }

          Text {
            id: tabGlyph
            textFormat: Text.PlainText
            x: win.dock.styled ? 10 : 14
            anchors.verticalCenter: parent.verticalCenter
            text: win.tabs[tabButton.index].glyph
            color: tabButton.active ? (win.dock.styled ? win.dock.onAccent : Commons.Color.accent) : Commons.Color.popups.text
            font.family: Commons.Style.fontFamily
            font.pixelSize: Commons.Style.fontPx(1.3)
          }

          Text {
            id: tabLabel
            textFormat: Text.PlainText
            x: win.dock.styled ? 36 : 44
            anchors.verticalCenter: parent.verticalCenter
            text: win.dock.tr(win.tabs[tabButton.index].key)
            color: tabButton.active && win.dock.styled ? win.dock.onAccent : Commons.Color.popups.text
            font.family: win.dock.fontFamily
            font.pixelSize: Commons.Style.fontPx(1)
            font.bold: tabButton.active && !win.dock.styled
          }

          MouseArea {
            id: tabMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: win.tab = tabButton.index
          }
        }
      }
    }

    Column {
      id: header
      x: 24 + win.tabWidth + 24
      y: 24
      width: win.contentWidth
      spacing: 4

      Text {
        visible: !win.dock.styled
        textFormat: Text.PlainText
        text: win.dock.tr("settingsTitle").toUpperCase()
        color: Commons.Color.accent
        font.family: win.dock.fontFamily
        font.pixelSize: Commons.Style.fontPx(1.7)
        font.bold: true
      }

      Text {
        textFormat: Text.PlainText
        text: win.dock.styled ? win.dock.tr(win.tabs[win.tab].key) : win.dock.tr(win.tabs[win.tab].key).toUpperCase()
        color: win.dock.styled ? Commons.Color.popups.text : Commons.Color.accent
        font.family: win.dock.fontFamily
        font.pixelSize: win.dock.styled ? Commons.Style.fontPx(1.6) : Commons.Style.fontPx(1)
        font.bold: true
      }

      Item { width: 1; height: 6 }

      Rectangle {
        visible: !win.dock.styled
        width: parent.width
        height: 1
        color: Commons.Util.alpha(Commons.Color.popups.text, 0.2)
      }
    }

    Rectangle {
      visible: win.dock.styled
      x: pages.x - 14
      y: pages.y - 14
      width: pages.width + 28
      height: pages.all[win.tab].implicitHeight + 28
      radius: 10
      color: Commons.Util.alpha(Commons.Color.popups.text, 0.06)
    }

    Item {
      id: pages
      x: header.x + (win.dock.styled ? 14 : 0)
      y: header.y + header.height + (win.dock.styled ? 24 : 18)
      width: win.contentWidth - (win.dock.styled ? 28 : 0)
      readonly property var all: [appearancePage, positionPage, behaviorPage, animationsPage, itemsPage]
      readonly property real floor: tabColumn.implicitHeight - 6
      readonly property real tallest: Math.max(floor, Math.max.apply(null, all.map(function(page) { return page.implicitHeight })))
      height: Math.max(floor, all[win.tab].implicitHeight)

      Column {
        id: appearancePage
        visible: win.tab === 0
        width: parent.width
        spacing: 22

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("dockplusStyle")
          hint: win.dock.tr("dockplusStyleHint")
          checked: win.config.dockplusStyle
          onToggled: function(value) { win.config.setDockplusStyle(value) }
        }

        SliderRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("iconSize")
          valueText: win.config.iconSize + " px"
          ratio: (win.config.iconSize - win.config.minIconSize) / (win.config.maxIconSize - win.config.minIconSize)
          onMoved: function(ratio) {
            var value = win.config.minIconSize + ratio * (win.config.maxIconSize - win.config.minIconSize)
            win.config.setIconSize(Math.round(value / 4) * 4)
          }
        }

        SliderRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("backgroundOpacity")
          valueText: win.config.backgroundOpacity + "%"
          ratio: (win.config.backgroundOpacity - win.config.minOpacity) / (100 - win.config.minOpacity)
          onMoved: function(ratio) {
            var value = win.config.minOpacity + ratio * (100 - win.config.minOpacity)
            win.config.setBackgroundOpacity(Math.round(value / 5) * 5)
          }
        }

        ChoiceRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("indicatorStyle")
          options: win.indicatorChoices
          current: win.config.indicatorStyle
          onChosen: function(value) { win.config.setIndicatorStyle(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("panelMode")
          hint: win.dock.tr("panelModeHint")
          checked: win.config.panelMode
          onToggled: function(value) { win.config.setPanelMode(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("blur")
          hint: win.dock.tr("blurHint")
          checked: win.config.blur
          onToggled: function(value) { win.config.setBlur(value) }
        }
      }

      Column {
        id: positionPage
        visible: win.tab === 1
        width: parent.width
        spacing: 22

        ChoiceRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("edge")
          options: win.positionChoices
          current: win.config.position
          onChosen: function(value) { win.config.setPosition(value) }
        }

        ChoiceRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("monitor")
          options: win.monitorChoices
          current: win.config.monitor
          onChosen: function(value) { win.config.setMonitor(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("autohide")
          hint: win.dock.tr("autohideHint")
          checked: win.config.autohide
          onToggled: function(value) { win.config.setAutohide(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("isolateMonitors")
          hint: win.dock.tr("isolateHint")
          checked: win.config.isolateMonitors
          onToggled: function(value) { win.config.setIsolateMonitors(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("isolateWorkspaces")
          checked: win.config.isolateWorkspaces
          onToggled: function(value) { win.config.setIsolateWorkspaces(value) }
        }
      }

      Column {
        id: behaviorPage
        visible: win.tab === 2
        width: parent.width
        spacing: 22

        ChoiceRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("clickAction")
          options: win.clickChoices
          stacked: true
          current: win.config.clickAction
          onChosen: function(value) { win.config.setClickAction(value) }
        }

        ChoiceRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("middleClick")
          options: win.middleChoices
          current: win.config.middleClick
          onChosen: function(value) { win.config.setMiddleClick(value) }
        }

        ChoiceRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("scrollAction")
          options: win.scrollChoices
          current: win.config.scrollAction
          onChosen: function(value) { win.config.setScrollAction(value) }
        }

        ChoiceRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("folderClick")
          options: win.folderChoices
          current: win.config.folderClick
          onChosen: function(value) { win.config.setFolderClick(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("previewOnHover")
          hint: win.dock.tr("previewOnHoverHint")
          checked: win.config.previewOnHover
          onToggled: function(value) { win.config.setPreviewOnHover(value) }
        }

        SliderRow {
          dock: win.dock
          width: parent.width
          visible: win.config.previewOnHover
          label: win.dock.tr("previewDelay")
          valueText: win.config.previewDelay + " ms"
          ratio: (win.config.previewDelay - 100) / 1400
          onMoved: function(ratio) { win.config.setPreviewDelay(Math.round((100 + ratio * 1400) / 50) * 50) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("superNumbers")
          hint: win.dock.tr("superNumbersHint")
          checked: win.config.superNumbers
          onToggled: function(value) { win.config.setSuperNumbers(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("hideWhileRecording")
          checked: win.config.hideWhileRecording
          onToggled: function(value) { win.config.setHideWhileRecording(value) }
        }
      }

      Column {
        id: animationsPage
        visible: win.tab === 3
        width: parent.width
        spacing: 22

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("animations")
          checked: win.config.animations
          onToggled: function(value) { win.config.setAnimations(value) }
        }

        SliderRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("animationSpeed")
          valueText: (win.config.animationSpeed / 100) + "x"
          ratio: (win.config.animationSpeed - 50) / 150
          onMoved: function(ratio) { win.config.setAnimationSpeed(Math.round((50 + ratio * 150) / 25) * 25) }
        }

        ChoiceRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("revealStyle")
          options: win.revealChoices
          current: win.config.revealStyle
          onChosen: function(value) { win.config.setRevealStyle(value) }
        }

        SliderRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("hoverZoom")
          valueText: win.config.hoverZoom + "%"
          ratio: win.config.hoverZoom / 30
          onMoved: function(ratio) { win.config.setHoverZoom(ratio * 30) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("launchBounce")
          checked: win.config.launchBounce
          onToggled: function(value) { win.config.setLaunchBounce(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("urgentWiggle")
          checked: win.config.urgentWiggle
          onToggled: function(value) { win.config.setUrgentWiggle(value) }
        }

        SliderRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("showDelay")
          valueText: win.config.showDelay + " ms"
          ratio: win.config.showDelay / 500
          onMoved: function(ratio) { win.config.setShowDelay(Math.round(ratio * 500 / 10) * 10) }
        }

        SliderRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("hideDelay")
          valueText: win.config.hideDelay + " ms"
          ratio: (win.config.hideDelay - 200) / 1800
          onMoved: function(ratio) { win.config.setHideDelay(Math.round((200 + ratio * 1800) / 50) * 50) }
        }
      }

      Column {
        id: itemsPage
        visible: win.tab === 4
        width: parent.width
        spacing: 22

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("showPinned")
          hint: win.dock.tr("showPinnedHint")
          checked: win.config.showPinned
          onToggled: function(value) { win.config.setShowPinned(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("appBadges")
          hint: win.dock.tr("appBadgesHint")
          checked: win.config.appBadges
          onToggled: function(value) { win.config.setAppBadges(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("notificationBadges")
          hint: win.dock.tr("notificationBadgesHint")
          checked: win.config.notificationBadges
          onToggled: function(value) { win.config.setNotificationBadges(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("showAppsButton")
          checked: win.config.showAppsButton
          onToggled: function(value) { win.config.setShowAppsButton(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("showTrash")
          checked: win.config.showTrash
          onToggled: function(value) { win.config.setShowTrash(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("showDrives")
          checked: win.config.showDrives
          onToggled: function(value) { win.config.setShowDrives(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("mediaItem")
          hint: win.dock.tr("mediaItemHint")
          checked: win.config.mediaItem
          onToggled: function(value) { win.config.setMediaItem(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("showMedia")
          checked: win.config.showMedia
          onToggled: function(value) { win.config.setShowMedia(value) }
        }

        ToggleRow {
          dock: win.dock
          width: parent.width
          label: win.dock.tr("showRecent")
          hint: win.dock.tr("showRecentHint")
          checked: win.config.showRecent
          onToggled: function(value) { win.config.setShowRecent(value) }
        }
      }
    }

    Item {
      id: footer
      x: 24
      y: pages.y + pages.height + 18
      width: card.width - 48
      height: closeButton.height + 17

      Rectangle {
        visible: !win.dock.styled
        width: parent.width
        height: 1
        color: Commons.Util.alpha(Commons.Color.popups.text, 0.2)
      }

      Rectangle {
        id: resetButton
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: resetLabel.implicitWidth + (win.dock.styled ? 28 : 40)
        height: resetLabel.implicitHeight + (win.dock.styled ? 12 : 16)
        radius: win.dock.radius(8)
        color: win.dock.styled ? Commons.Util.alpha(Commons.Color.popups.text, resetMouse.containsMouse || win.confirmReset ? 0.2 : 0.12)
          : resetMouse.containsMouse || win.confirmReset ? Commons.Util.alpha(Commons.Color.popups.text, 0.1) : "transparent"
        border.width: win.dock.styled && !win.confirmReset ? 0 : 1
        border.color: win.confirmReset ? Commons.Color.accent : Commons.Util.alpha(Commons.Color.popups.text, 0.3)

        Text {
          id: resetLabel
          textFormat: Text.PlainText
          anchors.centerIn: parent
          text: win.dock.tr(win.confirmReset ? "confirmRestore" : "restoreDefaults")
          color: Commons.Color.popups.text
          font.family: win.dock.fontFamily
          font.pixelSize: Commons.Style.fontPx(1)
        }

        MouseArea {
          id: resetMouse
          anchors.fill: parent
          hoverEnabled: true
          onClicked: {
            if (win.confirmReset) {
              win.confirmReset = false
              win.config.resetDefaults()
            } else {
              win.confirmReset = true
              resetTimer.restart()
            }
          }
        }

        Timer {
          id: resetTimer
          interval: 4000
          onTriggered: win.confirmReset = false
        }
      }

      Rectangle {
        id: closeButton
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: closeLabel.implicitWidth + (win.dock.styled ? 32 : 40)
        height: closeLabel.implicitHeight + (win.dock.styled ? 12 : 16)
        radius: win.dock.radius(8)
        color: win.dock.styled ? (closeMouse.containsMouse ? Qt.lighter(Commons.Color.accent, 1.15) : Commons.Color.accent)
          : closeMouse.containsMouse ? Commons.Util.alpha(Commons.Color.accent, 0.35) : Commons.Util.alpha(Commons.Color.accent, 0.22)
        border.width: win.dock.styled ? 0 : 1
        border.color: Commons.Color.accent

        Text {
          id: closeLabel
          textFormat: Text.PlainText
          anchors.centerIn: parent
          text: win.dock.styled ? win.dock.tr("done") : win.dock.tr("close") + " (Esc)"
          color: win.dock.styled ? win.dock.onAccent : Commons.Color.popups.text
          font.bold: win.dock.styled
          font.family: win.dock.fontFamily
          font.pixelSize: Commons.Style.fontPx(1)
        }

        MouseArea {
          id: closeMouse
          anchors.fill: parent
          hoverEnabled: true
          onClicked: win.opened = false
        }
      }
    }
  }
}
