import SwiftUI

struct AuthView: View {
    @Bindable var auth: AuthService
    @State private var pin = ""
    @State private var confirmPIN = ""
    @State private var isCreatingPIN = false
    @State private var errorText: String?

    var body: some View {
        ZStack {
            TrailTheme.ink.ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()
                Image(systemName: "mountain.2.fill").font(.system(size: 58)).foregroundStyle(TrailTheme.lime)
                Text("TREK JOURNAL").font(.caption.bold()).tracking(4).foregroundStyle(TrailTheme.lime)
                Text(isCreatingPIN || !auth.hasPIN ? "Create your trail key" : "Welcome back, explorer")
                    .font(.system(size: 29, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text("Your adventures, safely in one place.").foregroundStyle(.white.opacity(0.7))
                VStack(spacing: 14) {
                    SecureField("4-digit PIN", text: $pin).keyboardType(.numberPad).textContentType(.oneTimeCode)
                        .onChange(of: pin) { _, value in pin = String(value.filter(\.isNumber).prefix(4)) }
                        .padding().background(.white, in: RoundedRectangle(cornerRadius: 14))
                    if isCreatingPIN || !auth.hasPIN {
                        SecureField("Confirm PIN", text: $confirmPIN).keyboardType(.numberPad)
                            .onChange(of: confirmPIN) { _, value in confirmPIN = String(value.filter(\.isNumber).prefix(4)) }
                            .padding().background(.white, in: RoundedRectangle(cornerRadius: 14))
                    }
                    if let errorText { Text(errorText).font(.caption).foregroundStyle(.orange) }
                    if let message = auth.message { Text(message).font(.caption).foregroundStyle(.white.opacity(0.8)) }
                    Button(isCreatingPIN || !auth.hasPIN ? "Create secure PIN" : "Unlock journal") {
                        if isCreatingPIN || !auth.hasPIN {
                            guard pin.count == 4, confirmPIN == pin else {
                                errorText = "Enter and confirm the same 4-digit PIN."
                                return
                            }
                            guard auth.savePIN(pin) else {
                                errorText = "Could not securely save PIN. Try again."
                                return
                            }
                            auth.isUnlocked = true
                            auth.message = nil
                        } else if !auth.verifyPIN(pin) {
                            errorText = auth.message
                        } else {
                            errorText = nil
                        }
                    }
                    .font(.headline).foregroundStyle(TrailTheme.ink).frame(maxWidth: .infinity).padding()
                    .background(TrailTheme.lime, in: Capsule())
                }.padding(.top, 16)
                if auth.hasPIN {
                    Button("Use Face ID") {
                        errorText = nil
                        Task { await auth.authenticate() }
                    }
                    .foregroundStyle(.white).padding(.top, 4)
                }
                Spacer()
                Text("MADE FOR THE MILES THAT MATTER").font(.caption2.bold()).tracking(2).foregroundStyle(.white.opacity(0.5))
            }.padding(28)
        }
    }
}