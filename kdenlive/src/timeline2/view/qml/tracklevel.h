// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QElapsedTimer>
#include <QTimer>
#include <QVector>
#include <QtQuick/QQuickPaintedItem>

/** How loud a track is just now, standing in its head: jumps up, sinks slowly, keeps the highest for a while. */
class TrackLevel : public QQuickPaintedItem
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int trackId MEMBER m_track)

public:
    explicit TrackLevel(QQuickItem *parent = nullptr);
    void paint(QPainter *painter) override;

private:
    void step();
    int m_track = -1;
    QVector<double> m_now, m_shown, m_peak, m_held;
    QTimer m_next;
    QElapsedTimer m_clock, m_heard;
};
