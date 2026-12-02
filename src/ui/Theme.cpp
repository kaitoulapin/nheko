// SPDX-FileCopyrightText: Nheko Contributors
//
// SPDX-License-Identifier: GPL-3.0-or-later

#include <QGuiApplication>

#include "Theme.h"

namespace {
// Brand colors from resources/nheko.svg.
constexpr QColor iconCharcoal{0x33, 0x33, 0x33};
constexpr QColor iconBlue{0x87, 0xaa, 0xde};
constexpr QColor iconLightBlue{0xc0, 0xde, 0xf5};
}

QPalette
Theme::paletteFromTheme(QStringView theme)
{
    static QPalette original = QGuiApplication::palette();
    if (theme == u"light") {
        static QPalette lightActive = [] {
            QPalette lightActive(
              /*windowText*/ iconCharcoal,
              /*button*/ QColor(Qt::GlobalColor::white),
              /*light*/ QColor(0xef, 0xef, 0xef),
              /*dark*/ QColor(70, 77, 93),
              /*mid*/ QColor(220, 220, 220),
              /*text*/ iconCharcoal,
              /*bright_text*/ QColor(0xf2, 0xf5, 0xf8),
              /*base*/ QColor(Qt::GlobalColor::white),
              /*window*/ QColor(Qt::GlobalColor::white));
            lightActive.setColor(QPalette::AlternateBase, QColor(0xee, 0xee, 0xee));
            lightActive.setColor(QPalette::Highlight, iconBlue);
            lightActive.setColor(QPalette::HighlightedText, iconCharcoal);
            lightActive.setColor(QPalette::ToolTipBase, lightActive.base().color());
            lightActive.setColor(QPalette::ToolTipText, lightActive.text().color());
            lightActive.setColor(QPalette::Link, iconBlue.darker(180));
            lightActive.setColor(QPalette::ButtonText, QColor(0x55, 0x54, 0x59));
            lightActive.setColor(QPalette::PlaceholderText, lightActive.buttonText().color());
            return lightActive;
        }();
        return lightActive;
    } else if (theme == u"dark") {
        static QPalette darkActive = [] {
            QPalette darkActive(
              /*windowText*/ QColor(0xca, 0xcc, 0xd1),
              /*button*/ QColor(0x2d, 0x31, 0x39),
              /*light*/ QColor(0xca, 0xcc, 0xd1),
              /*dark*/ QColor(60, 70, 77),
              /*mid*/ QColor(0x48, 0x4b, 0x51),
              /*text*/ QColor(0xca, 0xcc, 0xd1),
              /*bright_text*/ QColor(0xf4, 0xf5, 0xf8),
              /*base*/ QColor(0x20, 0x22, 0x28),
              /*window*/ QColor(0x2d, 0x31, 0x39));
            darkActive.setColor(QPalette::AlternateBase, QColor(0x2d, 0x31, 0x39));
            darkActive.setColor(QPalette::Highlight, iconBlue);
            darkActive.setColor(QPalette::HighlightedText, iconCharcoal);
            darkActive.setColor(QPalette::ToolTipBase, darkActive.base().color());
            darkActive.setColor(QPalette::ToolTipText, darkActive.text().color());
            darkActive.setColor(QPalette::Link, iconLightBlue);
            darkActive.setColor(QPalette::ButtonText, darkActive.text().color());
            darkActive.setColor(QPalette::PlaceholderText, QColor(0xad, 0xb1, 0xb9));
            return darkActive;
        }();
        return darkActive;
    } else {
        return original;
    }
}

Theme::Theme(QStringView theme)
{
    const auto p        = paletteFromTheme(theme);
    const bool builtin  = theme == u"light" || theme == u"dark";
    separator_          = p.mid().color();
    navigation_         = builtin ? iconCharcoal : p.window().color();
    onNavigation_       = builtin ? QColor(Qt::white) : p.windowText().color();
    navigationActive_   = builtin ? iconBlue.darker(180) : p.highlight().color();
    onNavigationActive_ = builtin ? onNavigation_ : p.highlightedText().color();
    mutedText_          = builtin ? p.placeholderText().color() : p.text().color();
    focusRing_          = builtin ? p.link().color() : p.text().color();
    if (theme == u"light") {
        sidebar_         = p.window().color().darker(104);
        selection_       = iconLightBlue;
        onSelection_     = iconCharcoal;
        alternateButton_ = QColor(0xcc, 0xcc, 0xcc);
        red_             = QColor(0xa8, 0x23, 0x53);
        green_           = QColor(QColorConstants::Svg::green);
        orange_          = QColor(0xfc, 0xbe, 0x05);
        error_           = QColor(0xdd, 0x3d, 0x3d);
    } else if (theme == u"dark") {
        sidebar_         = p.window().color();
        selection_       = iconBlue.darker(260);
        onSelection_     = iconLightBlue;
        alternateButton_ = QColor(0x41, 0x4A, 0x59);
        red_             = QColor(0xa8, 0x23, 0x53);
        green_           = QColor(QColorConstants::Svg::green);
        orange_          = QColor(0xfc, 0xc5, 0x3a);
        error_           = QColor(0xdd, 0x3d, 0x3d);
    } else {
        sidebar_         = p.window().color();
        selection_       = p.highlight().color();
        onSelection_     = p.highlightedText().color();
        alternateButton_ = p.dark().color();
        red_             = QColor(QColorConstants::Svg::red);
        green_           = QColor(QColorConstants::Svg::green);
        orange_          = QColor(QColorConstants::Svg::orange); // SVG orange
        error_           = QColor(0xdd, 0x3d, 0x3d);
    }
}

#include "moc_Theme.cpp"
