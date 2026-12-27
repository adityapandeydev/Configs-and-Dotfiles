import QtQuick
import qs.common

// A rounded group of bar items.
Rectangle {
    default property alias content: row.data
    height: 30; width: row.width + 4; radius: 15
    color: Theme.raised
    Row { id: row; x: 2; y: 2; spacing: 2 }
}
