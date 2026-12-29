/*
 * The quoted toot, shown as a card inside the toot that quotes it (and as
 * a preview while writing a quote).
 *
 * 'quoteJson' is built by TimelineView.quoteJsonOf(); it is JSON because a
 * ListModel can't hold nested objects. Quotes the server doesn't let us
 * show (pending, revoked, deleted…) become a one-line explanation.
 */
import QtQuick 2.7
import Ubuntu.Components 1.3
import "TootFormat.js" as Fmt

Rectangle {
    id: card

    property string quoteJson: ""
    // Preview while composing: shortened, and nothing is tappable
    property bool compact: false

    readonly property var quote: quoteJson !== "" ? JSON.parse(quoteJson) : null
    readonly property bool available: quote !== null && quote.state === "accepted"
    readonly property var thumbs: available && quote.mediaUrls !== ""
                                  ? quote.mediaUrls.split("|") : []

    // All images of the quoted toot, and which of them was tapped
    signal imageTapped(var imageUrls, int imageIndex)
    signal videoTapped(string videoUrl)
    signal linkClicked(string url)
    signal authorTapped(string accountId)

    visible: quote !== null
    height: content.height + units.gu(2)
    radius: units.gu(1)
    color: "transparent"
    border.width: units.dp(1)
    border.color: theme.palette.normal.base

    Column {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: units.gu(1)
        }
        spacing: units.gu(0.75)

        Label {
            visible: !card.available
            width: parent.width
            wrapMode: Text.WordWrap
            textSize: Label.Small
            color: theme.palette.normal.backgroundSecondaryText
            text: card.quote !== null && card.quote.state === "pending"
                  ? i18n.tr("Waiting for the author to approve this quote.")
                  : i18n.tr("The quoted post isn't available.")
        }

        // Author (opens the profile)
        AbstractButton {
            visible: card.available
            width: parent.width
            height: units.gu(4)
            onClicked: if (!card.compact) card.authorTapped(card.quote.accountId)

            UbuntuShape {
                id: avatar
                width: units.gu(3.5)
                height: units.gu(3.5)
                anchors.verticalCenter: parent.verticalCenter
                radius: "small"
                backgroundColor: theme.palette.normal.base
                sourceFillMode: UbuntuShape.PreserveAspectCrop
                source: Image {
                    source: card.available ? card.quote.avatarUrl : ""
                    asynchronous: true
                    sourceSize.width: avatar.width
                    sourceSize.height: avatar.height
                }
            }

            Column {
                anchors {
                    left: avatar.right
                    leftMargin: units.gu(1)
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }

                Label {
                    width: parent.width
                    text: card.available ? card.quote.displayName : ""
                    textFormat: Text.StyledText
                    textSize: Label.Small
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Label {
                    width: parent.width
                    text: card.available
                          ? card.quote.username + " · " + card.quote.createdAt : ""
                    textSize: Label.XSmall
                    color: theme.palette.normal.backgroundSecondaryText
                    elide: Text.ElideRight
                }
            }
        }

        Label {
            visible: text !== ""
            width: parent.width
            text: card.available ? card.quote.richText : ""
            textFormat: Text.StyledText
            wrapMode: Text.WordWrap
            textSize: Label.Small
            linkColor: theme.palette.normal.activity
            maximumLineCount: card.compact ? 4 : 10000
            elide: card.compact ? Text.ElideRight : Text.ElideNone
            onLinkActivated: if (!card.compact) card.linkClicked(link)
        }

        // Attachments
        Row {
            id: mediaRow
            visible: card.thumbs.length > 0
            width: parent.width
            spacing: units.gu(0.5)

            Repeater {
                model: card.thumbs

                delegate: UbuntuShape {
                    id: thumb
                    readonly property string videoUrl: card.quote.mediaVideos.split("|")[index] || ""

                    width: (mediaRow.width - mediaRow.spacing * (card.thumbs.length - 1))
                           / card.thumbs.length
                    height: card.compact || card.thumbs.length > 1 ? units.gu(10)
                                                                   : units.gu(20)
                    radius: "small"
                    backgroundColor: theme.palette.normal.base
                    sourceFillMode: UbuntuShape.PreserveAspectCrop
                    source: Image {
                        source: modelData
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: thumb.width
                        sourceSize.height: thumb.height
                    }

                    Rectangle {
                        visible: thumb.videoUrl !== ""
                        anchors.centerIn: parent
                        width: units.gu(5)
                        height: width
                        radius: width / 2
                        color: "#99000000"
                        Icon {
                            anchors.centerIn: parent
                            name: "media-playback-start"
                            width: units.gu(3)
                            height: units.gu(3)
                            color: "white"
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !card.compact
                        onClicked: {
                            if (thumb.videoUrl !== "") {
                                card.videoTapped(thumb.videoUrl);
                            } else {
                                var gallery = Fmt.imageGallery(
                                    card.quote.mediaUrls, card.quote.mediaFull,
                                    card.quote.mediaVideos, index);
                                card.imageTapped(gallery.urls, gallery.index);
                            }
                        }
                    }
                }
            }
        }
    }
}
