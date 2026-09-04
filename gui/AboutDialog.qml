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
import com.nxp.appinfo 1.0
import com.nxp.theme 1.0

Dialog {
    id: root

    title: "About " + AppInfo.appName
    modal: true
    standardButtons: Dialog.Close

    width: Math.min(parent.width * 0.8, 450)

    anchors.centerIn: parent

    Material.background: ThemeManager.surfaceColor()

    background: Rectangle {
        color: ThemeManager.surfaceColor()
        radius: 8
        border.color: ThemeManager.borderColor()
        border.width: 1
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 20

        Image {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 120
            Layout.preferredHeight: 120
            source: "qrc:/assets/nxp-logo.svg"
            fillMode: Image.PreserveAspectFit
        }

        Label {
            Layout.fillWidth: true
            text: AppInfo.appTitle
            font.pixelSize: 24
            font.weight: Font.Bold
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: ThemeManager.textColor()
        }

        Label {
            Layout.fillWidth: true
            text: AppInfo.appSubtitle
            font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            opacity: 0.7
            color: ThemeManager.textSecondaryColor()
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: ThemeManager.borderColor()
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            rowSpacing: 12
            columnSpacing: 16

            Label {
                text: "Version:"
                font.weight: Font.Medium
                color: ThemeManager.textColor()
            }
            Label {
                text: AppInfo.appVersion
                color: ThemeManager.textSecondaryColor()
            }
            Label {
                text: "Qt Version:"
                font.weight: Font.Medium
                color: ThemeManager.textColor()
            }
            Label {
                text: AppInfo.qtVersion
                color: ThemeManager.textSecondaryColor()
            }
            Label {
                text: "License:"
                font.weight: Font.Medium
                color: ThemeManager.textColor()
            }
            Label {
                text: AppInfo.license
                color: ThemeManager.textSecondaryColor()
            }
            Label {
                text: "Uses:"
                font.weight: Font.Medium
                color: ThemeManager.textColor()
            }
            Label {
                text: AppInfo.openSourceLicense
                color: ThemeManager.textSecondaryColor()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: ThemeManager.borderColor()
        }

        Label {
            Layout.fillWidth: true
            text: AppInfo.copyright
            font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            opacity: 0.6
            color: ThemeManager.textSecondaryColor()
        }
    }
}