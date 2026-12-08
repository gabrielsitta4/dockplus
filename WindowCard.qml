import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons as Commons

Rectangle {
  id: card

  property var dock
  property var toplevel
  property int cardWidth: 200
  property bool selected: false
  property bool showMinimizedState: true

  readonly property int thumbHeight: Math.round(cardWidth * 0.6)
  readonly property bool minimized: toplevel ? dock.isMinimized(toplevel) : false
  readonly property bool dimmed: minimized && showMinimizedState
  readonly property bool hovered: cardMouse.containsMouse || closeMouse.containsMouse
  readonly property string appId: toplevel ? dock.appIdOf(toplevel) : ""

  signal picked()
  signal closeRequested()

  width: cardWidth
  height: thumbHeight + cardTitle.implicitHeight + 18
  radius: card.dock.radius(12)
  color: hovered || selected ? Commons.Util.alpha(Commons.Color.popups.text, 0.1) : "transparent"
  border.width: selected ? 2 : (toplevel && toplevel.activated ? 1 : 0)
  border.color: Commons.Color.accent

  Item {
    id: thumbBox
    x: 6
    y: 6
    width: parent.width - 12
    height: card.thumbHeight

    ScreencopyView {
      id: thumb
      anchors.centerIn: parent
      opacity: card.dimmed ? 0.45 : 1
      captureSource: card.toplevel ? card.toplevel.wayland : null
      live: true
      constraintSize: Qt.size(thumbBox.width, thumbBox.height)
    }

    Image {
      anchors.centerIn: parent
      visible: !thumb.hasContent
      width: 48
      height: 48
      sourceSize: Qt.size(48, 48)
      source: card.dock.iconFor(card.appId, card.dock.entryFor(card.appId))
    }
  }

  Rectangle {
    visible: card.dimmed
    x: 10
    y: 10
    width: badge.implicitWidth + 10
    height: badge.implicitHeight + 4
    radius: card.dock.styled ? height / 2 : Commons.Style.cornerRadius
    color: card.dock.styled ? Commons.Util.alpha(Commons.Color.popups.text, 0.3) : Commons.Color.popups.background
    border.width: card.dock.styled ? 0 : 1
    border.color: Commons.Util.alpha(Commons.Color.popups.text, 0.4)

    Text {
      id: badge
      textFormat: Text.PlainText
      anchors.centerIn: parent
      text: card.dock.tr("minimized")
      color: Commons.Color.popups.text
      font.family: card.dock.fontFamily
      font.pixelSize: Commons.Style.fontPx(0.8)
    }
  }

  Text {
    id: cardTitle
    textFormat: Text.PlainText
    x: 6
    y: thumbBox.y + thumbBox.height + 6
    width: parent.width - 12
    text: card.toplevel ? card.toplevel.title || "" : ""
    color: card.dock.styled && !(card.toplevel && card.toplevel.activated) ? Commons.Util.alpha(Commons.Color.popups.text, 0.6) : Commons.Color.popups.text
    font.family: card.dock.fontFamily
    font.pixelSize: Commons.Style.fontPx(0.9)
    elide: Text.ElideRight
    maximumLineCount: 1
    horizontalAlignment: Text.AlignHCenter
  }

  MouseArea {
    id: cardMouse
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: function(event) {
      if (event.button === Qt.MiddleButton) card.closeRequested()
      else card.picked()
    }
  }

  Rectangle {
    visible: card.hovered
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.margins: 8
    width: 20
    height: 20
    radius: card.dock.styled ? width / 2 : Math.min(10, Commons.Style.cornerRadius + 2)
    color: closeMouse.containsMouse ? Commons.Color.urgent : Commons.Color.popups.background
    border.width: card.dock.styled ? 0 : 1
    border.color: Commons.Util.alpha(Commons.Color.popups.text, 0.4)

    Text {
      textFormat: Text.PlainText
      anchors.centerIn: parent
      text: "×"
      color: Commons.Color.popups.text
      font.family: card.dock.fontFamily
      font.pixelSize: Commons.Style.fontPx(1.1)
    }

    MouseArea {
      id: closeMouse
      anchors.fill: parent
      hoverEnabled: true
      onClicked: card.closeRequested()
    }
  }
}
