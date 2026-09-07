/****************************************************************************
**
** Copyright (C) 2016 The Qt Company Ltd.
** Contact: https://www.qt.io/licensing/
**
** Copyright 2021, 2024, 2026 NXP
**
** This file is part of the examples of the Qt Toolkit.
**
** $QT_BEGIN_LICENSE:BSD$
** Commercial License Usage
** Licensees holding valid commercial Qt licenses may use this file in
** accordance with the commercial license agreement provided with the
** Software or, alternatively, in accordance with the terms contained in
** a written agreement between you and The Qt Company. For licensing terms
** and conditions see https://www.qt.io/terms-conditions. For further
** information use the contact form at https://www.qt.io/contact-us.
**
** BSD License Usage
** Alternatively, you may use this file under the terms of the BSD license
** as follows:
**
** "Redistribution and use in source and binary forms, with or without
** modification, are permitted provided that the following conditions are
** met:
**   * Redistributions of source code must retain the above copyright
**     notice, this list of conditions and the following disclaimer.
**   * Redistributions in binary form must reproduce the above copyright
**     notice, this list of conditions and the following disclaimer in
**     the documentation and/or other materials provided with the
**     distribution.
**   * Neither the name of The Qt Company Ltd nor the names of its
**     contributors may be used to endorse or promote products derived
**     from this software without specific prior written permission.
**
**
** THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
** "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
** LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
** A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
** OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
** SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
** LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
** DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
** THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
** (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
** OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE."
**
** $QT_END_LICENSE$
**
****************************************************************************/
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import com.nxp.theme 1.0

