/****************************************************************************
**
** Copyright 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

#include "WiFiManager.h"
#include <QDebug>
#include <QRegularExpression>
#include <QFile>
#include <QDir>

// ============================================================================
// WiFiNetwork Implementation
// ============================================================================

WiFiNetwork::WiFiNetwork(const QString &ssid, int signal, bool secured, bool connected, const QString &bssid)
    : m_ssid(ssid)
    , m_signal(signal)
    , m_secured(secured)
    , m_connected(connected)
    , m_bssid(bssid)
{
}

// ============================================================================
// WiFiNetworkModel Implementation
// ============================================================================

WiFiNetworkModel::WiFiNetworkModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

void WiFiNetworkModel::addNetwork(const WiFiNetwork &network)
{
    for (int i = 0; i < m_networks.size(); ++i) {
        if (m_networks[i].ssid() == network.ssid()) {
            m_networks[i] = network;
            QModelIndex idx = index(i);
            emit dataChanged(idx, idx);
            return;
        }
    }

    beginInsertRows(QModelIndex(), m_networks.size(), m_networks.size());
    m_networks.append(network);
    endInsertRows();
    emit countChanged();
}

void WiFiNetworkModel::clear()
{
    beginResetModel();
    m_networks.clear();
    endResetModel();
    emit countChanged();
}

void WiFiNetworkModel::updateNetwork(const QString &ssid, bool connected)
{
    for (int i = 0; i < m_networks.size(); ++i) {
        if (m_networks[i].ssid() == ssid) {
            m_networks[i].setConnected(connected);
            QModelIndex idx = index(i);
            emit dataChanged(idx, idx);
            return;
        }
    }
}

int WiFiNetworkModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return m_networks.size();
}

QVariant WiFiNetworkModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_networks.size())
        return QVariant();

    const WiFiNetwork &network = m_networks[index.row()];
    switch (role) {
    case SsidRole:
        return network.ssid();
    case SignalRole:
        return network.signal();
    case SecuredRole:
        return network.secured();
    case ConnectedRole:
        return network.connected();
    case BssidRole:
        return network.bssid();
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> WiFiNetworkModel::roleNames() const
{
    QHash<int, QByteArray> roles;
    roles[SsidRole] = "ssid";
    roles[SignalRole] = "signal";
    roles[SecuredRole] = "secured";
    roles[ConnectedRole] = "connected";
    roles[BssidRole] = "bssid";
    return roles;
}

// ============================================================================
// WiFiManager Implementation
// ============================================================================

WiFiManager::WiFiManager(QObject *parent)
    : QObject(parent)
    , m_networksModel(new WiFiNetworkModel(this))
    , m_scanProcess(nullptr)
    , m_connectProcess(nullptr)
    , m_statusTimer(new QTimer(this))
    , m_wifiEnabled(true)
    , m_scanning(false)
    , m_connecting(false)
    , m_scriptPath("/opt/gopoint-apps/scripts/wifi")
{
    qDebug() << "=== WiFiManager Initialization ===";

    // Detect WiFi interface
    m_wifiInterface = getWifiInterface();
    qDebug() << "WiFi interface:" << m_wifiInterface;
    qDebug() << "Script path:" << m_scriptPath;

    // Check connection status periodically
    connect(m_statusTimer, &QTimer::timeout, this, &WiFiManager::checkConnectionStatus);
    connect(m_statusTimer, &QTimer::timeout, this, &WiFiManager::updateInterfaceAddresses);
    m_statusTimer->start(5000); // Check every 5 seconds

    // Initial status check and scan
    checkConnectionStatus();
    updateInterfaceAddresses();
    QTimer::singleShot(1000, this, &WiFiManager::scanNetworks);
}

WiFiManager::~WiFiManager()
{
    if (m_scanProcess) {
        m_scanProcess->kill();
        m_scanProcess->deleteLater();
    }
    if (m_connectProcess) {
        m_connectProcess->kill();
        m_connectProcess->deleteLater();
    }
}

void WiFiManager::setWifiEnabled(bool enabled)
{
    if (m_wifiEnabled == enabled)
        return;

    qDebug() << "setWifiEnabled:" << enabled;

    m_wifiEnabled = enabled;
    emit wifiEnabledChanged();

    if (enabled) {
        setStatusMessage("WiFi enabled");
        // Don't auto-scan, let user click scan button
    } else {
        setStatusMessage("WiFi disabled");
        m_networksModel->clear();
        m_currentSsid.clear();
        m_ipAddress.clear();
        emit currentSsidChanged();
        emit ipAddressChanged();
    }
}

QString WiFiManager::getWifiInterface()
{
    // Check common NXP interfaces
    QStringList interfaces = {"mlan0", "wlan0", "wlp1s0"};

    for (const QString &iface : interfaces) {
        QProcess check;
        check.start("ip", QStringList() << "link" << "show" << iface);
        check.waitForFinished();
        if (check.exitCode() == 0) {
            qDebug() << "Found WiFi interface:" << iface;
            return iface;
        }
    }

    qWarning() << "No WiFi interface found, using default: mlan0";
    return "mlan0";
}

void WiFiManager::scanNetworks()
{
    qDebug() << "=== scanNetworks() ===";

    if (m_scanning) {
        qDebug() << "Scan already in progress";
        return;
    }

    m_scanning = true;
    emit scanningChanged();
    setStatusMessage("Scanning for networks...");

    if (m_scanProcess) {
        m_scanProcess->kill();
        m_scanProcess->deleteLater();
    }

    m_scanProcess = new QProcess(this);
    connect(m_scanProcess, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            this, &WiFiManager::onScanFinished);

    // Use wifiscan.sh script
    QString scanScript = m_scriptPath + "/wifiscan.sh";
    
    qDebug() << "Running:" << scanScript << m_wifiInterface;
    m_scanProcess->start("sh", QStringList() << scanScript << m_wifiInterface);
}

void WiFiManager::onScanFinished(int exitCode, QProcess::ExitStatus status)
{
    qDebug() << "=== onScanFinished() ===";
    qDebug() << "Exit code:" << exitCode;
    qDebug() << "Status:" << status;

    m_scanning = false;
    emit scanningChanged();

    QString output = m_scanProcess->readAll();
    qDebug() << "Output length:" << output.length();

    // Save to file for debugging
    QFile debugFile("/tmp/qt_scan_output.txt");
    if (debugFile.open(QIODevice::WriteOnly)) {
        debugFile.write(output.toUtf8());
        debugFile.close();
        qDebug() << "Scan output saved to /tmp/qt_scan_output.txt";
    }

    if (exitCode == 0 && !output.isEmpty()) {
        parseIwlistScanOutput(output);
        int count = m_networksModel->rowCount();
        setStatusMessage(QString("Found %1 networks").arg(count));
    } else {
        setStatusMessage("Scan failed - check /tmp/wifiscan.log");
        qWarning() << "WiFi scan failed";
    }

    m_scanProcess->deleteLater();
    m_scanProcess = nullptr;
}

void WiFiManager::parseIwlistScanOutput(const QString &output)
{
    qDebug() << "=== parseIwlistScanOutput() ===";
    m_networksModel->clear();

    QStringList lines = output.split('\n');
    QString currentSsid;
    QString currentBssid;
    int currentSignal = -100;
    bool currentSecured = false;

    for (int i = 0; i < lines.size(); i++) {
        QString line = lines[i];
        QString trimmed = line.trimmed();

        // New BSS entry - save previous and start new
        if (trimmed.startsWith("BSS ")) {
            // Save previous entry if valid
            if (!currentSsid.isEmpty() && !currentSsid.startsWith("*")) {
                int signalStrength = signalToStrength(currentSignal);
                bool connected = (currentSsid == m_currentSsid);

                qDebug() << "Found:" << currentSsid 
                         << "Signal:" << currentSignal << "dBm (" << signalStrength << "/4)"
                         << "Secured:" << currentSecured;

                WiFiNetwork network(currentSsid, signalStrength, currentSecured, connected, currentBssid);
                m_networksModel->addNetwork(network);
            }

            // Extract BSSID from "BSS aa:bb:cc:dd:ee:ff(on mlan0)"
            QRegularExpression bssidRegex("BSS ([0-9a-fA-F:]{17})");
            QRegularExpressionMatch match = bssidRegex.match(trimmed);
            if (match.hasMatch()) {
                currentBssid = match.captured(1);
            }

            // Reset for new entry
            currentSsid.clear();
            currentSignal = -100;
            currentSecured = false;
        }
        // SSID line: "SSID: NetworkName" (ignore lines starting with *)
        else if (trimmed.startsWith("SSID: ")) {
            QString ssid = trimmed.mid(6).trimmed(); // Remove "SSID: "
            // Ignore metadata lines like "* SSID List", "* UTF-8 SSID"
            if (!ssid.isEmpty() && !ssid.startsWith("*")) {
                currentSsid = ssid;
            }
        }
        // Signal strength: "signal: -XX.00 dBm"
        else if (trimmed.startsWith("signal: ")) {
            QRegularExpression signalRegex("signal:\\s*(-?\\d+)");
            QRegularExpressionMatch match = signalRegex.match(trimmed);
            if (match.hasMatch()) {
                currentSignal = match.captured(1).toInt();
            }
        }
        // Security indicators
        else if (trimmed.startsWith("RSN:") || trimmed.startsWith("WPA:")) {
            currentSecured = true;
        }
        else if (trimmed.startsWith("capability: ")) {
            // Check for Privacy flag in capability
            if (trimmed.contains("Privacy", Qt::CaseInsensitive)) {
                currentSecured = true;
            }
        }
    }

    // Don't forget the last entry!
    if (!currentSsid.isEmpty() && !currentSsid.startsWith("*")) {
        int signalStrength = signalToStrength(currentSignal);
        bool connected = (currentSsid == m_currentSsid);

        qDebug() << "Found:" << currentSsid 
                 << "Signal:" << currentSignal << "dBm (" << signalStrength << "/4)"
                 << "Secured:" << currentSecured;

        WiFiNetwork network(currentSsid, signalStrength, currentSecured, connected, currentBssid);
        m_networksModel->addNetwork(network);
    }

    qDebug() << "Total networks:" << m_networksModel->rowCount();
}

// Typical WiFi signal ranges from -30 (excellent) to -90 (poor)
int WiFiManager::signalToStrength(int signalDbm)
{
    // Convert dBm to 0-4 bars
    if (signalDbm >= -50) return 4;  // Excellent
    if (signalDbm >= -60) return 3;  // Good
    if (signalDbm >= -70) return 2;  // Fair
    if (signalDbm >= -80) return 1;  // Weak
    return 0;  // Very weak
}

void WiFiManager::connectToNetwork(const QString &ssid, const QString &password)
{
    qDebug() << "=== connectToNetwork() ===";
    qDebug() << "SSID:" << ssid;

    if (m_connecting) {
        setStatusMessage("Connection already in progress");
        return;
    }

    m_connecting = true;
    emit connectingChanged();
    setStatusMessage(QString("Connecting to %1...").arg(ssid));

    if (m_connectProcess) {
        m_connectProcess->kill();
        m_connectProcess->deleteLater();
    }

    m_connectProcess = new QProcess(this);
    connect(m_connectProcess, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            this, &WiFiManager::onConnectFinished);

    // Use wificonnect.sh script
    QString connectScript = m_scriptPath + "/wificonnect.sh";

    QStringList args;
    args << connectScript << ssid << password << m_wifiInterface;

    qDebug() << "Running:" << connectScript << ssid << m_wifiInterface;
    m_connectProcess->start("sh", args);
}

void WiFiManager::onConnectFinished(int exitCode, QProcess::ExitStatus status)
{
    qDebug() << "=== onConnectFinished() ===";
    qDebug() << "Exit code:" << exitCode;

    m_connecting = false;
    emit connectingChanged();

    QString output = m_connectProcess->readAllStandardOutput();
    QString error = m_connectProcess->readAllStandardError();

    qDebug() << "Output:" << output;
    if (!error.isEmpty()) {
        qDebug() << "Errors:" << error;
    }

    if (exitCode == 0) {
        // Connection successful
        checkConnectionStatus();
        setStatusMessage("Connected successfully");
        emit connectionSuccess(m_currentSsid);

        // Rescan to update connection status
        QTimer::singleShot(2000, this, &WiFiManager::scanNetworks);
    } else {
        setStatusMessage("Connection failed");
        emit connectionFailed("Failed to connect");
        qWarning() << "Connection failed";
    }

    m_connectProcess->deleteLater();
    m_connectProcess = nullptr;
}

void WiFiManager::disconnectNetwork()
{
    qDebug() << "=== disconnectNetwork() ===";

    if (m_currentSsid.isEmpty()) {
        setStatusMessage("Not connected to any network");
        return;
    }

    setStatusMessage("Disconnecting...");

    // Use wifidisconnect.sh script
    QString disconnectScript = m_scriptPath + "/wifidisconnect.sh";
    QProcess *process = new QProcess(this);
    process->start("sh", QStringList() << disconnectScript << m_wifiInterface);

    connect(process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            [this, process](int exitCode, QProcess::ExitStatus status) {
        if (exitCode == 0) {
            m_networksModel->updateNetwork(m_currentSsid, false);
            m_currentSsid.clear();
            m_ipAddress.clear();
            emit currentSsidChanged();
            emit ipAddressChanged();
            setStatusMessage("Disconnected");

        // Rescan
            QTimer::singleShot(2000, this, &WiFiManager::scanNetworks);
        } else {
            setStatusMessage("Failed to disconnect");
        }
        process->deleteLater();
    });
}

void WiFiManager::forgetNetwork(const QString &ssid)
{
    qDebug() << "=== forgetNetwork() ===" << ssid;

    if (ssid == m_currentSsid) {
        disconnectNetwork();
    }

    setStatusMessage(QString("Forgot %1").arg(ssid));
}

void WiFiManager::checkConnectionStatus()
{
    // Use wifistatus.sh script
    QString statusScript = m_scriptPath + "/wifistatus.sh";

    QProcess *process = new QProcess(this);
    process->start("sh", QStringList() << statusScript << m_wifiInterface);

    connect(process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            [this, process](int exitCode, QProcess::ExitStatus status) {
        QString output = process->readAllStandardOutput().trimmed();
        if (output.startsWith("CONNECTED:")) {
            QStringList parts = output.split(':');
            if (parts.size() >= 3) {
                QString ssid = parts[1];
                QString ip = parts[2];

                if (m_currentSsid != ssid) {
                    QString oldSsid = m_currentSsid;
                    m_currentSsid = ssid;

                    if (!oldSsid.isEmpty()) {
                        m_networksModel->updateNetwork(oldSsid, false);
                    }
                    m_networksModel->updateNetwork(ssid, true);
                    emit currentSsidChanged();
                }
                
                if (m_ipAddress != ip) {
                    m_ipAddress = ip;
                    emit ipAddressChanged();
                }
            }
        } else {
            if (!m_currentSsid.isEmpty()) {
                m_networksModel->updateNetwork(m_currentSsid, false);
                m_currentSsid.clear();
                m_ipAddress.clear();
                emit currentSsidChanged();
                emit ipAddressChanged();
            }
        }

        process->deleteLater();
    });
}

void WiFiManager::updateInterfaceAddresses()
{
    // Query all IPv4 addresses in a single call
    QProcess *process = new QProcess(this);
    process->start("ip", QStringList() << "-o" << "-4" << "addr" << "show");

    connect(process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            [this, process](int exitCode, QProcess::ExitStatus status) {
        Q_UNUSED(exitCode)
        Q_UNUSED(status)

        const QString output = QString::fromLocal8Bit(process->readAllStandardOutput());
        process->deleteLater();

        QString ethernet;
        QString wifi;

        const QStringList lines = output.split('\n', Qt::SkipEmptyParts);
        for (const QString &line : lines) {
            // Tokenized "ip -o" line: "<idx>: <iface> inet <addr>/<prefix> ..."
            const QStringList tokens = line.split(QRegularExpression("\\s+"), Qt::SkipEmptyParts);
            int inetIdx = tokens.indexOf("inet");
            if (inetIdx < 0 || inetIdx + 1 >= tokens.size() || inetIdx < 1)
                continue;

            const QString iface = tokens[1];
            QString ip = tokens[inetIdx + 1];
            // Strip the CIDR suffix (e.g. "192.168.1.64/24" -> "192.168.1.64").
            int slash = ip.indexOf('/');
            if (slash >= 0)
                ip = ip.left(slash);

            if (iface == "lo")
                continue;

            // Wired: eth* / en*. Wireless: wl* / mlan* / wlan*.
            if (ethernet.isEmpty() && (iface.startsWith("eth") || iface.startsWith("en"))) {
                ethernet = ip;
            } else if (wifi.isEmpty()
                       && (iface.startsWith("wl") || iface.startsWith("mlan"))) {
                wifi = ip;
            }
        }

        if (ethernet != m_ethernetAddress) {
            m_ethernetAddress = ethernet;
            emit ethernetAddressChanged();
        }
        if (wifi != m_wifiAddress) {
            m_wifiAddress = wifi;
            emit wifiAddressChanged();
        }
    });
}

void WiFiManager::setStatusMessage(const QString &message)
{
    if (m_statusMessage != message) {
        m_statusMessage = message;
        emit statusMessageChanged();
        qDebug() << "WiFi Status:" << message;
    }
}