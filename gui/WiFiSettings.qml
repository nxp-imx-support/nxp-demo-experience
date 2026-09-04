/****************************************************************************
**
** Copyright (C) 2016 The Qt Company Ltd.
** Contact: https://www.qt.io/licensing/
**
** Copyright 2026 NXP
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

Dialog {
    id: root

    title: "WiFi Settings"
    modal: true
    standardButtons: Dialog.NoButton

    width: Math.min(parent.width * 0.9, 500)
    height: Math.min(parent.height * 0.8, 600)

    anchors.centerIn: parent

    Material.background: ThemeManager.surfaceColor()

    background: Rectangle {
        color: ThemeManager.surfaceColor()
        radius: 8
        border.color: ThemeManager.borderColor()
        border.width: 1
    }

    onOpened: {}

    // Helper function - Map signal strength (0-4) to 3 icon levels
    function getSignalIcon(strength) {
        var theme = ThemeManager.theme === Material.Dark ? "dark" : "light"

        // Map 0-4 to low/medium/high
        if (strength >= 3) {
            return "qrc:/assets/" + theme + "/wifi-high.svg"    // Excellent/Good = 3 bars
        } else if (strength >= 2) {
            return "qrc:/assets/" + theme + "/wifi-medium.svg"  // Fair = 2 bars
        } else {
            return "qrc:/assets/" + theme + "/wifi-low.svg"     // Weak/Poor = 1 bar
        }
    }

    function getSignalText(strength) {
        switch(strength) {
            case 4: return "Excellent"
            case 3: return "Good"
            case 2: return "Fair"
            case 1: return "Weak"
            default: return "Poor"
        }
    }

    // Password dialog
    Dialog {
        id: passwordDialog
        title: "Connect to Network"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel

        property string targetSsid: ""

        anchors.centerIn: parent

        Material.background: ThemeManager.surfaceColor()

        background: Rectangle {
            color: ThemeManager.surfaceColor()
            radius: 8
            border.color: ThemeManager.borderColor()
            border.width: 1
        }

        ColumnLayout {
            spacing: 16

            Label {
                text: passwordDialog.targetSsid
                font.weight: Font.Medium
                font.pixelSize: 16
                color: ThemeManager.textColor()
            }

            TextField {
                id: passwordField
                Layout.fillWidth: true
                Layout.preferredWidth: 300
                placeholderText: "Enter password"
                echoMode: showPasswordCheck.checked ? TextInput.Normal : TextInput.Password
                color: ThemeManager.textColor()

                background: Rectangle {
                    color: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : "white"
                    border.color: passwordField.activeFocus ? ThemeManager.accentBlue : ThemeManager.borderColor()
                    border.width: 1
                    radius: 4
                }

                Keys.onReturnPressed: passwordDialog.accept()
                Component.onCompleted: forceActiveFocus()
            }

            CheckBox {
                id: showPasswordCheck
                text: "Show password"
                checked: false
            }
        }

        onOpened: {
            showPasswordCheck.checked = false
            passwordField.text = ""
        }

        onAccepted: {
            wifiManager.connectToNetwork(targetSsid, passwordField.text)
            passwordField.text = ""
            showPasswordCheck.checked = false
        }

        onRejected: {
            passwordField.text = ""
            showPasswordCheck.checked = false
        }

    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        // Error message only
        Label {
            Layout.fillWidth: true
            text: wifiManager.statusMessage
            font.pixelSize: 13
            color: Material.color(Material.Red)
            wrapMode: Text.WordWrap
            visible: text !== "" && (text.toLowerCase().includes("error") ||
                                    text.toLowerCase().includes("failed"))
        }

        // Current connection info
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 70
            visible: wifiManager.currentSsid !== "" && !wifiManager.connecting
            color: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Blue, Material.Shade50)
            radius: 8
            border.color: ThemeManager.accentBlue
            border.width: 2

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Label {
                        text: "Connected to: " + wifiManager.currentSsid
                        font.pixelSize: 16
                        font.weight: Font.Bold
                        color: ThemeManager.textColor()
                    }

                    Label {
                        text: "IP: " + (wifiManager.ipAddress || "Obtaining...")
                        font.pixelSize: 13
                        color: ThemeManager.textSecondaryColor()
                    }
                }

                Button {
                    text: "Disconnect"
                    flat: true
                    Material.foreground: Material.color(Material.Red)
                    onClicked: wifiManager.disconnectNetwork()
                }
            }
        }

        // Networks List Header
        Label {
            text: "Available Networks"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: ThemeManager.textColor()
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: ThemeManager.borderColor()
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            ListView {
                id: networksList
                model: wifiManager.networksModel
                spacing: 2

                // Empty state
                Label {
                    anchors.centerIn: parent
                    visible: networksList.count === 0 && !wifiManager.scanning && !wifiManager.connecting
                    text: "No networks found\nClick 'Scan' to search"
                    font.pixelSize: 14
                    opacity: 0.6
                    color: ThemeManager.textSecondaryColor()
                    horizontalAlignment: Text.AlignHCenter
                }

                // Scanning indicator
                Column {
                    anchors.centerIn: parent
                    visible: wifiManager.scanning
                    spacing: 12

                    BusyIndicator {
                        anchors.horizontalCenter: parent.horizontalCenter
                        running: true
                    }
                }

                // Connecting indicator
                Column {
                    anchors.centerIn: parent
                    visible: wifiManager.connecting
                    spacing: 12

                    BusyIndicator {
                        anchors.horizontalCenter: parent.horizontalCenter
                        running: true
                    }
                }

                delegate: ItemDelegate {
                    width: ListView.view.width
                    height: 64
                    enabled: !wifiManager.connecting && !wifiManager.scanning

                    background: Rectangle {
                        color: {
                            if (model.connected) {
                                return ThemeManager.theme === Material.Dark ?
                                    Qt.rgba(0.13, 0.59, 1, 0.1) :
                                    Material.color(Material.Blue, Material.Shade50)
                            }
                            return parent.hovered ? ThemeManager.borderColor() : "transparent"
                        }
                        radius: 4
                        border.color: model.connected ? ThemeManager.accentBlue : "transparent"
                        border.width: model.connected ? 1 : 0

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }
                    }

                    contentItem: RowLayout {
                        spacing: 12

                        // Signal strength icon
                        Image {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            source: getSignalIcon(model.signal)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            antialiasing: true
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            RowLayout {
                                spacing: 8

                                Label {
                                    text: model.ssid
                                    font.pixelSize: 16
                                    font.weight: Font.Medium
                                    color: ThemeManager.textColor()
                                }

                                // Lock icon for secured networks
                                Image {
                                    Layout.preferredWidth: 14
                                    Layout.preferredHeight: 14
                                    source: ThemeManager.theme === Material.Dark ? "qrc:/assets/dark/lock.svg" : "qrc:/assets/light/lock.svg"
                                    visible: model.secured
                                    opacity: 0.6
                                }
                            }

                            Label {
                                text: {
                                    if (model.connected) {
                                        return "Connected • " + getSignalText(model.signal)
                                    } else if (model.secured) {
                                        return "Secured • " + getSignalText(model.signal)
                                    } else {
                                        return "Open • " + getSignalText(model.signal)
                                    }
                                }
                                font.pixelSize: 12
                                color: model.connected ? Material.color(Material.Green) : ThemeManager.textSecondaryColor()
                            }
                        }
                    }

                    onClicked: {
                        if (model.connected) {
                            // If already connected, disconnect
                            wifiManager.disconnectNetwork()
                        } else {
                            // Connect to network
                            if (model.secured) {
                                passwordDialog.targetSsid = model.ssid
                                passwordDialog.open()
                            } else {
                                wifiManager.connectToNetwork(model.ssid, "")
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

        // Bottom row: Scan and Close buttons
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Button {
                Layout.fillWidth: true
                text: wifiManager.scanning ? "Scanning..." : "Scan Networks"
                enabled: !wifiManager.scanning && !wifiManager.connecting
                flat: true

                Material.background: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Grey, Material.Shade100)
                Material.foreground: ThemeManager.accentBlue

                onClicked: wifiManager.scanNetworks()
            }

            Button {
                Layout.fillWidth: true
                text: "Close"
                flat: true

                Material.background: ThemeManager.theme === Material.Dark ? ThemeManager.darkCard : Material.color(Material.Grey, Material.Shade100)

                onClicked: root.close()
            }
        }
    }
}
