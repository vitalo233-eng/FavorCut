/*
    SPDX-FileCopyrightText: 2025 Julius Künzel <julius.kuenzel@kde.org>
    SPDX-License-Identifier: GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include <QColor>
#include <QIcon>
#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QVariantMap>
#include <QtQmlIntegration>

class UiUtils : public QObject
{
    Q_OBJECT
    QML_SINGLETON
    QML_ELEMENT

    Q_PROPERTY(QFont fixedFont READ getFixedFont CONSTANT)
    Q_PROPERTY(QFont smallestReadableFont READ getSmallestReadableFont CONSTANT)
    Q_PROPERTY(QVariantMap theme READ theme CONSTANT)
    Q_PROPERTY(bool animations READ animations CONSTANT)
    Q_PROPERTY(QColor playhead READ playhead CONSTANT)
    Q_PROPERTY(qreal baseSizeMedium READ getBaseSizeMedium CONSTANT)

public:
    /// Movement is wished for in the settings of the system.
    bool animations() const;
    /// Colours, and the lengths of quick and calm movements.
    QVariantMap theme() const;
    QColor playhead() const { return QColor(0xFF5A4F); }
    static UiUtils *instance();
    static UiUtils *create(QQmlEngine *, QJSEngine *);

    [[nodiscard]] QFont getFixedFont();
    [[nodiscard]] QFont getSmallestReadableFont();
    [[nodiscard]] qreal getBaseSizeMedium();

private:
    static bool containsNonLetter(const QString &str);

public: // STATIC
    /** @returns a rotated version of the icon associated with @param iconName.
     *  It will be of size @param iconSize and @param rotation.
     */
    static QIcon rotatedIcon(const QString &iconName, const QSize iconSize, qreal rotation = -90);
    /** @returns a user selected filename to save stuff. Ensures the requested file extension is always appended to the filename
     */
    static QString getSaveFileName(QWidget *parent = nullptr, const QString &caption = QString(), const QString &dir = QString(),
                                   const QString &filter = QString(), const QString &extension = QString());
    static const QStringList getProxyForbiddenParams();
    static const QStringList getRenderForbiddenParams();
    static const QStringList getProxySafeParams();
    static bool isTrustedProxyProfile(const QString &originalProxyData, const QString &extension, QString *profileMessage);
    static QStringList checkUnknownProxyParams(QString proxyData);
    static void addSafeParameters(QStringList unknownParams);
};
