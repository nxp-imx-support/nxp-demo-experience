/****************************************************************************
**
** Copyright 2021-2022, 2024, 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

#include <QFile>
#include <QTextStream>
#include <QProcess>
#include <QEvent>
#include <QStandardItemModel>
#include <QStringList>
#include <QVariant>
#include <QQmlContext>
#include <QJsonParseError>
#include <QDebug>
#include <QJsonObject>
#include <QJsonArray>
#include <QMetaObject>
#include <QHostInfo>
#include <QDir>

#include "DemoPage.h"
#include "Demo.h"
#include "NavConstants.h"

bool DemoPage::isCompatibleWithBoard(const QString &compatible, const QString &board)
{
    if (compatible.trimmed().isEmpty() || board.trimmed().isEmpty())
        return false;

    const QStringList tokens = compatible.split(',', Qt::SkipEmptyParts);
    for (const QString &token : tokens) {
        if (token.trimmed().compare(board.trimmed(), Qt::CaseInsensitive) == 0)
            return true;
    }
    return false;
}

DemoPage::DemoPage(QObject *parent) : QObject(parent)
{
    modelDemo = new DemoModel(this);

    filterModel = new DemoFilterModel(this);
    filterModel->setSourceModel(modelDemo);

    loadJsonData();

    // Build command list for CLI usage.
    // Map each demo id -> QStringList of its fields. The ordering matters:
    // index 3 holds the executable string, which main.cpp `run` consumes to
    // launch the demo from the command line.
    QList<Demo> demoList = modelDemo->demoData();
    commandList.clear();
    foreach(Demo demo, demoList){
        if(demo.id() != ""){
            QStringList demoItem = {demo.name(), demo.firstmenu(), demo.secondmenu(), demo.executable(),
                                    demo.source(), demo.icon(), demo.screenshot(), demo.compatible(), demo.description()};
            commandList.insert(demo.id(), demoItem);
        }
    }
}

DemoModel* DemoPage::demosModel() {
    return modelDemo;
}

DemoFilterModel* DemoPage::filteredDemosModel() {
    return filterModel;
}

QStringList DemoPage::listFirstMenu()
{
    return firstLevelMenu;
}

QStringList DemoPage::listSecondMenu()
{
    if (firstLevelMenu.contains(currentFirstMenuItem)) {
        QList<Demo> demoList = modelDemo->demoData();
        secondLevelMenuFiltered.clear();
        secondLevelMenuFiltered.append(nav::kBack);
        secondLevelMenuFiltered.append(nav::kAllDemos);
        foreach(Demo demo, demoList){
            if (demo.firstmenu() == currentFirstMenuItem) {
                secondLevelMenuFiltered.append(demo.secondmenu());
            }
        }
        secondLevelMenuFiltered.removeDuplicates();
    } else {
        // If no category selected or "All Demos", return empty or default list
        secondLevelMenuFiltered.clear();
        secondLevelMenuFiltered.append(nav::kBack);
    }
    return secondLevelMenuFiltered;
}

QString DemoPage::firstMenuItem()
{
    return currentFirstMenuItem;
}

void DemoPage::setFirstMenuItem(QString firstMenuItem)
{
    if (currentFirstMenuItem != firstMenuItem) {
        currentFirstMenuItem = firstMenuItem;

        // Clear second menu when first menu changes
        currentSecondMenuItem = "";

        // Update filter model ONLY if not "Back" or "All Demos"
        if (firstMenuItem == nav::kBack || firstMenuItem == nav::kAllDemos || firstMenuItem.isEmpty()) {
            filterModel->setFirstMenuFilter("");
            filterModel->setSecondMenuFilter("");
        } else {
            filterModel->setFirstMenuFilter(firstMenuItem);
            filterModel->setSecondMenuFilter("");
        }

        emit firstMenuItemChanged();
        emit secondMenuChanged();  // Emit this so listSecondMenu updates!
        emit secondMenuItemChanged();
    }
}

QString DemoPage::secondMenuItem()
{
    return currentSecondMenuItem;
}

void DemoPage::setSecondMenuItem(QString secondMenuItem)
{
    if (currentSecondMenuItem != secondMenuItem) {
        currentSecondMenuItem = secondMenuItem;

        // Update filter model ONLY if not "Back" or "All Demos"
        if (secondMenuItem == nav::kBack || secondMenuItem == nav::kAllDemos || secondMenuItem.isEmpty()) {
            filterModel->setSecondMenuFilter("");
        } else {
            filterModel->setSecondMenuFilter(secondMenuItem);
        }

        emit secondMenuItemChanged();
    }
}

/**
 * @brief Load and parse the demo catalogue from DEMOPATH/demos.json.
 *
 * The board name is derived from the host name (falling back to imx7ulpevk
 * off-target) and used to filter demos by their "compatible" field. The JSON
 * is a nested structure: demos -> [ {firstLevel: [ {secondLevel: [demo...]} ]} ].
 * For every demo whose "compatible" contains the board, the first/second menu
 * entries are recorded and a Demo object is appended to the model. Icon and
 * screenshot paths are validated on disk and blanked out when missing so the
 * UI can fall back to defaults.
 */
