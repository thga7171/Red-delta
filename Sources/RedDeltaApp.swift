import SwiftUI

@main
struct RedDeltaApp: App {
    var body: some Scene {
        WindowGroup {
            RedDeltaHome()
                .preferredColorScheme(.dark)
        }
    }
}

struct RedDeltaHome: View {
    @State private var selectedPage = 0
    @State private var isMinimized = false
    @State private var editorText = "print(\"Hello from Red Delta\")"
    @State private var consoleText = "Red Delta ready.\nDemo mode only."
    @State private var floatingOffset = CGSize.zero
    @State private var hapticsEnabled = true

    private let red = Color(red: 0.95, green: 0.12, blue: 0.16)
    private let deepRed = Color(red: 0.25, green: 0.035, blue: 0.045)
    private let panel = Color(red: 0.075, green: 0.055, blue: 0.06)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if !isMinimized {
                VStack(spacing: 0) {
                    header
                    HStack(spacing: 10) {
                        pageButton("PAGE 1", page: 0)
                        pageButton("PAGE 2", page: 1)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                    ScrollView {
                        if selectedPage == 0 {
                            editorPage
                        } else {
                            settingsPage
                        }
                    }
                    .padding(.top, 14)
                }
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.12, green: 0.025, blue: 0.035), .black],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(red.opacity(0.75), lineWidth: 1.2)
                )
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
            }

            if isMinimized {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        floatingButton
                    }
                }
                .padding(.trailing, 22)
                .padding(.bottom, 34)
            }
        }
        .tint(red)
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 11)
                    .fill(red)
                    .frame(width: 42, height: 42)
                Image(systemName: "bolt.fill")
                    .font(.system(size: 21, weight: .black))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("RED DELTA")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("EXECUTOR • DEMO EDITION")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(red.opacity(0.9))
            }

            Spacer()

            HStack(spacing: 5) {
                Circle().fill(Color.green).frame(width: 7, height: 7)
                Text("READY")
                    .font(.system(size: 9, weight: .heavy, design: .monospaced))
                    .foregroundStyle(.green)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .background(Color.green.opacity(0.10))
            .clipShape(Capsule())

            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    isMinimized = true
                }
            } label: {
                Image(systemName: "minus")
                    .font(.system(size: 15, weight: .black))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(deepRed)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
            }
            .accessibilityLabel("Minimize")
        }
        .padding(16)
        .background(Color.black.opacity(0.35))
    }

    private var editorPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("SCRIPT EDITOR", subtitle: "Write a simple demo message")

            VStack(spacing: 0) {
                HStack {
                    Circle().fill(Color.red).frame(width: 8, height: 8)
                    Circle().fill(Color.orange).frame(width: 8, height: 8)
                    Circle().fill(Color.green).frame(width: 8, height: 8)
                    Spacer()
                    Text("EDITOR.LUA")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.45))
                }
                .padding(12)

                TextEditor(text: $editorText)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color(red: 1, green: 0.58, blue: 0.58))
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 8)
                    .frame(minHeight: 170)
                    .background(Color.black.opacity(0.55))
            }
            .background(panel)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(red.opacity(0.35)))

            HStack(spacing: 10) {
                actionButton("RUN DEMO", icon: "play.fill", filled: true) {
                    runSafeDemo()
                }
                actionButton("CLEAR", icon: "trash", filled: false) {
                    editorText = ""
                    consoleText = "Editor cleared."
                }
            }

            VStack(alignment: .leading, spacing: 9) {
                sectionTitle("CONSOLE", subtitle: "Local demo output")
                Text(consoleText)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(Color.green.opacity(0.9))
                    .frame(maxWidth: .infinity, minHeight: 76, alignment: .topLeading)
                    .padding(13)
                    .background(Color.black.opacity(0.65))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.green.opacity(0.2)))
            }

            Text("This build is a standalone demo editor. It does not run injected code or interact with Roblox.")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.42))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
    }

    private var settingsPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("CONTROL PANEL", subtitle: "Red Delta preferences")

            settingRow(title: "Haptic feedback", detail: "Button feedback", icon: "waveform") {
                Toggle("", isOn: $hapticsEnabled).labelsHidden().tint(red)
            }

            settingRow(title: "Theme", detail: "Original red and black", icon: "paintpalette") {
                Text("RED")
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .foregroundStyle(red)
            }

            settingRow(title: "Window", detail: "Minimize to floating bolt", icon: "square.on.square") {
                Button("MINIMIZE") {
                    withAnimation(.spring()) { isMinimized = true }
                }
                .font(.system(size: 10, weight: .black))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(deepRed)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("ABOUT RED DELTA")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("A red-and-black mobile interface inspired by your original Admin Panel layout.")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.65))
                Text("Version 1.0 • Demo build")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(red)
            }
            .padding(15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(panel)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(red.opacity(0.3)))
        }
        .padding(16)
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
        }
    }

    private func pageButton(_ title: String, page: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.18)) { selectedPage = page }
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .black, design: .rounded))
                .tracking(1)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(selectedPage == page ? red : deepRed.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(red.opacity(selectedPage == page ? 0.9 : 0.25)))
        }
    }

    private func actionButton(_ title: String, icon: String, filled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(filled ? red : deepRed)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(red.opacity(0.6)))
        }
    }

    private func settingRow<Control: View>(title: String, detail: String, icon: String, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(red)
                .frame(width: 34, height: 34)
                .background(red.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                Text(detail).font(.system(size: 10)).foregroundStyle(.white.opacity(0.45))
            }
            Spacer()
            control()
        }
        .padding(13)
        .background(panel)
        .clipShape(RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).stroke(red.opacity(0.25)))
    }

    private var floatingButton: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                isMinimized = false
            }
        } label: {
            Image(systemName: "bolt.fill")
                .font(.system(size: 24, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(
                    LinearGradient(colors: [red, Color(red: 0.55, green: 0.02, blue: 0.06)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.35), lineWidth: 1))
                .shadow(color: red.opacity(0.45), radius: 12)
        }
        .offset(floatingOffset)
        .gesture(
            DragGesture()
                .onChanged { value in floatingOffset = value.translation }
                .onEnded { value in floatingOffset = value.translation }
        )
        .accessibilityLabel("Reopen Red Delta")
    }

    private func runSafeDemo() {
        let trimmed = editorText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("print("), let firstQuote = trimmed.firstIndex(of: "\""),
              let lastQuote = trimmed[trimmed.index(after: firstQuote)...].firstIndex(of: "\""),
              lastQuote > firstQuote else {
            consoleText = "Demo only: enter print(\"your message\") to display text."
            return
        }
        let message = String(trimmed[trimmed.index(after: firstQuote)..<lastQuote])
        consoleText = "> Running built-in print demo...\n" + message
    }
}
