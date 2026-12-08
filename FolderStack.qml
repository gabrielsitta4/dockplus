import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import "Logic.js" as Logic

Rectangle {
  id: stack

  property var dock
  property string path: ""

  readonly property int maxFiles: 12
  readonly property int cellWidth: 92
  readonly property int iconSize: 48
  readonly property string thumbnailHome: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/thumbnails/"
  readonly property var thumbnailSizes: ["normal", "large"]
  readonly property int shown: path ? Math.min(files.count, maxFiles) : 0
  readonly property string thumbnailScript: Qt.resolvedUrl("safe-image.py").toString().replace("file://", "")
  property int thumbnailRevision: 0

  onShownChanged: thumbnailTimer.restart()
  onPathChanged: thumbnailTimer.restart()

  function makeThumbnails() {
    var paths = []
    for (var i = 0; i < shown; i++)
      if (files.get(i, "fileIsDir") !== true) paths.push(String(files.get(i, "filePath") || ""))
    paths = paths.filter(function(item) { return item !== "" })
    if (paths.length === 0 || thumbnailer.running) return
    thumbnailer.command = ["python3", thumbnailScript, "thumbnails", thumbnailHome + "large"].concat(paths)
    thumbnailer.running = true
  }

  signal finished()

  function iconSource(name, isDir) {
    var names = Logic.fileIcons(name, isDir)
    for (var i = 0; i < names.length; i++) {
      var found = Quickshell.iconPath(names[i], true)
      if (found) return found
    }
    return ""
  }

  function openFile(filePath) {
    Quickshell.execDetached(["gio", "open", filePath])
    finished()
  }

  width: Math.max(grid.implicitWidth, openRow.implicitWidth) + 16
  height: grid.implicitHeight + openRow.height + 24
  radius: Commons.Style.cornerRadius
  color: Commons.Color.popups.background
  border.width: Math.max(1, Commons.Style.space(2))
  border.color: Commons.Color.popups.border

  Timer {
    id: thumbnailTimer
    interval: 200
    onTriggered: stack.makeThumbnails()
  }

  Process {
    id: thumbnailer
    onExited: stack.thumbnailRevision++
  }

  FolderListModel {
    id: files
    folder: stack.path ? "file://" + stack.path : ""
    sortField: FolderListModel.Time
    showDirsFirst: false
    showDotAndDotDot: false
  }

  Grid {
    id: grid
    x: 8
    y: 8
    columns: Math.max(1, Math.min(4, stack.shown))
    spacing: 4

    Text {
      textFormat: Text.PlainText
      visible: stack.shown === 0
      width: 200
      text: stack.dock.tr("emptyFolder")
      color: Commons.Util.alpha(Commons.Color.popups.text, 0.6)
      font.family: Commons.Style.fontFamily
      font.pixelSize: Commons.Style.fontPx(1)
      horizontalAlignment: Text.AlignHCenter
    }

    Repeater {
      model: stack.shown

      Rectangle {
        id: cell
        required property int index
        readonly property string fileName: files.get(index, "fileName") || ""
        readonly property string filePath: files.get(index, "filePath") || ""
        readonly property bool isDir: files.get(index, "fileIsDir") === true
        readonly property string thumbnailName: isDir || !filePath ? "" : Qt.md5(Logic.fileUri(filePath)) + ".png"
        property int thumbnailAttempt: 0

        Connections {
          target: stack
          function onThumbnailRevisionChanged() {
            if (cell.thumbnailAttempt >= stack.thumbnailSizes.length) cell.thumbnailAttempt = 0
          }
        }

        width: stack.cellWidth
        height: stack.iconSize + cellLabel.implicitHeight + 16
        radius: Commons.Style.cornerRadius
        color: cellMouse.containsMouse ? Commons.Util.alpha(Commons.Color.popups.text, 0.1) : "transparent"

        Image {
          x: Math.round((parent.width - stack.iconSize) / 2)
          y: 6
          width: stack.iconSize
          height: stack.iconSize
          sourceSize: Qt.size(stack.iconSize * 2, stack.iconSize * 2)
          fillMode: Image.PreserveAspectFit
          asynchronous: true
          smooth: true
          source: cell.thumbnailName && cell.thumbnailAttempt < stack.thumbnailSizes.length
            ? "file://" + stack.thumbnailHome + stack.thumbnailSizes[cell.thumbnailAttempt] + "/" + cell.thumbnailName
            : stack.iconSource(cell.fileName, cell.isDir)
          onStatusChanged: if (status === Image.Error && cell.thumbnailName) cell.thumbnailAttempt++
        }

        Text {
          id: cellLabel
          textFormat: Text.PlainText
          x: 4
          y: stack.iconSize + 10
          width: parent.width - 8
          text: cell.fileName
          color: Commons.Color.popups.text
          font.family: Commons.Style.fontFamily
          font.pixelSize: Commons.Style.fontPx(0.85)
          horizontalAlignment: Text.AlignHCenter
          elide: Text.ElideMiddle
          maximumLineCount: 1
        }

        MouseArea {
          id: cellMouse
          anchors.fill: parent
          hoverEnabled: true
          onClicked: stack.openFile(cell.filePath)
        }
      }
    }
  }

  Rectangle {
    id: openRow
    x: 8
    y: grid.y + grid.implicitHeight + 8
    width: parent.width - 16
    height: openLabel.implicitHeight + 14
    implicitWidth: openLabel.implicitWidth + 28
    radius: Commons.Style.cornerRadius
    color: openMouse.containsMouse ? Commons.Util.alpha(Commons.Color.popups.text, 0.1) : "transparent"

    Text {
      id: openLabel
      textFormat: Text.PlainText
      anchors.centerIn: parent
      text: stack.dock.tr("openFolder")
      color: Commons.Color.popups.text
      font.family: Commons.Style.fontFamily
      font.pixelSize: Commons.Style.fontPx(1)
    }

    MouseArea {
      id: openMouse
      anchors.fill: parent
      hoverEnabled: true
      onClicked: stack.openFile(stack.path)
    }
  }
}
