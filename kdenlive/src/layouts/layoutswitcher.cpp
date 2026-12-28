/*
SPDX-FileCopyrightText: 2012 Jean-Baptiste Mardelle <jb@kdenlive.org>
SPDX-FileCopyrightText: 2014 Till Theato <root@ttill.de>
SPDX-FileCopyrightText: 2020 Julius Künzel <julius.kuenzel@kde.org>
SPDX-License-Identifier: GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include "layouts/layoutswitcher.h"
#include "favor/pagebar.h"

#include <KLocalizedString>

LayoutSwitcher::LayoutSwitcher(QWidget *parent)
    : QWidget(parent)
    , m_pages(new PageBar(this))
{
    auto *l = new QHBoxLayout(this);
    l->setContentsMargins(0, 0, 0, 0);
    l->addWidget(m_pages);
    connect(m_pages, &PageBar::chosen, this, &LayoutSwitcher::layoutSelected);
}

void LayoutSwitcher::setLayouts(const QList<QPair<QString, QString>> &layouts, const QString &currentLayout)
{
    // The way of the work: media, edit, effects, colour, sound; then the person's own pages.
    const QList<QPair<QString, QString>> ours = {{QStringLiteral("logging"), i18nc("page", "Media")},
                                                 {QStringLiteral("editing"), i18nc("page", "Edit")},
                                                 {QStringLiteral("effects"), i18n("Effects")},
                                                 {QStringLiteral("color"), i18n("Color")},
                                                 {QStringLiteral("audio"), i18n("Audio")}};
    QList<QPair<QString, QString>> pages, own;
    for (const auto &p : ours) {
        if (std::any_of(layouts.begin(), layouts.end(), [&](const auto &l) { return l.first == p.first; })) {
            pages << p;
        }
    }
    pages << qMakePair(QStringLiteral("deliver"), i18nc("page", "Export"));
    for (const auto &l : layouts) {
        if (std::none_of(ours.begin(), ours.end(), [&](const auto &p) { return l.first == p.first; })) {
            own << l;
        }
    }
    m_pages->setPages(pages + own, currentLayout);
}

QString LayoutSwitcher::currentLayout() const
{
    return m_pages->current();
}

void LayoutSwitcher::setCurrentLayout(const QString &layoutId)
{
    m_pages->setCurrent(layoutId);
}
