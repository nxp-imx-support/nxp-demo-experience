/****************************************************************************
**
** Copyright 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

/**
 * @file DemoFilterModel.h
 * @brief Proxy model that filters a DemoModel by free-text search and by
 *        first/second menu category selection.
 */

#ifndef DEMOFILTERMODEL_H
#define DEMOFILTERMODEL_H

#include <QSortFilterProxyModel>
#include <QObject>

/**
 * @brief Search- and category-filtering proxy over a DemoModel.
 *
 * Wraps the source DemoModel and only exposes rows that match the current
 * search text and menu category filters. Exposes filter state and the
 * filtered row count to QML via Q_PROPERTY.
 */
class DemoFilterModel : public QSortFilterProxyModel
{
    Q_OBJECT
    /** @brief Free-text search string applied across name/description/menus. */
    Q_PROPERTY(QString searchText READ searchText WRITE setSearchText NOTIFY searchTextChanged)
    /** @brief First-level menu category filter. */
    Q_PROPERTY(QString firstMenuFilter READ firstMenuFilter WRITE setFirstMenuFilter NOTIFY firstMenuFilterChanged)
    /** @brief Second-level menu category filter. */
    Q_PROPERTY(QString secondMenuFilter READ secondMenuFilter WRITE setSecondMenuFilter NOTIFY secondMenuFilterChanged)
    /** @brief Number of rows currently passing the filter. */
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)

public:
    /**
     * @brief Construct the filter proxy (case-insensitive filtering/sorting).
     * @param parent Optional parent QObject.
     */
    explicit DemoFilterModel(QObject *parent = nullptr);

    /** @brief Get the current search text. @return Search string. */
    QString searchText() const { return m_searchText; }
    /**
     * @brief Set the search text and re-apply the filter.
     * @param text New search string.
     */
    void setSearchText(const QString &text);

    /** @brief Get the first-menu filter. @return First-menu filter string. */
    QString firstMenuFilter() const { return m_firstMenuFilter; }
    /**
     * @brief Set the first-menu filter and re-apply the filter.
     * @param filter New first-menu filter string.
     */
    void setFirstMenuFilter(const QString &filter);

    /** @brief Get the second-menu filter. @return Second-menu filter string. */
    QString secondMenuFilter() const { return m_secondMenuFilter; }
    /**
     * @brief Set the second-menu filter and re-apply the filter.
     * @param filter New second-menu filter string.
     */
    void setSecondMenuFilter(const QString &filter);

    /**
     * @brief Clear all search and category filters (show everything).
     */
    Q_INVOKABLE void clearFilters();

signals:
    /** @brief Emitted when the search text changes. */
    void searchTextChanged();
    /** @brief Emitted when the first-menu filter changes. */
    void firstMenuFilterChanged();
    /** @brief Emitted when the second-menu filter changes. */
    void secondMenuFilterChanged();
    /** @brief Emitted when the filtered row count changes. */
    void countChanged();

protected:
    /**
     * @brief Decide whether a source row passes the active filters.
     * @param sourceRow Row index in the source model.
     * @param sourceParent Parent index in the source model.
     * @return true if the row matches both the search text and category filters.
     */
    bool filterAcceptsRow(int sourceRow, const QModelIndex &sourceParent) const override;

private:
    QString m_searchText;
    QString m_firstMenuFilter;
    QString m_secondMenuFilter;

    bool matchesSearchText(int sourceRow, const QModelIndex &sourceParent) const;
    bool matchesCategory(int sourceRow, const QModelIndex &sourceParent) const;
};

#endif // DEMOFILTERMODEL_H