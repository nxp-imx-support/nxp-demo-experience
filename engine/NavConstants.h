/****************************************************************************
**
** Copyright 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

#ifndef NAVCONSTANTS_H
#define NAVCONSTANTS_H

// Navigation sentinel strings (shared UI/model contract; keep in sync with
// gui/ThemeManager.qml navBack/navAllDemos).
namespace nav {
inline constexpr char kBack[] = "Back";
inline constexpr char kAllDemos[] = "All Demos";
}  // namespace nav

#endif  // NAVCONSTANTS_H
