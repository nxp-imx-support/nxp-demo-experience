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
pragma Singleton
import QtQuick
import QtQuick.Controls.Material

QtObject {
    id: root

    // Theme state
    property int theme: Material.Light

    // Persist the theme preference across reboots via the native
    // SettingsManager (QFile-based) exposed from C++. This is portable across
    // SoCs and Qt versions

    // Guard so applying the restored value does not trigger a redundant save.
    property bool _restoring: false

    Component.onCompleted: loadTheme()
    onThemeChanged: {
        if (!_restoring)
            saveTheme()
    }

    function loadTheme() {
        if (typeof settingsManager === "undefined")
            return
        _restoring = true
        theme = settingsManager.loadDarkMode(false) ? Material.Dark : Material.Light
        _restoring = false
    }

    function saveTheme() {
        if (typeof settingsManager === "undefined")
            return
        settingsManager.saveDarkMode(theme === Material.Dark)
    }


    // Pure dark background colors (Minimal Dark Pro style)
    readonly property color darkBackground: "#0D1117"
    readonly property color darkSurface: "#161B22"
    readonly property color darkCard: "#21262D"
    readonly property color darkBorder: "#30363D"

    // Light background colors
    readonly property color lightBackground: "#FFFFFF"
    readonly property color lightSurface: "#F6F8FA"
    readonly property color lightCard: "#FFFFFF"
    readonly property color lightBorder: "#D0D7DE"

    // Accent colors
    readonly property color accentBlue: "#58A6FF"
    readonly property color accentPurple: "#7C3AED"
    readonly property color accentPink: "#EC4899"

    // Text colors
    readonly property color darkText: "#C9D1D9"
    readonly property color darkTextSecondary: "#8B949E"
    readonly property color lightText: "#24292F"
    readonly property color lightTextSecondary: "#57606A"

    // NXP Branding Colors
    readonly property color nxpOrange: "#F9B500"
    readonly property color nxpGreen: "#69CA00"
    readonly property color nxpCyan: "#0EAFE0"
    readonly property color colorBarCyan: "#00A9E0"

    // Navigation sentinel strings (shared UI/model contract; keep in sync with engine/NavConstants.h)
    readonly property string navBack: "Back"
    readonly property string navAllDemos: "All Demos"

    // Icon path helper
    function iconPath(name) {
        var themePath = theme === Material.Dark ? "dark" : "light"
        return "qrc:/assets/" + themePath + "/" + name + ".svg"
    }

    readonly property var themedDemoIcons: ({
        "ml-icon.svg": "ml-icon"
    })

    // Given a demo's on-target icon path (e.g. "/opt/gopoint-apps/icon/ml-icon.svg"),
    // return a theme-aware bundled qrc asset when one exists, otherwise return
    // an empty string so callers can fall back to the original path.
    function themedDemoIconUrl(iconPath) {
        if (!iconPath || iconPath === "")
            return ""
        var base = iconPath.substring(iconPath.lastIndexOf("/") + 1)
        var name = themedDemoIcons[base]
        return name ? this.iconPath(name) : ""
    }

    // Background color based on theme
    function backgroundColor() {
        return theme === Material.Dark ? darkBackground : lightBackground
    }

    function surfaceColor() {
        return theme === Material.Dark ? darkSurface : lightSurface
    }

    function cardColor() {
        return theme === Material.Dark ? darkCard : lightCard
    }

    function borderColor() {
        return theme === Material.Dark ? darkBorder : lightBorder
    }

    function textColor() {
        return theme === Material.Dark ? darkText : lightText
    }

    function iconColor() {
        return theme === Material.Dark ? darkText : lightText
    }



    function textSecondaryColor() {
        return theme === Material.Dark ? darkTextSecondary : lightTextSecondary
    }

    // Toggle theme
    function toggleTheme() {
        theme = (theme === Material.Dark) ? Material.Light : Material.Dark
    }
}