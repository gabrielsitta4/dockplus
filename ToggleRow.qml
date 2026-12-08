import QtQuick
import qs.Commons as Commons

Item {
  id: row

  property var dock: null
  property string label: ""
  property string hint: ""
  property bool checked: false

  readonly property bool styled: dock !== null && dock.styled
  readonly property string fontFamily: dock ? dock.fontFamily : Commons.Style.fontFamily

  signal toggled(bool value)

  height: Math.max(labels.implicitHeight, 24)

  Column {
    id: labels
    width: parent.width - 64
    spacing: 3

    Text {
      textFormat: Text.PlainText
      text: row.label
      color: Commons.Color.popups.text
      font.family: row.fontFamily
      font.pixelSize: Commons.Style.fontPx(1)
    }

    Text {
      textFormat: Text.PlainText
      visible: row.hint !== ""
      width: parent.width
      text: row.hint
      color: Commons.Util.alpha(Commons.Color.popups.text, 0.6)
      font.family: row.fontFamily
      font.pixelSize: Commons.Style.fontPx(0.9)
      wrapMode: Text.WordWrap
    }
  }

  Rectangle {
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    width: row.styled ? 36 : 44
    height: row.styled ? 22 : 24
    radius: row.styled ? height / 2 : Math.min(12, Commons.Style.cornerRadius + 2)
    color: row.checked ? Commons.Color.accent : Commons.Util.alpha(Commons.Color.popups.text, 0.2)
    Behavior on color { ColorAnimation { duration: 120 } }

    Rectangle {
      width: row.styled ? 18 : 18
      height: width
      y: (parent.height - height) / 2
      x: row.checked ? parent.width - width - y : y
      radius: row.styled ? width / 2 : Math.min(9, Commons.Style.cornerRadius)
      color: row.styled ? "#ffffff" : Commons.Color.popups.background
      Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    }

    MouseArea {
      anchors.fill: parent
      anchors.margins: -6
      onClicked: row.toggled(!row.checked)
    }
  }
}