Pane {
    id: root

    property int currentSel: -1
    signal menuButtonClicked()
    signal demoDoubleClicked(string executable)

    // Convert a stored image path into a URL usable by Image.source.
    function toImageUrl(path) {
        if (!path || path === "")
            return ""
        return path.startsWith("/") ? "file://" + path : path
    }

    Connections {
        target: demoqmlmodule.filteredDemosModel
        function onCountChanged() {
            root.currentSel = -1
            gridView.currentIndex = -1
        }
    }

    Material.elevation: 1
    Material.background: ThemeManager.surfaceColor()
    padding: 16

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        // Header with menu button and search
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ToolButton {
                icon.source: "../assets/bars-solid.svg"
                icon.width: 24
                icon.height: 24
                icon.color: ThemeManager.iconColor()
                onClicked: root.menuButtonClicked()

                ToolTip.visible: hovered
                ToolTip.text: "Menu"
                ToolTip.delay: 500
            }

            Label {
                text: "Demos"
                font.pixelSize: 24
                font.weight: Font.Bold
                color: ThemeManager.textColor()
            }

            Item { Layout.fillWidth: true }

            // Search field
            TextField {
                id: searchField
                Layout.preferredWidth: 250
                placeholderText: "Search demos..."
                leftPadding: 40
                color: ThemeManager.textColor()
                visible: false

                // One-way binding from model; user edits go back via onTextEdited only
                onTextEdited: {
                    demoqmlmodule.filteredDemosModel.searchText = text
                }
                Binding {
                    target: searchField
                    property: "text"
                    value: demoqmlmodule.filteredDemosModel.searchText
                    when: !searchField.activeFocus
                }

                background: Rectangle {
                    color: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Grey, Material.Shade100)
                    radius: 20
                    border.color: searchField.activeFocus ? ThemeManager.accentBlue : ThemeManager.borderColor()
                    border.width: searchField.activeFocus ? 2 : 1

                    Behavior on border.color {
                        ColorAnimation { duration: 150 }
                    }

                    Image {
                        source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/search.svg" : "qrc:/assets/light/search.svg"
                        width: 20
                        height: 20
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: 0.6
                    }

                    // Clear button
                    ToolButton {
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchField.text !== ""
                        width: 32
                        height: 32

                        contentItem: Label {
                            text: "✕"
                            color: ThemeManager.textSecondaryColor()
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: searchField.text = ""
                    }
                }
            }
        }

        // Active filters display
        Flow {
            Layout.fillWidth: true
            spacing: 8
            visible: searchField.text !== "" ||
                    (demoqmlmodule.firstMenuItem !== "" && demoqmlmodule.firstMenuItem !== ThemeManager.navBack && demoqmlmodule.firstMenuItem !== ThemeManager.navAllDemos) ||
                    (demoqmlmodule.secondMenuItem !== "" && demoqmlmodule.secondMenuItem !== ThemeManager.navBack && demoqmlmodule.secondMenuItem !== ThemeManager.navAllDemos)

            Label {
                text: "Active filters:"
                font.pixelSize: 12
                color: ThemeManager.textSecondaryColor()
            }

            // Search filter chip
            Rectangle {
                visible: searchField.text !== ""
                height: 28
                width: searchChipLabel.implicitWidth + clearSearchBtn.width + 16
                radius: 14
                color: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Blue, Material.Shade50)
                border.color: ThemeManager.accentBlue
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 4

                    Label {
                        id: searchChipLabel
                        text: "Search: " + searchField.text
                        font.pixelSize: 11
                        color: ThemeManager.textColor()
                        Layout.leftMargin: 8
                    }

                    ToolButton {
                        id: clearSearchBtn
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20

                        contentItem: Label {
                            text: "✕"
                            font.pixelSize: 10
                            color: ThemeManager.textSecondaryColor()
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: searchField.text = ""
                    }
                }
            }

            // Category filter chip
            Rectangle {
                visible: demoqmlmodule.firstMenuItem !== "" &&
                        demoqmlmodule.firstMenuItem !== ThemeManager.navBack &&
                        demoqmlmodule.firstMenuItem !== ThemeManager.navAllDemos
                height: 28
                width: categoryChipLabel.implicitWidth + clearCatBtn.width + 16
                radius: 14
                color: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Purple, Material.Shade50)
                border.color: ThemeManager.accentPurple
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 4

                    Label {
                        id: categoryChipLabel
                        text: "Category: " + demoqmlmodule.firstMenuItem
                        font.pixelSize: 11
                        color: ThemeManager.textColor()
                        Layout.leftMargin: 8
                    }

                    ToolButton {
                        id: clearCatBtn
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20

                        contentItem: Label {
                            text: "✕"
                            font.pixelSize: 10
                            color: ThemeManager.textSecondaryColor()
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            demoqmlmodule.firstMenuItem = ""
                            demoqmlmodule.secondMenuItem = ""
                        }
                    }
                }
            }

            // Clear all button
            Button {
                text: "Clear all"
                flat: true
                font.pixelSize: 11
                height: 28

                onClicked: {
                    searchField.text = ""
                    demoqmlmodule.firstMenuItem = ""
                    demoqmlmodule.secondMenuItem = ""
                }
            }
        }

        // Results count
        Label {
            text: demoqmlmodule.filteredDemosModel.count + " demo" +
                  (demoqmlmodule.filteredDemosModel.count !== 1 ? "s" : "")
            font.pixelSize: 13
            color: ThemeManager.textSecondaryColor()
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            GridView {
                id: gridView
                cellWidth: width / Math.max(1, Math.floor(width / 180))
                cellHeight: cellWidth * 1.3

                // Use the FILTERED model!
                model: demoqmlmodule.filteredDemosModel

                // Empty state
                Label {
                    anchors.centerIn: parent
                    visible: gridView.count === 0
                    text: {
                        if (searchField.text !== "") {
                            return "No demos found for \"" + searchField.text + "\""
                        } else if (demoqmlmodule.firstMenuItem !== "" &&
                                  demoqmlmodule.firstMenuItem !== ThemeManager.navBack &&
                                  demoqmlmodule.firstMenuItem !== ThemeManager.navAllDemos) {
                            return "No demos in this category"
                        }
                        return "No demos available"
                    }
                    font.pixelSize: 16
                    color: ThemeManager.textSecondaryColor()
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width * 0.8
                }

                delegate: ItemDelegate {
                    width: gridView.cellWidth - 12
                    height: gridView.cellHeight - 12

                    Material.elevation: hovered ? 4 : 2

                    Behavior on Material.elevation {
                        NumberAnimation { duration: 200 }
                    }

                    background: Rectangle {
                        color: GridView.isCurrentItem ?
                            (ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Blue, Material.Shade50)) :
                            (ThemeManager.theme === Material.Dark ? ThemeManager.darkSurface : "white")
                        radius: 8
                        border.color: ThemeManager.borderColor()
                        border.width: 1

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }
                    }

                    contentItem: ColumnLayout {
                        spacing: 8

                        Image {
                            id: gridImage
                            Layout.fillWidth: true
                            Layout.preferredHeight: width * 0.75
                            Layout.margins: 8
                            property int themeState: ThemeManager.theme
                            property var candidates: {
                                var list = []
                                if (model.screenshot && model.screenshot !== "")
                                    list.push(model.screenshot)
                                if (model.icon && model.icon !== "") {
                                    var themed = ThemeManager.themedDemoIconUrl(model.icon)
                                    list.push(themed !== "" ? themed : model.icon)
                                }
                                return list
                            }

                            property int candidateIndex: 0
                            source: candidateIndex < candidates.length
                                    ? root.toImageUrl(candidates[candidateIndex])
                                    : ""
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: true

                            property bool showingIcon: candidateIndex < candidates.length &&
                                                       model.screenshot !== candidates[candidateIndex] &&
                                                       candidates[candidateIndex].indexOf("qrc:/") !== 0


                            // If the current candidate fails to load, advance to the next one
                            onStatusChanged: {
                                if (status === Image.Error &&
                                    candidateIndex < candidates.length - 1) {
                                    candidateIndex++
                                }
                            }

                            // Light backing panel shown behind a monochrome icon so
                            // the black silhouette is visible in dark mode.
                            Rectangle {
                                anchors.fill: parent
                                color: "#F0F2F5"
                                radius: 8
                                visible: gridImage.status === Image.Ready && gridImage.showingIcon
                                z: -1
                            }

                            Rectangle {
                                anchors.fill: parent
                                color: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Grey, Material.Shade100)
                                radius: 4
                                visible: parent.status !== Image.Ready
                                z: -1


                                Image {
                                    anchors.centerIn: parent
                                    width: 48
                                    height: 48
                                    source: "qrc:/assets/cube-solid.svg"
                                    fillMode: Image.PreserveAspectFit
                                    opacity: 0.4
                                }
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            Layout.margins: 8
                            text: model.name || ""
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            horizontalAlignment: Text.AlignHCenter
                            color: ThemeManager.textColor()
                        }
                    }

                    onClicked: {
                        root.currentSel = index
                        gridView.currentIndex = index
                    }

                    // Double-click selects the item and triggers demo launch
                    onDoubleClicked: {
                        root.currentSel = index
                        gridView.currentIndex = index
                        root.demoDoubleClicked(model.executable || "")
                    }
                }
            }
        }
    }
}