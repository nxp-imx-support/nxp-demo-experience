/****************************************************************************
**
** Copyright 2019, 2021-2022, 2024, 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

/**
 * @file Demo.h
 * @brief Data record for a single demo entry and the Qt list model that
 *        exposes a collection of demos to QML.
 */

#ifndef DEMO_H
#define DEMO_H

#include <QObject>
#include <QAbstractListModel>
#include <QStringList>

/**
 * @brief Plain data record describing a single demo application.
 *
 * Holds the metadata parsed from the demos JSON catalog (name, menu
 * categories, executable, artwork paths, compatibility string, etc.).
 * The values are immutable after construction; only const getters are
 * provided.
 */
class Demo
{
public:
    /**
     * @brief Construct a demo record.
     * @param name Human-readable demo name.
     * @param firstmenu First-level menu category the demo belongs to.
     * @param secondmenu Second-level menu category the demo belongs to.
     * @param executable Command/executable string used to launch the demo.
     * @param source Source or origin of the demo.
     * @param icon Filesystem path to the demo icon (empty if unavailable).
     * @param screenshot Filesystem path to the screenshot (empty if unavailable).
     * @param compatible Board compatibility string.
     * @param description Descriptive text for the demo.
     * @param id Unique identifier used for CLI lookup.
     */
    Demo(const QString &name, const QString &firstmenu, const QString &secondmenu, const QString &executable, const QString &source, const QString &icon,
         const QString &screenshot, const QString &compatible, const QString &description, const QString &id);

    /** @brief Get the demo name. @return Demo name. */
    QString name() const;
    /** @brief Get the first-level menu category. @return First menu category. */
    QString firstmenu() const;
    /** @brief Get the second-level menu category. @return Second menu category. */
    QString secondmenu() const;
    /** @brief Get the launch command/executable string. @return Executable string. */
    QString executable() const;
    /** @brief Get the demo source/origin. @return Source string. */
    QString source() const;
    /** @brief Get the icon path. @return Icon path (empty if none). */
    QString icon() const;
    /** @brief Get the screenshot path. @return Screenshot path (empty if none). */
    QString screenshot() const;
    /** @brief Get the board compatibility string. @return Compatibility string. */
    QString compatible() const;
    /** @brief Get the demo description. @return Description text. */
    QString description() const;
    /** @brief Get the unique demo identifier. @return Demo id. */
    QString id() const;

private:

    QString m_name;
    QString m_firstmenu;
    QString m_secondmenu;
    QString m_executable;
    QString m_source;
    QString m_icon;
    QString m_screenshot;
    QString m_compatible;
    QString m_description;
    QString m_id;

};

/**
 * @brief Qt list model exposing a collection of Demo records to QML.
 *
 * Implements the QAbstractListModel interface so demos can be displayed in
 * QML views. Custom roles (see DemoRoles) map each Demo field to a role name.
 */
class DemoModel : public QAbstractListModel
{
    Q_OBJECT

public:
    /**
     * @brief Custom item roles exposing individual Demo fields to views.
     */
    enum DemoRoles {
        NameRole = Qt::UserRole + 1,
        FirstmenuRole,
        SecondmenuRole,
        ExecutableRole,
        SourceRole,
        IconRole,
        ScreenshotRole,
        CompatibleRole,
        DescriptionRole,
        IdRole
    };

    /**
     * @brief Construct an empty demo model.
     * @param parent Optional parent QObject.
     */
    DemoModel(QObject *parent = nullptr);

    /**
     * @brief Append a demo to the model.
     * @param demo Demo record to add.
     */
    void addDemo(const Demo &demo);

    /**
     * @brief Number of rows (demos) in the model.
     * @param parent Parent index (unused for list models).
     * @return Number of demos held by the model.
     */
    int rowCount(const QModelIndex & parent = QModelIndex()) const;

    /**
     * @brief Return the data for a given index and role.
     * @param index Model index of the requested item.
     * @param role Role identifier (see DemoRoles).
     * @return Requested value wrapped in a QVariant.
     */
    QVariant data(const QModelIndex & index, int role = Qt::DisplayRole) const;

    /**
     * @brief Access the underlying list of Demo records.
     * @param parent Parent index (unused for list models).
     * @return List of all Demo records in the model.
     */
    QList<Demo> demoData(const QModelIndex & parent = QModelIndex()) const;

    /**
     * @brief Remove all demos from the model.
     */
    void remove();

signals:
    /**
     * @brief Emitted when the number of demos changes.
     * @param count New number of demos.
     */
    void countChanged(int count);

protected:
    /**
     * @brief Map custom roles to their QML-accessible role names.
     * @return Hash of role id to role name.
     */
    QHash<int, QByteArray> roleNames() const;

private:
    QList<Demo> m_demos;

};

#endif // DEMO_H
