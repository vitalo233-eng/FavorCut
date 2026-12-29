// SPDX-License-Identifier: GPL-3.0-or-later
#include "tracklevel.h"
#include "audiomixer/iecscale.h"
#include "core.h"
#include "favor/favortheme.h"

#include <QPainter>
#include <cmath>

static constexpr double QUIET = -70;

TrackLevel::TrackLevel(QQuickItem *parent)
    : QQuickPaintedItem(parent)
{
    m_next.setInterval(16);
    connect(&m_next, &QTimer::timeout, this, &TrackLevel::step);
    connect(pCore.get(), &Core::audioLevelsAvailable, this, [this](const QMap<int, QVector<double>> &levels) {
        const auto it = levels.constFind(m_track);
        if (it == levels.cend() || !isVisible()) {
            return;
        }
        m_now = *it;
        m_heard.start();
        if (!m_next.isActive()) {
            m_clock.start();
            m_next.start();
        }
    });
}

void TrackLevel::step()
{
    const int many = qBound(1, int(m_now.size()), 2);
    m_shown.resize(many, QUIET);
    m_peak.resize(many, QUIET);
    m_held.resize(many, 0);
    const double dt = qMin(qint64(60), m_clock.restart()) / 1000.0;
    const bool heard = m_heard.isValid() && m_heard.elapsed() < 180; // standing makes no sound
    bool moves = heard;
    for (int i = 0; i < many; ++i) {
        const double now = heard && std::isfinite(m_now.at(i)) ? qBound(QUIET, m_now.at(i), 6.0) : QUIET;
        double &v = m_shown[i], &peak = m_peak[i];
        v = qMax(now, v - dt * 40);
        if (v >= peak) {
            peak = v;
            m_held[i] = 1.1;
        } else if ((m_held[i] -= dt) < 0) {
            peak = qMax(v, peak - dt * 40);
        }
        moves |= v > QUIET || peak > QUIET;
    }
    if (!moves) {
        m_next.stop();
    }
    update();
}

void TrackLevel::paint(QPainter *p)
{
    const auto &t = Favor::tokens();
    const int many = qMax(1, int(m_shown.size()));
    const double gap = 1.5, wide = (width() - (many - 1) * gap) / many;
    p->setRenderHint(QPainter::Antialiasing);
    p->setPen(Qt::NoPen);
    QLinearGradient light(0, height(), 0, 0);
    light.setColorAt(0, QColor(0x0F9D75));
    light.setColorAt(IEC_Scale(-18), QColor(0x34D399));
    light.setColorAt(IEC_Scale(-9), QColor(0xFBBF24));
    light.setColorAt(IEC_Scale(-3), QColor(0xFB923C));
    light.setColorAt(1, QColor(0xF87171));
    for (int i = 0; i < many; ++i) {
        const double x = i * (wide + gap);
        p->setBrush(t.window);
        p->drawRoundedRect(QRectF(x, 0, wide, height()), wide / 2, wide / 2);
        if (i >= m_shown.size()) {
            continue;
        }
        const double tall = height() * qBound(0.0, IEC_Scale(m_shown.at(i)), 1.0), top = height() * qBound(0.0, IEC_Scale(m_peak.at(i)), 1.0);
        if (m_shown.at(i) > QUIET + 1) {
            p->setBrush(light);
            p->drawRoundedRect(QRectF(x, height() - qMax(tall, wide), wide, qMax(tall, wide)), wide / 2, wide / 2);
        }
        if (m_peak.at(i) > QUIET + 1) {
            p->fillRect(QRectF(x, height() - top, wide, 1.5), light);
        }
    }
}
