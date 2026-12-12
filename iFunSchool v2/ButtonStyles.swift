//
//  ButtonStyles.swift
//  iFunSchool
//
//  Created by Wojciech Beling on 28/07/2026.
//  Copyright © 2026 Beling.pl. All rights reserved.
//

import SwiftUI

// MARK: - Dedicated tvOS Border Button Style
struct TVOSButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 12
    var lineWidth: CGFloat = 1.0

    func makeBody(configuration: Configuration) -> some View {
        TVOSButtonBody(configuration: configuration, cornerRadius: cornerRadius, lineWidth: lineWidth)
    }
}

private struct TVOSButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let cornerRadius: CGFloat
    let lineWidth: CGFloat

    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    private var borderColor: Color {
        if isFocused {
            return colorScheme == .dark ? .white : .black
        } else {
            return Color.gray.opacity(0.35)
        }
    }

    var body: some View {
        configuration.label
            .scaleEffect(isFocused ? 1.04 : (configuration.isPressed ? 0.96 : 1.0))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColor, lineWidth: lineWidth)
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Filter Chip Button Style
struct FunChipButtonStyle: ButtonStyle {
    var isSelected: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        FunChipButtonBody(configuration: configuration, isSelected: isSelected)
    }
}

private struct FunChipButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let isSelected: Bool
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    private var borderColor: Color {
        #if os(tvOS)
        return isFocused ? (colorScheme == .dark ? .white : .black) : Color.gray.opacity(0.35)
        #else
        return isFocused ? (isSelected ? Color.white : Color.blue) : Color.clear
        #endif
    }

    private var borderWidth: CGFloat {
        #if os(tvOS)
        return 1.0
        #else
        return isFocused ? 2.5 : 0
        #endif
    }

    var body: some View {
        configuration.label
            .scaleEffect(isFocused ? 1.08 : (configuration.isPressed ? 0.95 : 1.0))
            .shadow(color: isFocused ? Color.blue.opacity(0.5) : Color.clear, radius: isFocused ? 6 : 0)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Action Button Style (Start Game, Play Again, Unlock in Shop)
struct FunActionButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 12
    var scaleOnFocus: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        FunActionButtonBody(configuration: configuration, cornerRadius: cornerRadius, scaleOnFocus: scaleOnFocus)
    }
}

private struct FunActionButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let cornerRadius: CGFloat
    var scaleOnFocus: Bool = true
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    #if os(tvOS)
    private var tvOSBackgroundColor: Color {
        if isFocused {
            return colorScheme == .light ? Color(red: 24/255, green: 24/255, blue: 28/255) : Color.white
        } else {
            return scaleOnFocus ? (colorScheme == .light ? Color.black.opacity(0.08) : Color.white.opacity(0.12)) : Color.clear
        }
    }

    private var tvOSForegroundColor: Color {
        if isFocused {
            return colorScheme == .light ? Color.white : Color.black
        } else {
            return .primary
        }
    }
    #endif

    var body: some View {
        #if os(tvOS)
        configuration.label
            .foregroundColor(tvOSForegroundColor)
            .environment(\.colorScheme, isFocused ? (colorScheme == .light ? .dark : .light) : colorScheme)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(tvOSBackgroundColor)
            )
            .scaleEffect((isFocused && scaleOnFocus) ? 1.05 : (configuration.isPressed ? 0.96 : 1.0))
            .shadow(
                color: (isFocused && scaleOnFocus) ? (colorScheme == .light ? Color.black.opacity(0.35) : Color.white.opacity(0.25)) : Color.clear,
                radius: (isFocused && scaleOnFocus) ? 10 : 0,
                y: (isFocused && scaleOnFocus) ? 4 : 0
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        #else
        configuration.label
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(isFocused ? Color.white : Color.clear, lineWidth: isFocused ? 2.5 : 0)
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        #endif
    }
}


struct FunBuyButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 12

    func makeBody(configuration: Configuration) -> some View {
        FunBuyButtonBody(configuration: configuration, cornerRadius: cornerRadius)
    }
}

private struct FunBuyButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let cornerRadius: CGFloat
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    private var borderColor: Color {
        #if os(tvOS)
        return isFocused ? (colorScheme == .dark ? .white : .black) : Color.gray.opacity(0.35)
        #else
        return isFocused ? Color.white : Color.clear
        #endif
    }

    private var borderWidth: CGFloat {
        #if os(tvOS)
        return 0.0
        #else
        return isFocused ? 2.5 : 0
        #endif
    }

    var body: some View {
        configuration.label
            .scaleEffect(isFocused ? 1.00 : (configuration.isPressed ? 0.96 : 0.9))
            //.shadow(color: isFocused ? Color.blue.opacity(0.6) : Color.black.opacity(0.1), radius: isFocused ? 8 : 2, y: isFocused ? 4 : 1)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Game Answer Option Button Style
struct FunAnswerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        FunAnswerButtonBody(configuration: configuration)
    }
}

private struct FunAnswerButtonBody: View {
    let configuration: ButtonStyle.Configuration
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    private var borderColor: Color {
        #if os(tvOS)
        return isFocused ? (colorScheme == .dark ? .white : .black) : Color.gray.opacity(0.35)
        #else
        return isFocused ? Color.blue : Color.clear
        #endif
    }

    private var borderWidth: CGFloat {
        #if os(tvOS)
        return 1.0
        #else
        return isFocused ? 3 : 0
        #endif
    }

    var body: some View {
        configuration.label
//            .scaleEffect(isFocused ? 1.04 : (configuration.isPressed ? 0.96 : 1.0))
            .shadow(color: isFocused ? Color.blue.opacity(0.5) : Color.black.opacity(0.04), radius: isFocused ? 8 : 4, y: isFocused ? 4 : 2)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Expandable Game Row Button Style
struct FunRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        FunRowButtonBody(configuration: configuration)
    }
}

