import SwiftUI

struct LoginView: View {
    @State private var viewModel = AuthViewModel()
    @State private var isShowingSignUp = false
    @State private var isShowingResetConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: JTSpacing.l) {
                    VStack(spacing: JTSpacing.s) {
                        Text("JobTracker")
                            .font(JTTypography.largeTitle)
                            .foregroundStyle(JTColors.textPrimary)
                        Text("Suis tes candidatures, en un coup d'œil.")
                            .font(JTTypography.body)
                            .foregroundStyle(JTColors.textSecondary)
                    }
                    .padding(.top, JTSpacing.xl)

                    JTGlassCard {
                        VStack(spacing: JTSpacing.m) {
                            TextField("Email", text: $viewModel.email)
                                .textContentType(.username)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()

                            SecureField("Mot de passe", text: $viewModel.password)
                                .textContentType(.password)

                            if let errorMessage = viewModel.errorMessage {
                                Text(errorMessage)
                                    .font(JTTypography.caption)
                                    .foregroundStyle(JTColors.danger)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            if viewModel.isLoading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                            } else {
                                JTPrimaryButton(title: "Se connecter") {
                                    Task { await viewModel.signIn() }
                                }
                                .disabled(!viewModel.canSubmitLogin)
                                .opacity(viewModel.canSubmitLogin ? 1 : 0.5)
                            }

                            Button("Mot de passe oublié ?") {
                                Task {
                                    await viewModel.sendPasswordReset()
                                    isShowingResetConfirmation = true
                                }
                            }
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.accentCyan)
                        }
                    }
                    .padding(.horizontal, JTSpacing.l)

                    Button("Pas encore de compte ? Créer un compte") {
                        isShowingSignUp = true
                    }
                    .font(JTTypography.body)
                    .foregroundStyle(JTColors.accentCyan)
                }
            }
            .background(JTColors.appBackground)
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(isPresented: $isShowingSignUp) {
            SignUpView(viewModel: viewModel)
        }
        .alert("Email envoyé", isPresented: $isShowingResetConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Si un compte existe pour cette adresse, un lien de réinitialisation vient d'être envoyé.")
        }
    }
}

#Preview {
    LoginView()
}
