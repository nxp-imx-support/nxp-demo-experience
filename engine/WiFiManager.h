/****************************************************************************
**
** Copyright 2026 NXP
**
** SPDX-License-Identifier: BSD-3-Clause
**
****************************************************************************/

/**
 * @file WiFiManager.h
 * @brief WiFi network record, list model, and script-driven manager for
 *        scanning and connecting to wireless networks.
 */

#ifndef WIFIMANAGER_H
#define WIFIMANAGER_H

#include <QObject>
#include <QAbstractListModel>
#include <QProcess>
#include <QTimer>
#include <QStringList>

/**
 * @brief Plain data record describing a single discovered WiFi network.
 */
// WiFi Network data structure
class WiFiNetwork
{
public:
    /**
     * @brief Construct a WiFi network record.
     * @param ssid Network SSID.
     * @param signal Signal strength as bars (0-4).
     * @param secured Whether the network requires a passphrase.
     * @param connected Whether this network is currently connected.
     * @param bssid Optional BSSID (access point MAC).
     */
    WiFiNetwork(const QString &ssid, int signal, bool secured, bool connected, const QString &bssid = "");

    /** @brief Get the SSID. @return Network SSID. */
    QString ssid() const { return m_ssid; }
    /** @brief Get the signal strength. @return Signal bars (0-4). */
    int signal() const { return m_signal; }
    /** @brief Whether the network is secured. @return true if secured. */
    bool secured() const { return m_secured; }
    /** @brief Whether the network is connected. @return true if connected. */
    bool connected() const { return m_connected; }
    /** @brief Get the BSSID. @return Access point BSSID. */
    QString bssid() const { return m_bssid; }
    /**
     * @brief Update the connected state of the record.
     * @param connected New connected state.
     */
    void setConnected(bool connected) { m_connected = connected; }

private:
    QString m_ssid;
    int m_signal;      // 0-4 (signal strength bars)
    bool m_secured;
    bool m_connected;
    QString m_bssid;
};

/**
 * @brief Qt list model exposing discovered WiFiNetwork records to QML.
 */
// WiFi Networks List Model
class WiFiNetworkModel : public QAbstractListModel
{
    Q_OBJECT
    /** @brief Number of networks currently in the model. */
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)

public:
    /**
     * @brief Custom item roles exposing WiFiNetwork fields to views.
     */
    enum WiFiRoles {
        SsidRole = Qt::UserRole + 1,
        SignalRole,
        SecuredRole,
        ConnectedRole,
        BssidRole
    };

    /**
     * @brief Construct an empty network model.
     * @param parent Optional parent QObject.
     */
    explicit WiFiNetworkModel(QObject *parent = nullptr);

    /**
     * @brief Append a network to the model.
     * @param network Network record to add.
     */
    void addNetwork(const WiFiNetwork &network);
    /** @brief Remove all networks from the model. */
    void clear();
    /**
     * @brief Update the connected flag of a network by SSID.
     * @param ssid SSID of the network to update.
     * @param connected New connected state.
     */
    void updateNetwork(const QString &ssid, bool connected);

    /**
     * @brief Number of rows (networks) in the model.
     * @param parent Parent index (unused for list models).
     * @return Number of networks.
     */
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    /**
     * @brief Return the data for a given index and role.
     * @param index Model index of the requested item.
     * @param role Role identifier (see WiFiRoles).
     * @return Requested value wrapped in a QVariant.
     */
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;

signals:
    /** @brief Emitted when the number of networks changes. */
    void countChanged();

protected:
    /**
     * @brief Map custom roles to their QML-accessible role names.
     * @return Hash of role id to role name.
     */
    QHash<int, QByteArray> roleNames() const override;

private:
    QList<WiFiNetwork> m_networks;
};

/**
 * @brief WiFi controller that drives helper shell scripts to scan, connect,
 *        disconnect and forget networks, exposing state/results to QML.
 */