void DemoPage::loadJsonData()
{
    QFile jsonFile, iconFile, screenshotFile;
    QJsonParseError jsonError1;
    QJsonArray ja, ja1, ja2;
    QJsonValue jv, jv1, jv2, jv3, jv4;
    QJsonObject jo, jo1, jo2;
    QString board = QHostInfo::localHostName();
    // If Demo Launcher is not running on i.MX board, set it to 7ulp
    if (!board.contains("imx"))
        board = "imx7ulpevk";
    if (board.contains("-"))
        board = board.split("-")[0];
    else if (board.endsWith("evk"))
        board = board.remove("evk");
    jsonFile.setFileName(DEMOPATH + "/demos.json");
    if (!jsonFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qWarning() << "Failed to open demos.json:" << jsonFile.errorString();
        return;
    }
    QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonFile.readAll(), &jsonError1);
    jsonFile.close();

    if (jsonError1.error != QJsonParseError::NoError) {
        qWarning() << "JSON parse error:" << jsonError1.errorString();
        return;
    }
    jo = jsonDocument.object();
    QString firstLevel, secondLevel, demoName, iconFileName, screenshotFileName;
    jv = jo.value("demos");
    ja = jv.toArray();

    firstLevelMenu.append(nav::kBack);
    firstLevelMenu.append(nav::kAllDemos);

    for(int i = 0; i < ja.count(); i++){
        jv1 = ja.at(i);
        firstLevel = jv1.toObject().keys().takeFirst();
        jo1 = jv1.toObject();
        jv2 = jo1.value(firstLevel);
        ja1 = jv2.toArray();
        jv3 = ja1.at(0);
        jo2 = jv3.toObject();

        for(int j = 0; j < jo2.count(); j++){
            secondLevel = jo2.keys().takeAt(j);
            jv4 = jo2.value(secondLevel);
            ja2 = jv4.toArray();

            for(int k = 0; k < ja2.count(); k++){
                const QJsonObject demoObj = ja2[k].toObject();
                if (isCompatibleWithBoard(demoObj["compatible"].toString(), board)){
                    // Register the demo as demo object

                    firstLevelMenu.append(firstLevel);
                    secondLevelMenu.append(secondLevel);

                    const QString iconBase = demoObj["icon"].toString();
                    iconFileName = iconBase.isEmpty() ? "" : DEMOPATH + "/icon/" + iconBase;
                    if (!iconFileName.isEmpty()) {
                        iconFile.setFileName(iconFileName);
                        if (!iconFile.exists())
                            iconFileName = "";
                    }

                    const QString screenshotBase = demoObj["screenshot"].toString();
                    screenshotFileName = screenshotBase.isEmpty() ? "" : DEMOPATH + "/screenshot/" + screenshotBase;
                    if (!screenshotFileName.isEmpty()) {
                        screenshotFile.setFileName(screenshotFileName);
                        if (!screenshotFile.exists())
                            screenshotFileName = "";
                    }

                    modelDemo->addDemo(Demo(demoObj["name"].toString(), firstLevel,
                        secondLevel, demoObj["executable"].toString(), demoObj["source"].toString(),
                        iconFileName, screenshotFileName, demoObj["compatible"].toString(),
                        demoObj["description"].toString(), demoObj["id"].toString()));
                }
            }
            firstLevelMenu.removeDuplicates();
            secondLevelMenu.removeDuplicates();
        }
    }
}
