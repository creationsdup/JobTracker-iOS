import SwiftUI

struct LoginView: View {
    @State private var viewModel = AuthViewModel()
    @State private var isShowingSignUp = false
    @State private var isShowingResetConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: JTLayout.sectionSpacing) {
                    VStack(spacing: JTSpacing.s) {
                        Text("JobTracker")
                            .font(JTTypography.brand)
                            .foregroundStyle(JTColors.textPrimary)
                        Text("Suis tes candidatures, en un coup d'œil.")
                            .font(JTTypography.subtitle)
                            .foregroundStyle(JTColors.textSecondary)
                    }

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
                                    .foregroundStyle(JTColors.dangerText)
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
                                    isShowingResetConfirmation = await viewModel.sendPasswordReset()
                                }
                            }
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.accentCyan)
                        }
                    }

                    Button("Pas encore de compte ? Créer un compte") {
                        isShowingSignUp = true
                    }
                    .font(JTTypography.body)
                    .foregroundStyle(JTColors.accentCyan)
                }
                .padding(.horizontal, JTLayout.screenHorizontalPadding)
                .padding(.top, JTLayout.screenTopPadding)
            }
            .background(JTAppBackground())
            .scrollIndicators(.hidden)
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
