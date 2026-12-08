import QtQuick
import qs.Commons as Commons

Item {
  id: chips

  property var dock: null
  property var options: []
  property string current: ""
  property bool stacked: false

  readonly property bool styled: dock !== null && dock.styled
  readonly property bool segmented: styled && !stacked && options.length <= 4
  readonly property string fontFamily: dock ? dock.fontFamily : Commons.Style.fontFamily

  signal chosen(string value)

  implicitHeight: flow.implicitHeight + (segmented ? 4 : 0)

  Rectangle {
    visible: chips.segmented
    anchors.fill: parent
    radius: 8
    color: Commons.Util.alpha(Commons.Color.popups.text, 0.12)
  }

  Flow {
    id: flow
    x: chips.segmented ? 2 : 0
    y: chips.segmented ? 2 : 0
    width: chips.width - x * 2
    spacing: chips.segmented ? 0 : 8

    Repeater {
      model: chips.options.length

      Rectangle {
        id: chip
        required property int index
        readonly property var option: chips.options[index]
        readonly property bool selected: chips.current === option.value

        width: chips.segmented ? flow.width / chips.options.length
          : chips.stacked ? flow.width : chipLabel.implicitWidth + 24
        height: chips.segmented ? 26 : chipLabel.implicitHeight + 14
        radius: chips.segmented ? 6 : chips.styled ? 8 : Commons.Style.cornerRadius
        color: chips.segmented
          ? (selected ? Commons.Util.alpha(Commons.Color.popups.text, 0.24) : "transparent")
          : selected ? Commons.Util.alpha(Commons.Color.accent, 0.22)
          : chipMouse.containsMouse ? Commons.Util.alpha(Commons.Color.popups.text, 0.08) : "transparent"
        border.width: chips.segmented ? 0 : 1
        border.color: selected ? Commons.Color.accent : Commons.Util.alpha(Commons.Color.popups.text, 0.3)

        Text {
          id: chipLabel
          textFormat: Text.PlainText
          x: chips.stacked ? 12 : Math.round((parent.width - width) / 2)
          anchors.verticalCenter: parent.verticalCenter
          width: Math.min(implicitWidth, parent.width - 8)
          elide: Text.ElideRight
          text: chip.option.label
          color: Commons.Color.popups.text
          font.family: chips.fontFamily
          font.pixelSize: chips.segmented ? Commons.Style.fontPx(0.9) : Commons.Style.fontPx(1)
        }

        MouseArea {
          id: chipMouse
          anchors.fill: parent
          hoverEnabled: true
          onClicked: chips.chosen(chip.option.value)
        }
      }
    }
  }
}
