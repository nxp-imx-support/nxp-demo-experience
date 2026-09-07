/****************************************************************************
**
** Copyright (C) 2016 The Qt Company Ltd.
** Contact: https://www.qt.io/licensing/
**
** Copyright 2021, 2023, 2026 NXP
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

    property int currentSel: 0
    property var demoModel: null

    // Convert a stored image path into a URL usable by Image.source.
    function toImageUrl(path) {
        if (!path || path === "")
            return ""
        return path.startsWith("/") ? "file://" + path : path
    }

    // Get current demo from model using rowCount and data methods
    readonly property var currentDemo: getCurrentDemo()

    function getCurrentDemo() {
        var model = demoqmlmodule.filteredDemosModel
        if (!demoModel || currentSel < 0 || currentSel >= demoModel.rowCount()) {
            return null
        }

        var index = demoModel.index(currentSel, 0)
        return {
            name: demoModel.data(index, 257), // NameRole
            firstmenu: demoModel.data(index, 258), // FirstmenuRole
            secondmenu: demoModel.data(index, 259), // SecondmenuRole
            executable: demoModel.data(index, 260), // ExecutableRole
            source: demoModel.data(index, 261), // SourceRole
            icon: demoModel.data(index, 262), // IconRole
            screenshot: demoModel.data(index, 263), // ScreenshotRole
            compatible: demoModel.data(index, 264), // CompatibleRole
            description: demoModel.data(index, 265) // DescriptionRole
        }
    }

    Material.elevation: 0
    Material.background: ThemeManager.surfaceColor()
    padding: 24


    StackLayout {
        anchors.fill: parent
        currentIndex: currentDemo ? 1 : 0  // 0 = ZeroState, 1 = DemoDetails

        // ─────────────────────────────────────────────────────
        // INDEX 0: Zero State View (No demo selected)
        // ─────────────────────────────────────────────────────
        ZeroStateView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            onBrowseCategoriesClicked: {
                root.browseCategoriesRequested()
            }
        }

        // ─────────────────────────────────────────────────────
        // INDEX 1: Demo Details View (Demo selected)
        // ─────────────────────────────────────────────────────
        Pane {
            id: detailsPane
            Layout.fillWidth: true
            Layout.fillHeight: true
            padding: 24
            Material.background: ThemeManager.surfaceColor()
            readonly property real imageRatio: 0.6

            ColumnLayout {
                anchors.fill: parent
                spacing: 16

                // Screenshot (hero)
                Image {
                    id: detailsImage
                    Layout.fillWidth: true
                    Layout.preferredHeight: detailsPane.availableHeight * detailsPane.imageRatio

                    // Include the current theme so the icon variant is
                    // re-evaluated when the user toggles light/dark.
                    property int themeState: ThemeManager.theme
                    property var candidates: {
                        var list = []
                        if (currentDemo && currentDemo.screenshot && currentDemo.screenshot !== "")
                            list.push(currentDemo.screenshot)
                        if (currentDemo && currentDemo.icon && currentDemo.icon !== "") {
                            // Prefer a theme-aware bundled variant of the demo icon
                            // when one is shipped in assets.
                            var themed = ThemeManager.themedDemoIconUrl(currentDemo.icon)
                            list.push(themed !== "" ? themed : currentDemo.icon)
                        }
                        return list
                    }
                    property int candidateIndex: 0
                    property bool showingIcon: candidateIndex < candidates.length &&
                                               (!currentDemo || currentDemo.screenshot !== candidates[candidateIndex]) &&
                                               candidates[candidateIndex].indexOf("qrc:/") !== 0


                    onCandidatesChanged: candidateIndex = 0
                    source: candidateIndex < candidates.length
                            ? root.toImageUrl(candidates[candidateIndex])
                            : ""
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true

                    // Advance to the next candidate if the current one fails.
                    onStatusChanged: {
                        if (status === Image.Error &&
                            candidateIndex < candidates.length - 1) {
                            candidateIndex++
                        }
                    }

                    // Light backing panel shown behind a monochrome icon so the
                    // black silhouette is visible in dark mode.
                    Rectangle {
                        anchors.fill: parent
                        color: "#F0F2F5"
                        radius: 8
                        visible: detailsImage.status === Image.Ready && detailsImage.showingIcon
                        z: -1
                    }

                    Rectangle {

                        anchors.fill: parent
                        color: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Grey, Material.Shade200)
                        radius: 8
                        visible: parent.status !== Image.Ready
                        z: -1
                        border.color: ThemeManager.borderColor()
                        border.width: 1

                        // Placeholder when screenshot is not available
                        Label {
                            anchors.centerIn: parent
                            text: "No Preview Available"
                            font.pixelSize: 18
                            color: ThemeManager.textSecondaryColor()
                            visible: parent.visible
                        }
                    }
                }

                // Textual content fills the remaining ~55% and scrolls on its own.
                ScrollView {
                    id: detailsScroll
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentWidth: availableWidth
                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                    ColumnLayout {
                        // Bind width to the ScrollView's available width so text
                        // wraps correctly and never overflows horizontally.
                        width: detailsScroll.availableWidth
                        spacing: 12

                        // Title
                        Label {
                            Layout.fillWidth: true
                            text: currentDemo ? (currentDemo.name || "Select a demo") : "Select a demo"
                            font.pixelSize: 28
                            font.weight: Font.Bold
                            wrapMode: Text.Wrap
                            color: ThemeManager.textColor()
                        }

                        // Description
                        Label {
                            Layout.fillWidth: true
                            text: currentDemo ? (currentDemo.description || "") : ""
                            font.pixelSize: 16
                            wrapMode: Text.Wrap
                            color: ThemeManager.textSecondaryColor()
                            visible: text !== ""
                        }

                        // Metadata
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: 16
                            rowSpacing: 12
                            visible: currentDemo !== null

                            Label {
                                text: "Category:"
                                font.weight: Font.Medium
                                color: ThemeManager.textColor()
                            }
                            Label {
                                text: currentDemo ? (currentDemo.firstmenu || "") : ""
                                color: ThemeManager.textSecondaryColor()
                            }

                            Label {
                                text: "Sub-category:"
                                font.weight: Font.Medium
                                color: ThemeManager.textColor()
                            }
                            Label {
                                text: currentDemo ? (currentDemo.secondmenu || "") : ""
                                color: ThemeManager.textSecondaryColor()
                            }

                            Label {
                                text: "Compatible:"
                                font.weight: Font.Medium
                                color: ThemeManager.textColor()
                            }
                            Label {
                                text: currentDemo ? (currentDemo.compatible || "") : ""
                                color: ThemeManager.textSecondaryColor()
                            }
                        }

                        // Action buttons
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12
                            visible: currentDemo !== null

                            Button {
                                text: processManager ? processManager.demoButtonText : "Run Demo"
                                Material.background: ThemeManager.theme === Material.Dark
                                                     ? ThemeManager.accentBlue
                                                     : ThemeManager.lightText
                                Material.foreground: "white"
                                font.pixelSize: 16
                                padding: 12
                                enabled: processManager !== null && currentDemo !== null


                                onClicked: {
                                    if (processManager && currentDemo) {
                                        processManager.demoButtonClick(currentDemo.executable || "")
                                    }
                                }
                            }

                            Button {
                                text: "View Source"
                                flat: true
                                visible: currentDemo && currentDemo.source && currentDemo.source !== ""
                                icon.source: "qrc:/assets/light/web.svg"
                                icon.width: 18
                                icon.height: 18
                                icon.color: ThemeManager.iconColor()
                                Material.foreground: ThemeManager.textColor()

                                onClicked: {
                                    if (currentDemo && currentDemo.source) {
                                        Qt.openUrlExternally(currentDemo.source)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

    }
}