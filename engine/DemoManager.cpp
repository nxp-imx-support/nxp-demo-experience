/****************************************************************************
**
** Copyright 2021, 2024, 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

#include "DemoManager.h"
#include <QDebug>
// Single-demo bookkeeping shared across DemoManager instances:
//  - demoRun holds the PID of the one demo allowed to run at a time (-1 = none).
//  - processes maps each launched PID to its owning QProcess so it can later
//    be located and killed.
qint64 DemoManager::demoRun = -1;
QMap<qint64, QProcess *> DemoManager::processes;

/**
 * @brief Construct a DemoManager.
 * @param parent Optional parent QObject.
 */
DemoManager::DemoManager(QObject *parent) : QObject(parent) {}

/**
 * @brief Destructor; kills and deletes every tracked demo process so no
 *        QProcess is leaked when the manager goes away.
 */
DemoManager::~DemoManager()
{
    // Kill and clean up all tracked processes on destruction
    for (auto it = processes.begin(); it != processes.end(); ++it) {
        QProcess *proc = it.value();
        if (proc) {
            proc->kill();
            proc->waitForFinished(1000);
            delete proc;
        }
    }
    processes.clear();
    demoRun = -1;
}

/**
 * @brief Split the command string, start it as a detached-style QProcess,
 *        wire up the started/finished slots, and register the PID in the
 *        static processes map.
 */
qint64 DemoManager::runProcess(QString command){
    QStringList args = QProcess::splitCommand(command);
    if(args.isEmpty()){
        qWarning() << "DemoManager::runProcess: empty command, nothing to launch";
        return -1;
    }
    QString program = args.takeFirst();
    QProcess *runner = new QProcess();
    runner->setProgram(program);
    runner->setArguments(args);
    QObject::connect(runner, SIGNAL(started()), this, SLOT(startDemo()));
    QObject::connect(runner, SIGNAL(finished(int,QProcess::ExitStatus)), this, SLOT(endDemo(int,QProcess::ExitStatus)));
    runner->start();
    processes.insert(runner->processId(),runner);
    return runner->processId();
}

/**
 * @brief Toggle the single running demo: if none is running, launch the given
 *        command; otherwise stop the current one by pkill-ing its child
 *        processes and killing the tracked QProcess.
 */
void DemoManager::demoButtonClick(QString command){
    if(demoRun == -1){
        demoRun = runProcess(command);
    }else{
        QProcess *proc = processes.value(demoRun, nullptr);
        if (proc) {
            QProcess ckill;
            ckill.start("pkill", QStringList() << "-P" << QString::number(demoRun));
            ckill.waitForFinished();
            proc->kill();
        }
    }
}

QString DemoManager::demoButtonText(){
    if(demoRun == -1){
        return "Launch Demo";
    }else{
        return "Stop Current Demo";
    }
}

/**
 * @brief Slot invoked when the process starts; notifies the UI so the button
 *        label switches to the running state.
 */
void DemoManager::startDemo(){
    emit demoChanged();
}

/**
 * @brief Slot invoked when the process finishes; clears the single-demo marker
 *        so a new demo may be launched and notifies the UI.
 * @param code Exit code of the finished process.
 * @param status Exit status of the finished process.
 * @return The process exit code.
 */
int DemoManager::endDemo(int code,QProcess::ExitStatus status){
    QProcess *proc = processes.take(demoRun);
    if (proc) proc->deleteLater();
    demoRun = -1;
    emit demoChanged();
    return code;
}


