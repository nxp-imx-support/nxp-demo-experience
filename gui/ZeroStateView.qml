/****************************************************************************
**
** Copyright 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import com.nxp.theme 1.0

Pane {
    id: root

    signal browseCategoriesClicked()

    Material.elevation: 0
    Material.background: ThemeManager.surfaceColor()
    padding: 32

    ColumnLayout {
        anchors.fill: parent  // ← Fill entire space
        spacing: Math.max(16, parent.height * 0.03)  // ← Responsive spacing

        // Top spacer - pushes content to center
        Item {
            Layout.fillHeight: true
            Layout.preferredHeight: 1
        }

        // ═══════════════════════════════════════════════════
        // Welcome Title - Large and Responsive
        // ═══════════════════════════════════════════════════
        Label {
            Layout.fillWidth: true
            Layout.maximumWidth: parent.width * 0.9  // ← 90% of available width
            Layout.alignment: Qt.AlignHCenter

            text: "Welcome to GoPoint for i.MX Applications Processors!"
            font.pixelSize: Math.max(24, Math.min(parent.width * 0.06, 48))  // ← Scale between 24-48px
            font.weight: Font.Bold
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: ThemeManager.textColor()
            maximumLineCount: 2
        }

        // ═══════════════════════════════════════════════════
        // Description - Large and Readable
        // ═══════════════════════════════════════════════════
        Label {
            Layout.fillWidth: true
            Layout.maximumWidth: parent.width * 0.85  // ← 85% of available width
            Layout.alignment: Qt.AlignHCenter

            text: "Explore powerful applications optimized for i.MX processors\nfrom advanced ESGL Graphics Rendering to Next Generation AI/ML powered demonstrations"
            font.pixelSize: Math.max(14, Math.min(parent.width * 0.035, 20))  // ← Scale between 14-20px
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            lineHeight: 1.5
            color: ThemeManager.textSecondaryColor()
            maximumLineCount: 5
        }

        // Spacer
        Item {
            Layout.preferredHeight: Math.max(16, parent.height * 0.03)
        }

        // Spacer
        Item {
            Layout.preferredHeight: Math.max(20, parent.height * 0.03)
        }

        // ═══════════════════════════════════════════════════
        // Helpful Hint - Scaled Text
        // ═══════════════════════════════════════════════════
        Label {
            Layout.fillWidth: true
            Layout.maximumWidth: parent.width * 0.8
            Layout.alignment: Qt.AlignHCenter

            text: "Click any demo card on the left to view details and run"
            font.pixelSize: Math.max(12, Math.min(parent.width * 0.03, 16))  // ← Responsive
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            opacity: 0.6
            color: ThemeManager.textSecondaryColor()

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: true
                NumberAnimation {
                    from: 0.6
                    to: 1.0
                    duration: 2000
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    from: 1.0
                    to: 0.6
                    duration: 2000
                    easing.type: Easing.InOutQuad
                }
            }
        }

        // Bottom spacer - pushes content to center
        Item {
            Layout.fillHeight: true
            Layout.preferredHeight: 1
        }
    }
}