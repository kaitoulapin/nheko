// SPDX-FileCopyrightText: Nheko Contributors
//
// SPDX-License-Identifier: GPL-3.0-or-later

#include <QGuiApplication>

#include "Theme.h"

QPalette
Theme::paletteFromTheme(QStringView theme)
{
    static QPalette original = QGuiApplication::palette();
    if (theme == u"light") {
        static QPalette lightActive = [] {
            QPalette lightActive(
              /*WindowText*/ QColor(0x202f29),
              /*Button*/ QColor(0xfffffd),
              /*Light*/ QColor(0xf4f5ef),
              /*Dark*/ QColor(0x51655b),
              /*Mid*/ QColor(0xd8ded5),
              /*Text*/ QColor(0x202f29),
              /*BrightText*/ QColor(0xffffff),
              /*Base*/ QColor(0xfffffd),
              /*Window*/ QColor(0xfcfcf8));
            lightActive.setColor(QPalette::AlternateBase, QColor(0xeff2ec));
            lightActive.setColor(QPalette::Highlight, QColor(0x286249));
            lightActive.setColor(QPalette::HighlightedText, QColor(0xffffff));
            lightActive.setColor(QPalette::Link, QColor(0x216447));
            lightActive.setColor(QPalette::ButtonText, QColor(0x43574b));
            lightActive.setColor(QPalette::PlaceholderText, QColor(0x5e6c63));
            lightActive.setColor(QPalette::ToolTipBase, lightActive.base().color());
            lightActive.setColor(QPalette::ToolTipText, lightActive.text().color());
            return lightActive;
        }();
        return lightActive;
    } else if (theme == u"dark") {
        static QPalette darkActive = [] {
            QPalette darkActive(
              /*WindowText*/ QColor(0xe5ece4),
              /*Button*/ QColor(0x25332c),
              /*Light*/ QColor(0xd4dfd6),
              /*Dark*/ QColor(0x101712),
              /*Mid*/ QColor(0x36463b),
              /*Text*/ QColor(0xe5ece4),
              /*BrightText*/ QColor(0xffffff),
              /*Base*/ QColor(0x18231e),
              /*Window*/ QColor(0x202c25));
            darkActive.setColor(QPalette::AlternateBase, QColor(0x29372e));
            darkActive.setColor(QPalette::Highlight, QColor(0x9ed8b1));
            darkActive.setColor(QPalette::HighlightedText, QColor(0x142f20));
            darkActive.setColor(QPalette::Link, QColor(0xa1dbb6));
            darkActive.setColor(QPalette::ButtonText, QColor(0xcad8cb));
            darkActive.setColor(QPalette::PlaceholderText, QColor(0xa9b8aa));
            darkActive.setColor(QPalette::ToolTipBase, darkActive.base().color());
            darkActive.setColor(QPalette::ToolTipText, darkActive.text().color());
            return darkActive;
        }();
        return darkActive;
    } else {
        return original;
    }
}

Theme::Theme(QStringView theme)
{
    auto p     = paletteFromTheme(theme);
    separator_ = p.mid().color();
    if (theme == u"light") {
        sidebar_           = QColor(0xf4f5ef);
        navigation_        = QColor(0x183a30);
        onNavigation_      = QColor(0xe6eee4);
        navigationActive_  = QColor(0x385d4d);
        selection_         = QColor(0xdeeadc);
        onSelection_       = QColor(0x204c34);
        mutedText_         = QColor(0x5d6b61);
        alternateButton_   = QColor(0xcc, 0xcc, 0xcc);
        red_               = QColor(0xa8, 0x23, 0x53);
        green_             = QColor(QColorConstants::Svg::green);
        orange_            = QColor(0xfc, 0xbe, 0x05);
        error_             = QColor(0xdd, 0x3d, 0x3d);
    } else if (theme == u"dark") {
        sidebar_           = QColor(0x1d2922);
        navigation_        = QColor(0x101e18);
        onNavigation_      = QColor(0xdbe9dc);
        navigationActive_  = QColor(0x354d40);
        selection_         = QColor(0x304739);
        onSelection_       = QColor(0xe2f5e4);
        mutedText_         = QColor(0xa6b7a9);
        alternateButton_   = QColor(0x41, 0x4A, 0x59);
        red_               = QColor(0xa8, 0x23, 0x53);
        green_             = QColor(QColorConstants::Svg::green);
        orange_            = QColor(0xfc, 0xc5, 0x3a);
        error_             = QColor(0xdd, 0x3d, 0x3d);
    } else {
        sidebar_           = p.window().color();
        navigation_        = p.window().color();
        onNavigation_      = p.windowText().color();
        navigationActive_  = p.alternateBase().color();
        selection_         = p.highlight().color();
        onSelection_       = p.highlightedText().color();
        mutedText_         = p.text().color();
        alternateButton_   = p.dark().color();
        red_               = QColor(QColorConstants::Svg::red);
        green_             = QColor(QColorConstants::Svg::green);
        orange_            = QColor(QColorConstants::Svg::orange); // SVG orange
        error_             = QColor(0xdd, 0x3d, 0x3d);
    }
}

#include "moc_Theme.cpp"
