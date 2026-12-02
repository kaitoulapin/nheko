// SPDX-FileCopyrightText: Nheko Contributors
//
// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include <QColor>
#include <QPalette>
#include <QQmlEngine>

class Theme final : public QPalette
{
    Q_GADGET
    QML_ANONYMOUS

    Q_PROPERTY(QColor sidebar READ sidebar CONSTANT)
    Q_PROPERTY(QColor navigation READ navigation CONSTANT)
    Q_PROPERTY(QColor onNavigation READ onNavigation CONSTANT)
    Q_PROPERTY(QColor navigationActive READ navigationActive CONSTANT)
    Q_PROPERTY(QColor onNavigationActive READ onNavigationActive CONSTANT)
    Q_PROPERTY(QColor selection READ selection CONSTANT)
    Q_PROPERTY(QColor onSelection READ onSelection CONSTANT)
    Q_PROPERTY(QColor mutedText READ mutedText CONSTANT)
    Q_PROPERTY(QColor focusRing READ focusRing CONSTANT)
    Q_PROPERTY(QColor alternateButton READ alternateButton CONSTANT)
    Q_PROPERTY(QColor separator READ separator CONSTANT)
    Q_PROPERTY(QColor red READ red CONSTANT)
    Q_PROPERTY(QColor green READ green CONSTANT)
    Q_PROPERTY(QColor error READ error CONSTANT)
    Q_PROPERTY(QColor orange READ orange CONSTANT)
    Q_PROPERTY(QColor online READ online CONSTANT)
    Q_PROPERTY(QColor unavailable READ unavailable CONSTANT)
public:
    Theme() {}
    explicit Theme(QStringView theme);
    static QPalette paletteFromTheme(QStringView theme);

    QColor sidebar() const { return sidebar_; }
    QColor navigation() const { return navigation_; }
    QColor onNavigation() const { return onNavigation_; }
    QColor navigationActive() const { return navigationActive_; }
    QColor onNavigationActive() const { return onNavigationActive_; }
    QColor selection() const { return selection_; }
    QColor onSelection() const { return onSelection_; }
    QColor mutedText() const { return mutedText_; }
    QColor focusRing() const { return focusRing_; }
    QColor alternateButton() const { return alternateButton_; }
    QColor separator() const { return separator_; }
    QColor red() const { return red_; }
    QColor green() const { return green_; }
    QColor error() const { return error_; }
    QColor orange() const { return orange_; }
    QColor online() const { return QColor(0x00, 0xcc, 0x66); }
    QColor unavailable() const { return QColor(0xff, 0x99, 0x33); }

private:
    QColor sidebar_, navigation_, onNavigation_, navigationActive_, onNavigationActive_;
    QColor selection_, onSelection_, mutedText_, focusRing_;
    QColor separator_, red_, green_, error_, orange_, alternateButton_;
};
