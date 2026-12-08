import QtQuick
import qs.Commons as Commons

Column {
  id: row

  property var dock: null
  property string label: ""
  property var options: []
  property string current: ""
  property bool stacked: false

  signal chosen(string value)

  spacing: 10

  Text {
    textFormat: Text.PlainText
    text: row.label
    color: Commons.Color.popups.text
    font.family: row.dock ? row.dock.fontFamily : Commons.Style.fontFamily
    font.pixelSize: Commons.Style.fontPx(1)
  }

  ChoiceChips {
    width: parent.width
    dock: row.dock
    options: row.options
    current: row.current
    stacked: row.stacked
    onChosen: function(value) { row.chosen(value) }
  }
}
