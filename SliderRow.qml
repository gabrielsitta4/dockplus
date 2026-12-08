import QtQuick
import qs.Commons as Commons

Column {
  id: row

  property var dock: null
  property string label: ""
  property string valueText: ""
  property real ratio: 0

  readonly property bool styled: dock !== null && dock.styled
  readonly property string fontFamily: dock ? dock.fontFamily : Commons.Style.fontFamily

  signal moved(real ratio)

  spacing: 10

  Item {
    width: parent.width
    height: title.implicitHeight

    Text {
      id: title
      textFormat: Text.PlainText
      text: row.label
      color: Commons.Color.popups.text
      font.family: row.fontFamily
      font.pixelSize: Commons.Style.fontPx(1)
    }

    Text {
      textFormat: Text.PlainText
      anchors.right: parent.right
      text: row.valueText
      color: Commons.Util.alpha(Commons.Color.popups.text, 0.6)
      font.family: row.fontFamily
      font.pixelSize: Commons.Style.fontPx(1)
    }
  }

  Item {
    id: track
    width: parent.width
    height: 24

    function apply(position) {
      row.moved(Math.max(0, Math.min(1, position / width)))
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width
      height: 4
      radius: 2
      color: Commons.Util.alpha(Commons.Color.popups.text, 0.2)

      Rectangle {
        width: Math.round(parent.width * row.ratio)
        height: parent.height
        radius: 2
        color: Commons.Color.accent
      }
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      x: Math.round((parent.width - width) * row.ratio)
      width: row.styled ? 20 : 16
      height: width
      radius: row.styled ? width / 2 : Math.min(8, Commons.Style.cornerRadius + 2)
      color: row.styled ? "#ffffff" : Commons.Color.accent
      border.width: row.styled ? 1 : 0
      border.color: Commons.Util.alpha("#000000", 0.2)
    }

    MouseArea {
      anchors.fill: parent
      onPressed: function(event) { track.apply(event.x) }
      onPositionChanged: function(event) { if (pressed) track.apply(event.x) }
    }
  }
}
