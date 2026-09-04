/****************************************************************************
**
** Copyright 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

#include "DemoFilterModel.h"
#include "Demo.h"
#include "NavConstants.h"

DemoFilterModel::DemoFilterModel(QObject *parent)
    : QSortFilterProxyModel(parent)
{
    setFilterCaseSensitivity(Qt::CaseInsensitive);
    setSortCaseSensitivity(Qt::CaseInsensitive);

    // Connect to detect row count changes
    connect(this, &QAbstractItemModel::rowsInserted, this, &DemoFilterModel::countChanged);
    connect(this, &QAbstractItemModel::rowsRemoved, this, &DemoFilterModel::countChanged);
    connect(this, &QAbstractItemModel::modelReset, this, &DemoFilterModel::countChanged);
}

void DemoFilterModel::setSearchText(const QString &text)
{
    if (m_searchText != text) {
        m_searchText = text;
        invalidateFilter();
        emit searchTextChanged();
        emit countChanged();
    }
}

void DemoFilterModel::setFirstMenuFilter(const QString &filter)
{
    if (m_firstMenuFilter != filter) {
        m_firstMenuFilter = filter;
        invalidateFilter();
        emit firstMenuFilterChanged();
        emit countChanged();
    }
}

void DemoFilterModel::setSecondMenuFilter(const QString &filter)
{
    if (m_secondMenuFilter != filter) {
        m_secondMenuFilter = filter;
        invalidateFilter();
        emit secondMenuFilterChanged();
        emit countChanged();
    }
}

void DemoFilterModel::clearFilters()
{
    m_searchText.clear();
    m_firstMenuFilter.clear();
    m_secondMenuFilter.clear();
    invalidateFilter();
    emit searchTextChanged();
    emit firstMenuFilterChanged();
    emit secondMenuFilterChanged();
    emit countChanged();
}

/**
 * @brief A row is shown only if it passes both the search-text and the
 *        category filter (logical AND of the two helpers below).
 */
bool DemoFilterModel::filterAcceptsRow(int sourceRow, const QModelIndex &sourceParent) const
{
    // Apply all filters - row must pass ALL filters to be shown
    return matchesSearchText(sourceRow, sourceParent) &&
           matchesCategory(sourceRow, sourceParent);
}

/**
 * @brief Match a row against the free-text search box.
 *
 * An empty search text accepts every row. Otherwise the (case-insensitive)
 * search term must be contained in any of the name, description, first-menu
 * or second-menu fields of the demo.
 */
bool DemoFilterModel::matchesSearchText(int sourceRow, const QModelIndex &sourceParent) const
{
    // If no search text, accept all
    if (m_searchText.isEmpty()) {
        return true;
    }

    QModelIndex index = sourceModel()->index(sourceRow, 0, sourceParent);

    // Search in: name, description, category
    QString name = sourceModel()->data(index, DemoModel::NameRole).toString();
    QString description = sourceModel()->data(index, DemoModel::DescriptionRole).toString();
    QString firstMenu = sourceModel()->data(index, DemoModel::FirstmenuRole).toString();
    QString secondMenu = sourceModel()->data(index, DemoModel::SecondmenuRole).toString();

    QString searchLower = m_searchText.toLower();

    return name.toLower().contains(searchLower) ||
           description.toLower().contains(searchLower) ||
           firstMenu.toLower().contains(searchLower) ||
           secondMenu.toLower().contains(searchLower);
}

/**
 * @brief Match a row against the first/second menu category filters.
 *
 * Each menu filter is bypassed (treated as "accept") when it is empty or set
 * to the sentinel values "Back" or "All Demos"; otherwise the demo's
 * corresponding menu field must equal the filter exactly. The row passes only
 * when both the first- and second-menu checks succeed.
 */
bool DemoFilterModel::matchesCategory(int sourceRow, const QModelIndex &sourceParent) const
{
    QModelIndex index = sourceModel()->index(sourceRow, 0, sourceParent);

    QString firstMenu = sourceModel()->data(index, DemoModel::FirstmenuRole).toString();
    QString secondMenu = sourceModel()->data(index, DemoModel::SecondmenuRole).toString();

    // Check first menu filter
    bool firstMenuMatches = m_firstMenuFilter.isEmpty() ||
                           m_firstMenuFilter == nav::kBack ||
                           m_firstMenuFilter == nav::kAllDemos ||
                           firstMenu == m_firstMenuFilter;

    // Check second menu filter
    bool secondMenuMatches = m_secondMenuFilter.isEmpty() ||
                            m_secondMenuFilter == nav::kBack ||
                            m_secondMenuFilter == nav::kAllDemos ||
                            secondMenu == m_secondMenuFilter;

    return firstMenuMatches && secondMenuMatches;
}