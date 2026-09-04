/****************************************************************************
**
** Copyright (C) 2016 The Qt Company Ltd.
** Contact: https://www.qt.io/licensing/
**
** Copyright 2021-2026 NXP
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
    padding: 0
    Material.elevation: 2
    Material.background: ThemeManager.surfaceColor()

    signal wifiSettingsRequested()
    signal aboutRequested()

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Header
        Pane {
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            Material.elevation: 2

            background: Rectangle {
                color: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Blue)

                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: ThemeManager.nxpOrange }
                    GradientStop { position: 1.0; color: ThemeManager.nxpCyan }
                }
            }

            RowLayout {
                anchors.fill: parent

                Image {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/nxp-logo.svg" : "qrc:/assets/light/nxp-logo.svg"
                    fillMode: Image.PreserveAspectFit
                }

                Label {
                    text: "Menu"
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    color: ThemeManager.theme === Material.Dark ? Material.foreground : Material.backgroundColor
                }
            }
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            ColumnLayout {
                width: parent.width
                spacing: 0

                // Categories Section
                MenuSection {
                    Layout.fillWidth: true
                    title: "Categories"

                    SwipeView {
                        id: view
                        Layout.fillWidth: true
                        Layout.preferredHeight: 400
                        currentIndex: 0
                        interactive: false
                        clip: true

                        // First menu page
                        Item {
                            ListView {
                                id: firstMenuList
                                anchors.fill: parent
                                model: demoqmlmodule.listFirstMenu
                                clip: true

                                delegate: ItemDelegate {
                                    width: ListView.view.width
                                    height: 56

                                    background: Rectangle {
                                        color: parent.hovered ? ThemeManager.borderColor() : "transparent"
                                    }

                                    contentItem: RowLayout {
                                        spacing: 16

                                        Image {
                                            Layout.preferredWidth: 24
                                            Layout.preferredHeight: 24
                                            source: modelData === ThemeManager.navBack ? "../assets/chevron-left-solid.svg" : ""
                                            fillMode: Image.PreserveAspectFit
                                            visible: source != ""
                                        }

                                        Label {
                                            Layout.fillWidth: true
                                            text: modelData
                                            font.pixelSize: 16
                                            elide: Text.ElideRight
                                            color: ThemeManager.textColor()
                                        }

                                        Image {
                                            Layout.preferredWidth: 20
                                            Layout.preferredHeight: 20
                                            source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/chevron-right.svg" : "qrc:/assets/light/chevron-right.svg"
                                            fillMode: Image.PreserveAspectFit
                                            visible: modelData !== ThemeManager.navBack && modelData !== ThemeManager.navAllDemos
                                            opacity: 0.4
                                        }
                                    }

                                    onClicked: {
                                        if (modelData === ThemeManager.navBack) {
                                            drawer.close()
                                        } else if (modelData === ThemeManager.navAllDemos) {
                                            // Clear all filters
                                            demoqmlmodule.firstMenuItem = ""
                                            demoqmlmodule.secondMenuItem = ""
                                            drawer.close()
                                        } else {
                                            // Set category and show second menu
                                            demoqmlmodule.firstMenuItem = modelData
                                            view.currentIndex = 1
                                        }
                                    }
                                }
                            }
                        }

                        // Second menu page
                        Item {
                            ListView {
                                id: secondMenuList
                                anchors.fill: parent
                                model: demoqmlmodule.listSecondMenu
                                clip: true

                                delegate: ItemDelegate {
                                    width: ListView.view.width
                                    height: 56

                                    background: Rectangle {
                                        color: parent.hovered ? ThemeManager.borderColor() : "transparent"
                                    }

                                    contentItem: RowLayout {
                                        spacing: 16

                                        Image {
                                            Layout.preferredWidth: 24
                                            Layout.preferredHeight: 24
                                            source: modelData === ThemeManager.navBack ? "../assets/chevron-left-solid.svg" : ""
                                            fillMode: Image.PreserveAspectFit
                                            visible: source != ""
                                        }

                                        Label {
                                            Layout.fillWidth: true
                                            text: modelData
                                            font.pixelSize: 16
                                            elide: Text.ElideRight
                                            color: ThemeManager.textColor()
                                        }
                                    }

                                    onClicked: {
                                        if (modelData === ThemeManager.navBack) {
                                            // Go back to first menu
                                            view.currentIndex = 0
                                        } else if (modelData === ThemeManager.navAllDemos) {
                                            // Show all demos in this category
                                            demoqmlmodule.secondMenuItem = ""
                                            drawer.close()
                                        } else {
                                            // Filter by subcategory
                                            demoqmlmodule.secondMenuItem = modelData
                                            drawer.close()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: ThemeManager.borderColor()
                }

                // Settings Section
                MenuSection {
                    Layout.fillWidth: true
                    title: "Settings"

                    ItemDelegate {
                        width: parent.width
                        height: 56

                        background: Rectangle {
                            color: parent.hovered ? ThemeManager.borderColor() : "transparent"
                        }

                        contentItem: RowLayout {
                            spacing: 16

                            Image {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/wifi.svg" : "qrc:/assets/light/wifi.svg"
                                fillMode: Image.PreserveAspectFit
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "WiFi Settings"
                                font.pixelSize: 16
                                color: ThemeManager.textColor()
                            }
                        }

                        onClicked: {
                            drawer.close()
                            root.wifiSettingsRequested()
                        }
                    }

                    ItemDelegate {
                        width: parent.width
                        height: 56

                        background: Rectangle {
                            color: "transparent"
                        }

                        contentItem: RowLayout {
                            spacing: 16

                            Image {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/theme.svg" : "qrc:/assets/light/theme.svg"
                                fillMode: Image.PreserveAspectFit
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Dark Mode"
                                font.pixelSize: 16
                                color: ThemeManager.textColor()
                            }

                            Switch {
                                id: darkModeSwitch
                                checked: ThemeManager.theme === Material.Dark
                                onToggled: {
                                    ThemeManager.theme = checked ? Material.Dark : Material.Light
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: ThemeManager.borderColor()
                }

                // About & Help Section
                MenuSection {
                    Layout.fillWidth: true
                    title: "Information"

                    // Ethernet IP address (always shown; "Not connected" when down)
                    RowLayout {
                        width: parent.width
                        Layout.fillWidth: true
                        spacing: 16
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        Layout.topMargin: 8

                        Image {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/web.svg" : "qrc:/assets/light/web.svg"
                            fillMode: Image.PreserveAspectFit
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "Ethernet"
                            font.pixelSize: 15
                            color: ThemeManager.textColor()
                        }

                        Label {
                            text: wifiManager.ethernetAddress !== "" ? wifiManager.ethernetAddress : "Not connected"
                            font.pixelSize: 14
                            font.family: "monospace"
                            color: wifiManager.ethernetAddress !== "" ? ThemeManager.textColor() : ThemeManager.textSecondaryColor()
                        }
                    }

                    // WiFi IP address (always shown; "Not connected" when down)
                    RowLayout {
                        width: parent.width
                        Layout.fillWidth: true
                        spacing: 16
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        Layout.bottomMargin: 8

                        Image {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/wifi.svg" : "qrc:/assets/light/wifi.svg"
                            fillMode: Image.PreserveAspectFit
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "Wi-Fi"
                            font.pixelSize: 15
                            color: ThemeManager.textColor()
                        }

                        Label {
                            text: wifiManager.wifiAddress !== "" ? wifiManager.wifiAddress : "Not connected"
                            font.pixelSize: 14
                            font.family: "monospace"
                            color: wifiManager.wifiAddress !== "" ? ThemeManager.textColor() : ThemeManager.textSecondaryColor()
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: ThemeManager.borderColor()
                    }

                    ItemDelegate {
                        width: parent.width
                        height: 56

                        background: Rectangle {
                            color: parent.hovered ? ThemeManager.borderColor() : "transparent"
                        }

                        contentItem: RowLayout {
                            spacing: 16

                            Image {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/info.svg" : "qrc:/assets/light/info.svg"
                                fillMode: Image.PreserveAspectFit
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "About GoPoint"
                                font.pixelSize: 16
                                color: ThemeManager.textColor()
                            }
                        }

                        onClicked: {
                            drawer.close()
                            root.aboutRequested()
                        }
                    }

                }
            }
        }

        // Footer
        Pane {
            Layout.fillWidth: true

            background: Rectangle {
                color: ThemeManager.theme === Material.Dark ? ThemeManager.darkSurface : Material.color(Material.Grey, Material.Shade100)
            }

            ColumnLayout {
                width: parent.width
                spacing: 8

                Button {
                    Layout.fillWidth: true
                    text: "Quit Application"
                    flat: true
                    Material.foreground: Material.color(Material.Red)

                    contentItem: RowLayout {
                        spacing: 12

                        Image {
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: 20
                            source: ThemeManager.iconPath("exit")
                            fillMode: Image.PreserveAspectFit
                        }


                        Label {
                            text: "Quit Application"
                            color: Material.color(Material.Red)
                        }
                    }

                    onClicked: Qt.quit()
                }
            }
        }
    }
}