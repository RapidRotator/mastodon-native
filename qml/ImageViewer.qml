/*
 * Full-screen image viewer.
 * Shows the images of a post enlarged, with pinch-to-zoom. Swiping left or
 * right moves to the next or previous image.
 */
import QtQuick 2.7
import Ubuntu.Components 1.3

Page {
    id: imageViewer

    property var imageUrls: []
    // Image to show first
    property int startIndex: 0

    header: PageHeader {
        id: pageHeader
        title: imageUrls.length > 1
               ? i18n.tr("Image") + " " + (gallery.currentIndex + 1) + "/" + imageUrls.length
               : i18n.tr("Image")
    }

    // Dark background so the image stands out
    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    ListView {
        id: gallery
        objectName: "gallery"
        anchors {
            top: pageHeader.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        clip: true
        orientation: ListView.Horizontal
        snapMode: ListView.SnapOneItem
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: 0
        preferredHighlightEnd: width
        highlightMoveDuration: 0
        // Load the neighbours in advance
        cacheBuffer: Math.max(0, width)
        // While zoomed in or pinching, dragging moves the image itself
        interactive: count > 1
                     && !(currentItem && (currentItem.zoom > 1.0 || currentItem.pinching))
        model: imageViewer.imageUrls
        currentIndex: imageViewer.startIndex

        delegate: Flickable {
            id: flick

            property real zoom: 1.0
            readonly property bool pinching: pinchArea.pinch.active

            width: gallery.width
            height: gallery.height
            contentWidth: imageContainer.width
            contentHeight: imageContainer.height
            clip: true

            // Back to the whole image once swiped away
            ListView.onIsCurrentItemChanged: {
                if (!ListView.isCurrentItem) zoom = 1.0;
            }

            Item {
                id: imageContainer
                width: flick.width * flick.zoom
                height: flick.height * flick.zoom

                Image {
                    id: fullImage
                    anchors.centerIn: parent
                    source: modelData
                    fillMode: Image.PreserveAspectFit
                    width: flick.width
                    height: flick.height
                    scale: flick.zoom
                    asynchronous: true
                }

                // Keep the image point under the pinch center in place while zooming.
                PinchArea {
                    id: pinchArea
                    anchors.fill: parent
                    property real startZoom: 1.0
                    property point previousCenter

                    onPinchStarted: {
                        startZoom = flick.zoom;
                        previousCenter = mapToItem(flick, pinch.center.x, pinch.center.y);
                    }
                    onPinchUpdated: {
                        var center = mapToItem(flick, pinch.center.x, pinch.center.y);
                        var newZoom = Math.max(1.0, Math.min(4.0, startZoom * pinch.scale));
                        var ratio = newZoom / flick.zoom;
                        var x = (flick.contentX + previousCenter.x) * ratio - center.x;
                        var y = (flick.contentY + previousCenter.y) * ratio - center.y;
                        flick.zoom = newZoom;
                        flick.contentX = Math.max(0, Math.min(flick.contentWidth - flick.width, x));
                        flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, y));
                        previousCenter = center;
                    }
                    onPinchFinished: {
                        // Almost zoomed out: snap, so that swiping works again
                        if (flick.zoom < 1.05) {
                            flick.zoom = 1.0;
                            flick.contentX = 0;
                            flick.contentY = 0;
                        }
                    }
                }
            }

            ActivityIndicator {
                parent: flick
                anchors.centerIn: parent
                running: fullImage.status === Image.Loading
            }
        }
    }
}
