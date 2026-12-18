//
//  PermissionView.swift
//  SaneSideButtons
//
//  Created by Jan Hülsmann on 16.10.22.
//

import SwiftUI

struct PermissionView: View {
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack {
            VStack {
                Text("authorize_title")
                    .font(.title)
                    .fontWeight(.medium)
                Text("authorize_subtitle")
                    .font(.body)
                    .fontWeight(.medium)
            }
            .padding(.vertical, 10)
            ZStack(alignment: .top) {
                Rectangle()
                    .fill(Color.background)
                    .frame(width: 600, height: 240)
                PermissionContentView()
                    .padding(.vertical, 20)
            }

        }
        .background(.thinMaterial)
        .onReceive(self.timer) { _ in
            self.pollPermissions()
        }
    }

    private func pollPermissions() {
        do {
            try SwipeSimulator.shared.setupEventTap()
            NSApplication.shared.mainWindow?.close()
        } catch {
            return
        }
    }
}

struct PermissionContentView: View {
    @Environment(\.openURL) private var openURL

    /// System Settings panes. The legacy pane ID works on macOS 13 through 27.3.
    /// The suffix cases are appended to `privacy` to make the full URL.
    private enum SettingsPane: String {
        case privacy = "x-apple.systempreferences:com.apple.preference.security?Privacy"
        /// On macOS 27.3+ this opens "System & App Protection Override".
        case accessibilitySuffix = "_Accessibility"
        case inputMonitoringSuffix = "_ListenEvent"

        var url: URL? {
            switch self {
            case .privacy:
                URL(string: self.rawValue)
            case .accessibilitySuffix, .inputMonitoringSuffix:
                URL(string: Self.privacy.rawValue + self.rawValue)
            }
        }
    }

    /// On macOS 27.3+ users cannot add an app to Accessibility manually.
    /// Apps without "an entitlement to provide assistive technologies"
    /// must use "System & App Protection Override".
    /// Accessibility access is renamed System & App Protection Override
    /// in System Settings for apps that do not have an entitlement to
    /// provide assistive technologies.
    /// See: https://support.apple.com/en-us/148830
    private let a11yKey: String.LocalizationValue = {
        let override = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
        return ProcessInfo.processInfo.isOperatingSystemAtLeast(override) ? "macos_27.3" : "a11y"
    }()

    /// "Add SaneSideButtons to <Accessibility> & <Input Monitoring>", where each pane name is a link.
    private var addToText: AttributedString {
        var a11y = AttributedString(localized: self.a11yKey)
        a11y.link = SettingsPane.accessibilitySuffix.url
        a11y.underlineStyle = .single
        var inputMonitoring = AttributedString(localized: "input_monitoring")
        inputMonitoring.link = SettingsPane.inputMonitoringSuffix.url
        inputMonitoring.underlineStyle = .single
        return AttributedString(localized: "add_to \(a11y) \(inputMonitoring)")
    }

    var body: some View {
        VStack {
            Text("authorize_description")
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.bottom, 30)
            Grid {
                GridRow {
                    Image(systemName: "1.circle.fill")
                        .font(.title)
                        .foregroundColor(Color.gray)
                    Image(systemName: "2.circle.fill")
                        .font(.title)
                        .foregroundColor(Color.gray)
                    Image(systemName: "3.circle.fill")
                        .font(.title)
                        .foregroundColor(Color.gray)
                }
                GridRow {
                    Button {
                        // The bare "x-apple.systempreferences:" URL opens nothing on macOS 27.3.
                        if let url = NSWorkspace.shared.urlForApplication(
                            withBundleIdentifier: "com.apple.systempreferences"
                        ) {
                            NSWorkspace.shared.openApplication(at: url, configuration: .init())
                        }
                    } label: {
                        HStack {
                            Image(systemName: "gear")
                            Text("settings")
                                .font(.body)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.thinMaterial)
                                .shadow(radius: 2)
                        )
                    }.buttonStyle(.plain)

                    Button {
                        if let url = SettingsPane.privacy.url {
                            self.openURL(url)
                        }
                    } label: {
                        HStack {
                            Image(systemName: "hand.raised.fill")
                            Text("privacy")
                                .font(.body)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.thinMaterial)
                                .shadow(radius: 2)
                        )
                    }.buttonStyle(.plain)

                    HStack {
                        Image(systemName: "keyboard.badge.eye.fill")
                        Text(self.addToText)
                            .font(.body)
                            .multilineTextAlignment(.center)
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.thinMaterial)
                            .shadow(radius: 2)
                    )
                }.frame(width: 180, height: 90)
            }
        }
    }
}

#Preview {
    PermissionView()
}