// Main WiFi Manager
class WiFiManager : public QObject
{
    Q_OBJECT
    /** @brief Whether the WiFi radio is enabled. */
    Q_PROPERTY(bool wifiEnabled READ wifiEnabled NOTIFY wifiEnabledChanged)
    /** @brief Whether a scan is currently in progress. */
    Q_PROPERTY(bool scanning READ scanning NOTIFY scanningChanged)
    /** @brief Whether a connection attempt is currently in progress. */
    Q_PROPERTY(bool connecting READ connecting NOTIFY connectingChanged)
    /** @brief SSID of the currently connected network. */
    Q_PROPERTY(QString currentSsid READ currentSsid NOTIFY currentSsidChanged)
    /** @brief Human-readable status message for the UI. */
    Q_PROPERTY(QString statusMessage READ statusMessage NOTIFY statusMessageChanged)
    /** @brief IP address assigned on the WiFi interface. */
    Q_PROPERTY(QString ipAddress READ ipAddress NOTIFY ipAddressChanged)
    /** @brief IP address assigned on the Ethernet interface. */
    Q_PROPERTY(QString ethernetAddress READ ethernetAddress NOTIFY ethernetAddressChanged)
    /** @brief IP address assigned on the WiFi interface, for menu display. */
    Q_PROPERTY(QString wifiAddress READ wifiAddress NOTIFY wifiAddressChanged)
    /** @brief Model of discovered networks for QML views. */
    Q_PROPERTY(WiFiNetworkModel* networksModel READ networksModel CONSTANT)

public:
    /**
     * @brief Construct the WiFi manager and initialize helper resources.
     * @param parent Optional parent QObject.
     */
    explicit WiFiManager(QObject *parent = nullptr);
    /** @brief Destructor; releases owned processes/timers. */
    ~WiFiManager();

    /** @brief Whether WiFi is enabled. @return true if enabled. */
    bool wifiEnabled() const { return m_wifiEnabled; }
    /**
     * @brief Enable or disable WiFi.
     * @param enabled New enabled state.
     */
    void setWifiEnabled(bool enabled);

    /** @brief Whether a scan is running. @return true while scanning. */
    bool scanning() const { return m_scanning; }
    /** @brief Whether a connection attempt is running. @return true while connecting. */
    bool connecting() const { return m_connecting; }
    /** @brief SSID of the connected network. @return Current SSID. */
    QString currentSsid() const { return m_currentSsid; }
    /** @brief Current status message. @return Status text. */
    QString statusMessage() const { return m_statusMessage; }
    /** @brief Current IP address. @return IP address string. */
    QString ipAddress() const { return m_ipAddress; }
    QString ethernetAddress() const { return m_ethernetAddress; }
    QString wifiAddress() const { return m_wifiAddress; }

    /** @brief Access the network list model. @return Pointer to the WiFiNetworkModel. */
    WiFiNetworkModel* networksModel() { return m_networksModel; }

    /**
     * @brief Start an asynchronous scan for available networks.
     */
    Q_INVOKABLE void scanNetworks();
    /**
     * @brief Connect to a network.
     * @param ssid Target network SSID.
     * @param password Passphrase for secured networks (empty for open networks).
     */
    Q_INVOKABLE void connectToNetwork(const QString &ssid, const QString &password = "");
    /**
     * @brief Disconnect from the current network.
     */
    Q_INVOKABLE void disconnectNetwork();
    /**
     * @brief Forget a saved network.
     * @param ssid SSID of the network to forget.
     */
    Q_INVOKABLE void forgetNetwork(const QString &ssid);

signals:
    /** @brief Emitted when the WiFi enabled state changes. */
    void wifiEnabledChanged();
    /** @brief Emitted when the scanning state changes. */
    void scanningChanged();
    /** @brief Emitted when the connecting state changes. */
    void connectingChanged();
    /** @brief Emitted when the connected SSID changes. */
    void currentSsidChanged();
    /** @brief Emitted when the status message changes. */
    void statusMessageChanged();
    /** @brief Emitted when the IP address changes. */
    void ipAddressChanged();
    /** @brief Emitted when the Ethernet IP address changes. */
    void ethernetAddressChanged();
    /** @brief Emitted when the WiFi IP address changes. */
    void wifiAddressChanged();
    /**
     * @brief Emitted when a connection succeeds.
     * @param ssid SSID that was connected.
     */
    void connectionSuccess(const QString &ssid);
    /**
     * @brief Emitted when a connection attempt fails.
     * @param error Error description.
     */
    void connectionFailed(const QString &error);

private slots:
    void onScanFinished(int exitCode, QProcess::ExitStatus status);
    void onConnectFinished(int exitCode, QProcess::ExitStatus status);
    void checkConnectionStatus();
    void updateInterfaceAddresses();

private:
    void setStatusMessage(const QString &message);
    void parseIwlistScanOutput(const QString &output);
    QString getWifiInterface();
    int signalToStrength(int signalDbm);

    WiFiNetworkModel *m_networksModel;
    QProcess *m_scanProcess;
    QProcess *m_connectProcess;
    QTimer *m_statusTimer;

    bool m_wifiEnabled;
    bool m_scanning;
    bool m_connecting;
    QString m_currentSsid;
    QString m_statusMessage;
    QString m_ipAddress;
    QString m_ethernetAddress;
    QString m_wifiAddress;
    QString m_wifiInterface;

    // Script paths
    QString m_scriptPath;
};

#endif // WIFIMANAGER_H