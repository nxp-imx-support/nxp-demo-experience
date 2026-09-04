/****************************************************************************
**
** Copyright 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/
#ifndef SETTINGSMANAGER_H
#define SETTINGSMANAGER_H

#include <QObject>
#include <QString>

// Lightweight, cross-platform persistence for simple UI preferences.
class SettingsManager : public QObject
{
    Q_OBJECT

public:
    explicit SettingsManager(QObject *parent = nullptr);

    // Persist and restore the dark-mode preference.
    Q_INVOKABLE bool loadDarkMode(bool defaultValue = false) const;
    Q_INVOKABLE bool saveDarkMode(bool darkMode) const;

private:
    QString themeFilePath() const;
};

#endif // SETTINGSMANAGER_H
