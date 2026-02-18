import SwiftUI
import CallIdentifierSDK
import CallKit
import UIKit

struct ContentView: View {
    
    @StateObject private var viewModel = ContentViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header
                    headerSection

                    // Active Call Warning
                    if viewModel.isCallActive && viewModel.isBannerEnabled {
                        activeCallBanner
                    }
                    
                    // Status Card
                    statusCard

                    // Safety Warnings
                    safetyWarningsCard
                    
                    // Configuration Card
                    configurationCard
                    
                    // Actions
                    actionsSection
                    
                    // Instructions
                    instructionsSection
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Call Identifier")
            .alert(viewModel.alertTitle, isPresented: $viewModel.showAlert) {
                Button("OK") { }
            } message: {
                Text(viewModel.alertMessage)
            }
        }
        .onAppear {
            viewModel.checkStatus()
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "phone.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Customer Support Call Identifier")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            Text("Identifies incoming calls from your customer support")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 20)
    }
    
    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: viewModel.statusIcon)
                    .foregroundColor(viewModel.statusColor)
                Text("Status")
                    .font(.headline)
                Spacer()
            }
            
            Text(viewModel.statusMessage)
                .font(.body)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var configurationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Configuration")
                .font(.headline)
            
            Divider()
            
            configRow(label: "App Name", value: viewModel.config.appName)
            configRow(label: "Support Number", value: viewModel.config.customerSupportNumber)
            configRow(label: "Caller ID Label", value: viewModel.config.fullLabel)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var safetyWarningsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Safety Warnings")
                .font(.headline)

            Divider()

            Toggle("Show in-app banner", isOn: $viewModel.isBannerEnabled)
            Toggle("Show in-app alert", isOn: $viewModel.isAlertEnabled)
                .onChange(of: viewModel.isAlertEnabled) { enabled in
                    viewModel.updateAlertPreference(enabled)
                }
            if viewModel.isAlertEnabled {
                Picker("Alert behavior", selection: $viewModel.alertRepeatMode) {
                    ForEach(CallAlertRepeatMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var activeCallBanner: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.shield.fill")
                .foregroundColor(.white)
                .font(.title3)

            VStack(alignment: .leading, spacing: 6) {
                Text("Active call detected")
                    .font(.headline)
                    .foregroundColor(.white)
                Text("Do not share sensitive data or OTP with anyone.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red)
        .cornerRadius(12)
    }
    
    private func configRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.body)
        }
        .padding(.vertical, 4)
    }
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button(action: viewModel.checkStatus) {
                Label("Check Status", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Button(action: viewModel.reloadExtension) {
                Label("Reload Extension", systemImage: "arrow.triangle.2.circlepath")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Button(action: viewModel.openSettings) {
                Label("Open Settings", systemImage: "gear")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
    }
    
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Setup Instructions")
                .font(.headline)
            
            instructionStep(
                number: 1,
                text: "Tap 'Check Status' to verify the extension"
            )
            
            instructionStep(
                number: 2,
                text: "If disabled, tap 'Open Settings'"
            )
            
            instructionStep(
                number: 3,
                text: "Navigate to Phone → Call Blocking & Identification"
            )
            
            instructionStep(
                number: 4,
                text: "Toggle ON 'Call Identifier'"
            )
            
            instructionStep(
                number: 5,
                text: "Test by calling from +96562221022"
            )
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func instructionStep(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Color.blue)
                .clipShape(Circle())
            
            Text(text)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

// MARK: - ViewModel

enum CallAlertRepeatMode: String, CaseIterable, Identifiable {
    case oncePerCall
    case whenAppActive

    var id: String { rawValue }

    var title: String {
        switch self {
        case .oncePerCall:
            return "One-time per call"
        case .whenAppActive:
            return "Repeat on app active"
        }
    }
}

class ContentViewModel: ObservableObject {
    
    @Published var statusMessage: String = "Checking..."
    @Published var statusIcon: String = "questionmark.circle"
    @Published var statusColor: Color = .gray
    @Published var showAlert: Bool = false
    @Published var alertTitle: String = "Status"
    @Published var alertMessage: String = ""
    @Published var isCallActive: Bool = false
    @Published var isBannerEnabled: Bool = true
    @Published var isAlertEnabled: Bool = false
    @Published var alertRepeatMode: CallAlertRepeatMode = .oncePerCall
    
    let config = CallIdentifierSDK.shared.configuration
    private let callObserver = CallObserver()
    private var currentCallUUID: UUID?
    private var lastAlertedCallUUID: UUID?
    
    private let extensionIdentifier = "com.example.CallIdentifierSampleApp.CallDirectoryExtension"

    init() {
        callObserver.delegate = self
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func checkStatus() {
        CallIdentifierSDK.shared.requestAuthorization(
            extensionIdentifier: extensionIdentifier
        ) { [weak self] status in
            DispatchQueue.main.async {
                self?.updateUI(for: status)
            }
        }
    }
    
    func reloadExtension() {
        CallIdentifierSDK.shared.reloadExtension(
            extensionIdentifier: extensionIdentifier
        ) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.showAlert(
                        title: "Status",
                        message: "Extension reloaded successfully!\n\nCaller identification data has been updated."
                    )
                case .failure(let error):
                    self?.showAlert(
                        title: "Status",
                        message: "Failed to reload extension:\n\(error.localizedDescription)"
                    )
                }
                
                // Recheck status after reload
                self?.checkStatus()
            }
        }
    }
    
    func openSettings() {
        CallIdentifierSDK.shared.openCallBlockingSettings()
    }

    func updateAlertPreference(_ enabled: Bool) {
        guard enabled, isCallActive else { return }
        let callUUID = currentCallUUID

        switch alertRepeatMode {
        case .oncePerCall:
            if let callUUID, lastAlertedCallUUID != callUUID {
                showWarningAlert()
                lastAlertedCallUUID = callUUID
            } else if callUUID == nil {
                showWarningAlert()
            }
        case .whenAppActive:
            showWarningAlert()
        }
    }
    
    private func updateUI(for status: CallDirectoryStatus) {
        switch status {
        case .enabled:
            statusMessage = "✓ Call identification is active and ready"
            statusIcon = "checkmark.circle.fill"
            statusColor = .green
            
        case .disabled:
            statusMessage = "⚠️ Extension is disabled\n\nTap 'Open Settings' and enable the extension in Phone → Call Blocking & Identification"
            statusIcon = "exclamationmark.triangle.fill"
            statusColor = .orange
            
        case .unknown:
            statusMessage = "❓ Extension status is unknown\n\nThe extension may not be properly configured. Check your project setup."
            statusIcon = "questionmark.circle.fill"
            statusColor = .gray
            
        case .error(let error):
            statusMessage = "❌ Error checking status:\n\(error.localizedDescription)"
            statusIcon = "xmark.circle.fill"
            statusColor = .red
        }
    }
    
    private func showAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }

    private func showWarningAlert() {
        showAlert(
            title: "Security Warning",
            message: "Do not share sensitive data or OTP with anyone."
        )
    }

    private func handleCallConnected(_ call: CXCall) {
        currentCallUUID = call.uuid

        if isAlertEnabled {
            switch alertRepeatMode {
            case .oncePerCall:
                if lastAlertedCallUUID != call.uuid {
                    showWarningAlert()
                    lastAlertedCallUUID = call.uuid
                }
            case .whenAppActive:
                showWarningAlert()
            }
        }

    }

    @objc private func handleAppDidBecomeActive() {
        guard isCallActive, isAlertEnabled else { return }
        guard alertRepeatMode == .whenAppActive else { return }
        showWarningAlert()
    }
}

extension ContentViewModel: CallObserverDelegate {
    func callObserver(_ observer: CallObserver, callDidConnect call: CXCall) {
        DispatchQueue.main.async {
            self.isCallActive = true
            self.handleCallConnected(call)
        }
    }

    func callObserver(_ observer: CallObserver, callDidEnd call: CXCall) {
        DispatchQueue.main.async {
            self.isCallActive = false
            self.currentCallUUID = nil
            self.lastAlertedCallUUID = nil
        }
    }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
