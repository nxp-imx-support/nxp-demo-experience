/****************************************************************************
**
** Copyright 2021, 2024, 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

/**
 * @file DemoManager.h
 * @brief Manages launching and stopping demo subprocesses for the GUI.
 */

#ifndef DEMOMANAGER_H
#define DEMOMANAGER_H

#include <QObject>
#include <QProcess>
#include <QMap>

/**
 * @brief Launches and stops demo applications as child processes.
 *
 * Only a single demo may run at a time. The class tracks the running demo
 * via the static @c demoRun process id and the static @c processes map, and
 * exposes a toggling button label to QML through the @c demoButtonText
 * property.
 */
class DemoManager : public QObject
{
    Q_OBJECT
    /** @brief Toggling label ("Launch Demo" / "Stop Current Demo") for the UI. */
    Q_PROPERTY(QString demoButtonText READ demoButtonText NOTIFY demoChanged)

public:
    /**
     * @brief Construct a DemoManager.
     * @param parent Optional parent QObject.
     */
    explicit DemoManager(QObject *parent = nullptr);

    /** @brief Destructor; releases any tracked demo processes. */
    ~DemoManager();

    /**
     * @brief Toggle demo execution: start the given demo, or stop the running one.
     * @param command Full command line used to launch the demo.
     */
    Q_INVOKABLE void demoButtonClick(QString command);

    /**
     * @brief Start a demo subprocess from a command string.
     * @param command Full command line (program plus space-separated args).
     * @return Process id of the launched demo.
     */
    qint64 runProcess(QString command);

    /**
     * @brief Current button label reflecting the run state.
     * @return "Launch Demo" if idle, otherwise "Stop Current Demo".
     */
    QString demoButtonText();

    /** @brief Process id of the currently running demo, or -1 if none. */
    static qint64 demoRun;
    /** @brief Map of process id to the QProcess launched for that demo. */
    static QMap<qint64, QProcess *> processes;

public slots:
    /**
     * @brief Slot invoked when a demo process reports it has started.
     */
    void startDemo();

    /**
     * @brief Slot invoked when a demo process finishes; clears run state.
     * @param code Process exit code.
     * @param status Exit status reported by QProcess.
     * @return The process exit code.
     */
    int endDemo(int,QProcess::ExitStatus);

signals:
    /** @brief Emitted when the run state changes (updates demoButtonText). */
    void demoChanged();
};

#endif // DEMOMANAGER_H
