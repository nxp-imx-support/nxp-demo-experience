/****************************************************************************
**
** Copyright 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/
#include "SettingsManager.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QStandardPaths>
#include <QTextStream>

SettingsManager::SettingsManager(QObject *parent)
    : QObject(parent)
{
}

QString SettingsManager::themeFilePath() const
{
    QString dir = QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation);
    if (dir.isEmpty()) {
        dir = QDir::homePath() + QStringLiteral("~/.config/NXP/GoPoint");
    }
    return dir + QStringLiteral("/theme");
}

bool SettingsManager::loadDarkMode(bool defaultValue) const
{
    QFile file(themeFilePath());
    if (!file.exists() || !file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        return defaultValue;
    }

    QTextStream in(&file);
    const QString value = in.readAll().trimmed();
    file.close();

    if (value == QLatin1String("1")) {
        return true;
    }
    if (value == QLatin1String("0")) {
        return false;
    }
    return defaultValue;
}

bool SettingsManager::saveDarkMode(bool darkMode) const
{
    const QString path = themeFilePath();

    const QDir parentDir = QFileInfo(path).absoluteDir();
    if (!parentDir.exists() && !parentDir.mkpath(QStringLiteral("."))) {
        return false;
    }

    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate | QIODevice::Text)) {
        return false;
    }

    QTextStream out(&file);
    out << (darkMode ? QLatin1String("1") : QLatin1String("0"));
    file.close();
    return true;
}