private struct FunRowButtonBody: View {
    let configuration: ButtonStyle.Configuration
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    private var borderColor: Color {
        #if os(tvOS)
        return isFocused ? (colorScheme == .dark ? .white : .black) : Color.gray.opacity(0.35)
        #else
        return isFocused ? Color.blue : Color.clear
        #endif
    }

    private var borderWidth: CGFloat {
        #if os(tvOS)
        return 1.0
        #else
        return isFocused ? 2 : 0
        #endif
    }

    var body: some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isFocused ? FunColors.fillColor.opacity(0.8) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .scaleEffect(isFocused ? 1.02 : (configuration.isPressed ? 0.98 : 1.0))
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Navigation Header Icon Button Style
struct FunHeaderButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        FunHeaderButtonBody(configuration: configuration)
    }
}

private struct FunHeaderButtonBody: View {
    let configuration: ButtonStyle.Configuration
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    #if os(tvOS)
    private var tvOSBackgroundColor: Color {
        if isFocused {
            return colorScheme == .light ? Color(red: 24/255, green: 24/255, blue: 28/255) : Color.white
        } else {
            return Color.clear
        }
    }

    private var tvOSForegroundColor: Color {
        if isFocused {
            return colorScheme == .light ? Color.white : Color.black
        } else {
            return .primary
        }
    }

    private var brightnessAdjustment: Double {
        if isFocused {
            return colorScheme == .light ? 1.0 : -1.0
        } else {
            return 0.0
        }
    }
    #endif

    var body: some View {
        #if os(tvOS)
        configuration.label
            .foregroundColor(tvOSForegroundColor)
            .brightness(brightnessAdjustment)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(minWidth: 44, minHeight: 44)
            .background(
                Capsule()
                    .fill(tvOSBackgroundColor)
            )
            .scaleEffect(isFocused ? (configuration.isPressed ? 1.05 : 1.15) : (configuration.isPressed ? 0.92 : 1.0))
            .shadow(
                color: isFocused ? (colorScheme == .light ? Color.black.opacity(0.35) : Color.white.opacity(0.25)) : Color.clear,
                radius: isFocused ? 8 : 0,
                y: isFocused ? 4 : 0
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        #else
        configuration.label
            .padding(6)
            .background(
                Circle()
                    .fill(isFocused ? FunColors.fillColor : Color.clear)
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        #endif
    }
}

// MARK: - Grid Tile Button Style
struct FunGridTileButtonStyle: ButtonStyle {
    var isSelected: Bool = false
    var accentColor: Color = .blue
    var cornerRadius: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        FunGridTileButtonBody(
            configuration: configuration,
            isSelected: isSelected,
            accentColor: accentColor,
            cornerRadius: cornerRadius
        )
    }
}

private struct FunGridTileButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let isSelected: Bool
    let accentColor: Color
    let cornerRadius: CGFloat

    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    private var borderColor: Color {
        #if os(tvOS)
        if isFocused {
            return colorScheme == .dark ? .white : .black
        } else if isSelected {
            return accentColor
        } else {
            return Color.gray.opacity(0.3)
        }
        #else
        if isSelected {
            return accentColor
        } else if isFocused {
            return accentColor.opacity(0.8)
        } else {
            return Color.primary.opacity(0.08)
        }
        #endif
    }

    private var borderWidth: CGFloat {
        #if os(tvOS)
        return isFocused ? 3.0 : (isSelected ? 2.5 : 1.0)
        #else
        return (isSelected || isFocused) ? 2.0 : 1.0
        #endif
    }

    var body: some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(isSelected ? accentColor.opacity(0.10) : FunColors.bgColor2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .scaleEffect(isFocused ? 1.04 : (configuration.isPressed ? 0.96 : 1.0))
            .shadow(
                color: isFocused ? accentColor.opacity(0.35) : (isSelected ? accentColor.opacity(0.18) : Color.black.opacity(0.04)),
                radius: isFocused ? 8 : 4,
                y: isFocused ? 4 : 2
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Bottom Tab Bar Button Style
struct FunTabButtonStyle: ButtonStyle {
    var isSelected: Bool = false
    var accentColor: Color = .blue

    func makeBody(configuration: Configuration) -> some View {
        FunTabButtonBody(
            configuration: configuration,
            isSelected: isSelected,
            accentColor: accentColor
        )
    }
}

private struct FunTabButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let isSelected: Bool
    let accentColor: Color

    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        #if os(tvOS)
        let bgColor: Color = {
            if isFocused {
                return colorScheme == .light ? Color(red: 24/255, green: 24/255, blue: 28/255) : Color.white
            } else if isSelected {
                return accentColor.opacity(0.18)
            } else {
                return Color.clear
            }
        }()

        let fgColor: Color = {
            if isFocused {
                return colorScheme == .light ? .white : .black
            } else if isSelected {
                return accentColor
            } else {
                return .secondary
            }
        }()

        configuration.label
            .foregroundColor(fgColor)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(bgColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected && !isFocused ? accentColor.opacity(0.45) : Color.clear, lineWidth: 1.5)
            )
            .scaleEffect(isFocused ? (configuration.isPressed ? 0.98 : 1.06) : (configuration.isPressed ? 0.95 : 1.0))
            .shadow(
                color: isFocused ? (colorScheme == .light ? Color.black.opacity(0.32) : Color.white.opacity(0.22)) : Color.clear,
                radius: isFocused ? 10 : 0,
                y: isFocused ? 4 : 0
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        #else
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? accentColor.opacity(0.14) : (isFocused ? FunColors.fillColor : Color.clear))
            )
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: isSelected)
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        #endif
    }
}


