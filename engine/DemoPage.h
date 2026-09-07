/****************************************************************************
**
** Copyright 2021-2022, 2024, 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

/**
 * @file DemoPage.h
 * @brief Top-level owner of the demo models: loads the demo catalog JSON,
 *        tracks menu selection state, and builds the CLI command list.
 */

#ifndef DEMOPAGE_H
#define DEMOPAGE_H

#include <QObject>
#include <QMap>
#include "Demo.h"
#include "DemoFilterModel.h"

/**
 * @brief Application data hub exposed to QML as the demo page backend.
 *
 * Loads the demo catalog from JSON, owns both the raw DemoModel and the
 * DemoFilterModel, maintains the first/second menu selection state, and
 * builds a lookup table (id -> field list) used by the CLI "run" mode.
 */
class DemoPage : public QObject
{
    Q_OBJECT
    /** @brief Unfiltered demo list model. */
    Q_PROPERTY(DemoModel* demosModel READ demosModel CONSTANT)
    /** @brief Filtered/searchable demo list model. */
    Q_PROPERTY(DemoFilterModel* filteredDemosModel READ filteredDemosModel CONSTANT)
    /** @brief Available first-level menu categories. */
    Q_PROPERTY(QStringList listFirstMenu READ listFirstMenu CONSTANT)
    /** @brief Second-level menu categories for the current first-menu selection. */
    Q_PROPERTY(QStringList listSecondMenu READ listSecondMenu NOTIFY secondMenuChanged)
    /** @brief Currently selected first-level menu item. */
    Q_PROPERTY(QString firstMenuItem READ firstMenuItem WRITE setFirstMenuItem NOTIFY firstMenuItemChanged)
    /** @brief Currently selected second-level menu item. */
    Q_PROPERTY(QString secondMenuItem READ secondMenuItem WRITE setSecondMenuItem NOTIFY secondMenuItemChanged)

public:
    /**
     * @brief Construct the demo page, load JSON, and build the CLI command list.
     * @param parent Optional parent QObject.
     */
    explicit DemoPage(QObject *parent = nullptr);

    /**
     * @brief Parse the demo catalog JSON and populate the demo model.
     *
     * Reads demos.json, filters demos by the detected board's compatibility
     * string, and adds each matching demo to the model.
     */
    void loadJsonData();

    /** @brief Access the unfiltered demo model. @return Pointer to the DemoModel. */
    DemoModel* demosModel();
    /** @brief Access the filtered demo model. @return Pointer to the DemoFilterModel. */
    DemoFilterModel* filteredDemosModel();

    /** @brief List of first-level menu categories. @return First-level menu items. */
    QStringList listFirstMenu();
    /** @brief Second-level menu categories for the current selection. @return Second-level menu items. */
    QStringList listSecondMenu();

    /** @brief Currently selected first-level menu item. @return First menu selection. */
    QString firstMenuItem();
    /**
     * @brief Set the first-level menu selection and update filters.
     * @param firstMenuItem New first-level menu item.
     */
    void setFirstMenuItem(QString firstMenuItem);

    /** @brief Currently selected second-level menu item. @return Second menu selection. */
    QString secondMenuItem();
    /**
     * @brief Set the second-level menu selection and update filters.
     * @param secondMenuItem New second-level menu item.
     */
    void setSecondMenuItem(QString secondMenuItem);

    /**
     * @brief CLI command lookup table.
     * @return Map of demo id to its field list (index 3 is the executable string).
     */
    QMap<QString, QStringList> getCommandList() const { return commandList; }

signals:
    /** @brief Emitted when the first-level menu selection changes. */
    void firstMenuItemChanged();
    /** @brief Emitted when the second-level menu selection changes. */
    void secondMenuItemChanged();
    /** @brief Emitted when the second-level menu list needs to refresh. */
    void secondMenuChanged();

private:
    DemoModel *modelDemo;
    DemoFilterModel *filterModel;
    QString DEMOPATH = "/opt/gopoint-apps";

    QString currentFirstMenuItem;
    QString currentSecondMenuItem;
    QMap<QString, QStringList> commandList;

    QStringList firstLevelMenu;
    QStringList secondLevelMenu;
    QStringList secondLevelMenuFiltered;
};

#endif // DEMOPAGE_H
