import SwiftUI

struct SignUpView: View {
    @Bindable var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: JTLayout.sectionSpacing) {
                    JTGlassCard {
                        VStack(spacing: JTSpacing.m) {
                            HStack(spacing: JTSpacing.m) {
                                TextField("Prénom", text: $viewModel.firstName)
                                    .textContentType(.givenName)
                                TextField("Nom", text: $viewModel.lastName)
                                    .textContentType(.familyName)
                            }

                            TextField("Email", text: $viewModel.email)
                                .textContentType(.username)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()

                            SecureField("Mot de passe", text: $viewModel.password)
                                .textContentType(.newPassword)

                            DatePicker(
                                "Date de naissance",
                                selection: Binding(
                                    get: { viewModel.birthDate ?? Date() },
                                    set: { viewModel.birthDate = $0 }
                                ),
                                in: ...Date(),
                                displayedComponents: .date
                            )
                            .font(JTTypography.body)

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
                                JTPrimaryButton(title: "Créer mon compte") {
                                    Task {
                                        await viewModel.signUp()
                                        if viewModel.needsEmailConfirmation {
                                            dismiss()
                                        }
                                    }
                                }
                                .disabled(!viewModel.canSubmitSignUp)
                                .opacity(viewModel.canSubmitSignUp ? 1 : 0.5)
                            }
                        }
                    }

                    if viewModel.needsEmailConfirmation {
                        Text("Vérifie ta boîte mail pour confirmer ton compte avant de te connecter.")
                            .font(JTTypography.caption)
                            .foregroundStyle(JTColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, JTLayout.screenHorizontalPadding)
                .padding(.top, JTLayout.screenTopPadding)
            }
            .background(JTAppBackground())
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Créer un compte")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SignUpView(viewModel: AuthViewModel())
}
