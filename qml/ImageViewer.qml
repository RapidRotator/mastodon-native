/*
 * Full-screen image viewer.
 * Shows an attached image enlarged, with pinch-to-zoom.
 */
import QtQuick 2.7
import Ubuntu.Components 1.3

Page {
    id: imageViewer

    property string imageUrl: ""
    property real zoom: 1.0

    header: PageHeader {
        id: pageHeader
        title: i18n.tr("Image")
    }

    // Dark background so the image stands out
    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    Flickable {
        id: flick
        anchors {
            top: pageHeader.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        contentWidth: imageContainer.width
        contentHeight: imageContainer.height
        clip: true

        Item {
            id: imageContainer
            width: flick.width * imageViewer.zoom
            height: flick.height * imageViewer.zoom

            Image {
                id: fullImage
                anchors.centerIn: parent
                source: imageViewer.imageUrl
                fillMode: Image.PreserveAspectFit
                width: flick.width
                height: flick.height
                scale: imageViewer.zoom
                asynchronous: true
            }

            // Keep the image point under the pinch center in place while zooming.
            PinchArea {
                anchors.fill: parent
                property real startZoom: 1.0
                property point previousCenter

                onPinchStarted: {
                    startZoom = imageViewer.zoom;
                    previousCenter = mapToItem(flick, pinch.center.x, pinch.center.y);
                }
                onPinchUpdated: {
                    var center = mapToItem(flick, pinch.center.x, pinch.center.y);
                    var newZoom = Math.max(1.0, Math.min(4.0, startZoom * pinch.scale));
                    var ratio = newZoom / imageViewer.zoom;
                    var x = (flick.contentX + previousCenter.x) * ratio - center.x;
                    var y = (flick.contentY + previousCenter.y) * ratio - center.y;
                    imageViewer.zoom = newZoom;
                    flick.contentX = Math.max(0, Math.min(flick.contentWidth - flick.width, x));
                    flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, y));
                    previousCenter = center;
                }
            }
        }

        ActivityIndicator {
            anchors.centerIn: parent
            running: fullImage.status === Image.Loading
        }
    }
}
