/****************************************************************************
**
** Copyright (C) 2016 The Qt Company Ltd.
** Contact: https://www.qt.io/licensing/
**
** Copyright 2019-2022, 2026 NXP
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

/**
 * @file main.cpp
 * @brief Application entry point for GoPoint for i.MX Applications Processors.
 *
 * Selects the run mode at startup:
 *  - If no Wayland output is detected, the ncurses TUI is launched
 *    (see startTui()).
 *  - CLI mode: `gopoint run <id> [args...]` looks up the demo id in the
 *    DemoPage command list and executes the associated executable string
 *    (field index 3); `gopoint tui` forces the TUI.
 *  - Otherwise the Qt Quick GUI is started: QML types and singletons are
 *    registered (DemoQmlModule, ThemeManager, AppInfo) and the DemoManager
 *    and WiFiManager are exposed to QML as context properties.
 */
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QScreen>
#include <QStringList>
#include <QMap>
#include <QProcess>
#include <QString>
#include <iostream>
#include <string>
#include <sys/utsname.h>
#include "engine/DemoManager.h"
#include "engine/DemoPage.h"
#include "engine/WiFiManager.h"
#include "engine/SettingsManager.h"
#include "tui/TUIWindow.h"

/**
 * @brief Program entry point; dispatches to TUI, CLI, or GUI mode.
 * @param argc Argument count.
 * @param argv Argument vector.
 * @return Process exit status.
 */
int main(int argc, char *argv[])
{
#ifdef ENABLE_VIRTUAL_KEYBOARD
    qputenv("QT_IM_MODULE", "qtvirtualkeyboard");
#endif

    QProcess waylandInfo;
    waylandInfo.setProgram("wayland-info");
    waylandInfo.start();
    waylandInfo.waitForFinished();
    const bool waylandOutputPresent =
        (waylandInfo.exitStatus() == QProcess::NormalExit) &&
        (waylandInfo.exitCode() == 0) &&
        QString::fromLocal8Bit(waylandInfo.readAllStandardOutput()).contains("wl_output");
    if (!waylandOutputPresent) {
        int ret = startTui();
        return ret;
    }
    if (argc > 1) {
        std::string arg_string = argv[1];
        if (arg_string.compare("run") == 0){
            if (argc < 3) {
                std::cout << "Usage: gopoint run <demo-id>\n";
                return 1;
            }
            DemoPage* demoPage = new DemoPage();
            QMap<QString, QStringList> commandList = demoPage->getCommandList();

            if(argc < 3){
                std::cerr << "Usage: gopoint run <demo-id> [args...]" << '\n';
                delete demoPage;
                return 1;
            }

            if(!commandList.contains(argv[2])){
                std::cout << "Available CLI demos: ";
                QStringList demos = commandList.keys();
                for (int i = 0; i < demos.count(); i++){
                    std::cout << demos.at(i).toLocal8Bit().toStdString() << " ";
                }
                std::cout << '\n';
                delete demoPage;
                return 0;
            }
            QString commandStr = commandList.value(argv[2])[3];
            QStringList args = QProcess::splitCommand(commandStr);
            if(args.isEmpty()){
                std::cerr << "Error: empty command for demo '" << argv[2] << "'" << '\n';
                delete demoPage;
                return 1;
            }
            QString program = args.takeFirst();
            for(int i = 3; i < argc; i++){
                args << QString::fromLocal8Bit(argv[i]);
            }
            QProcess proc;
            proc.setProgram(program);
            proc.setArguments(args);
            proc.setProcessChannelMode(QProcess::ForwardedChannels);
            proc.start();
            proc.waitForFinished(-1);
            int result = proc.exitCode();
            delete demoPage;
            return result;
        }
        else if (arg_string.compare("tui") == 0) {
            int ret = startTui();
            return ret;
        }
    }

    QGuiApplication app(argc, argv);

    app.setApplicationName("GoPoint");
    app.setApplicationDisplayName("GoPoint for i.MX Applications Processors");
    app.setApplicationVersion(APP_VERSION);
    app.setOrganizationName("NXP");
    app.setOrganizationDomain("nxp.com");

    qmlRegisterType<DemoPage>("com.nxp.demopage", 1, 0, "DemoQmlModule");
    qmlRegisterSingletonType(QUrl("qrc:/gui/ThemeManager.qml"), "com.nxp.theme", 1, 0, "ThemeManager");
    qmlRegisterSingletonType(QUrl("qrc:/gui/AppInfo.qml"), "com.nxp.appinfo", 1, 0, "AppInfo");

    QQmlApplicationEngine engine;

    DemoManager pm;
    WiFiManager wifiManager;
    SettingsManager settingsManager;

    engine.rootContext()->setContextProperty("processManager", &pm);
    engine.rootContext()->setContextProperty("wifiManager", &wifiManager);
    engine.rootContext()->setContextProperty("settingsManager", &settingsManager);


    const QUrl url(QStringLiteral("qrc:/main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                    &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl)
            QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);

    engine.load(url);

    struct utsname* buff = (struct utsname*)malloc(sizeof (struct utsname));
    uname(buff);
    free(buff);

    return app.exec();
}
