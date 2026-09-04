/****************************************************************************
**
** Copyright (C) 2016 The Qt Company Ltd.
** Contact: https://www.qt.io/licensing/
**
** Copyright 2019-2021, 2023-2026 NXP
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
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import com.nxp.appinfo 1.0
import com.nxp.demopage 1.0
import com.nxp.theme 1.0
import "gui"

ApplicationWindow {
    id: appWindow
    visible: true

    visibility: Window.Maximized

    minimumWidth: 800
    minimumHeight: 600

    width: 1280
    height: 720

    title: AppInfo.fullTitle

    Material.theme: ThemeManager.theme
    Material.accent: ThemeManager.accentBlue
    Material.primary: ThemeManager.theme === Material.Dark ? ThemeManager.darkSurface : ThemeManager.accentBlue
    Material.background: ThemeManager.backgroundColor()

    // Responsive breakpoints
    readonly property bool isCompact: width < 960
    readonly property bool isMedium: width >= 960 && width < 1440
    readonly property bool isExpanded: width >= 1440

    // Responsive sizing
    readonly property int drawerWidth: Math.min(width * 0.8, 280)

    background: Rectangle {
        color: ThemeManager.backgroundColor()
    }

    header: ColumnLayout {
        spacing: 0

        // Color bar
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 4
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.10; color: ThemeManager.nxpOrange }
                GradientStop { position: 0.45; color: ThemeManager.nxpGreen }
                GradientStop { position: 0.55; color: ThemeManager.nxpGreen }
                GradientStop { position: 0.90; color: ThemeManager.nxpCyan }
            }
        }

        // Main menu
        MainMenu {
            Layout.fillWidth: true
        }
    }

    DemoPage {
        id: demoPageComponent
        anchors.fill: parent
    }

    DemoQmlModule {
        id: demoqmlmodule
    }
}
