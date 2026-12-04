import SwiftUI

struct InputField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var helperText: String? = nil
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .never

    @State private var isPasswordVisible: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(white: 0.3))

            HStack {
                if isSecure && !isPasswordVisible {
                    SecureField(placeholder, text: $text)
                        .font(.system(size: 15))
                        .foregroundColor(.black)
                } else {
                    TextField(placeholder, text: $text)
                        .font(.system(size: 15))
                        .foregroundColor(.black)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(autocapitalization)
                        .autocorrectionDisabled()
                }

                if isSecure {
                    Button(action: { isPasswordVisible.toggle() }) {
                        Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                            .font(.system(size: 18))
                            .foregroundColor(Color(white: 0.5))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.white.opacity(0.7))
            .cornerRadius(12)

            if let helper = helperText {
                Text(helper)
                    .font(.system(size: 12))
                    .foregroundColor(Color(white: 0.5))
                    .padding(.leading, 2)
            }
        }
    }
}

enum SocialProvider {
    case apple, google, facebook

    var title: String {
        switch self {
        case .apple: return "Continue with Apple"
        case .google: return "Continue with Google"
        case .facebook: return "Continue with Facebook"
        }
    }
}

struct SocialButton: View {
    let provider: SocialProvider
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                providerIcon
                    .frame(width: 20, height: 20)

                Text(provider.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.7))
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(Color(white: 0.7), lineWidth: 1.5)
            )
            .cornerRadius(25)
        }
    }

    @ViewBuilder
    private var providerIcon: some View {
        switch provider {
        case .apple:
            Image(systemName: "applelogo")
                .resizable()
                .scaledToFit()
                .foregroundColor(.black)
        case .google:
            Text("G")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color(red: 66/255, green: 133/255, blue: 244/255))
        case .facebook:
            Image(systemName: "f.circle.fill")
                .resizable()
                .scaledToFit()
                .foregroundColor(Color(red: 24/255, green: 119/255, blue: 242/255))
        }
    }
}

struct LoginView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String? = nil
    @State private var isLoading = false

    var onNavigateToRegister: (() -> Void)? = nil
    var onLoginSuccess: (() -> Void)? = nil
    var onBack: (() -> Void)? = nil

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                backgroundMint.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: max(40, (geometry.size.height - 650) / 2))

                        if let onBack {
                            HStack {
                                Button(action: onBack) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "chevron.left")
                                            .font(.system(size: 16, weight: .semibold))
                                        Text("Back")
                                            .font(.system(size: 16, weight: .medium))
                                    }
                                    .foregroundColor(primaryGreen)
                                }
                                Spacer()
                            }
                            .padding(.bottom, 16)
                        }
                        
                        Text("Login")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Color(white: 0.2))
                            .padding(.bottom, 40)

                        VStack(spacing: 20) {
                            InputField(
                                label: "E-mail",
                                placeholder: "Enter your email",
                                text: $email,
                                keyboardType: .emailAddress
                            )

                            VStack(alignment: .trailing, spacing: 8) {
                                InputField(
                                    label: "Password",
                                    placeholder: "Enter your password",
                                    text: $password,
                                    isSecure: true
                                )

                                Button(action: {}) {
                                    Text("Forgot Password?")
                                        .font(.system(size: 13))
                                        .foregroundColor(.blue)
                                }
                            }

                            if let errorMessage {
                                Text(errorMessage)
                                    .font(.system(size: 13))
                                    .foregroundColor(.red)
                                    .multilineTextAlignment(.center)
                            }

                            Button(action: logIn) {
                                Group {
                                    if isLoading {
                                        ProgressView().tint(.white)
                                    } else {
                                        Text("Login")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(primaryGreen)
                                .cornerRadius(25)
                            }
                            .disabled(isLoading)
                            .padding(.top, 12)
                        }

                        HStack(spacing: 16) {
                            Rectangle().fill(Color.black.opacity(0.25)).frame(height: 1)
                            Text("Or")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Color(white: 0.4))
                            Rectangle().fill(Color.black.opacity(0.25)).frame(height: 1)
                        }
                        .padding(.vertical, 32)

                        VStack(spacing: 14) {
                            SocialButton(provider: .apple) {}
                            SocialButton(provider: .google) {}
                            SocialButton(provider: .facebook) {}
                        }

                        Spacer()
                            .frame(height: 60)
                    }
                    .padding(.horizontal, 32)
                }
            }
        }
    }

    private func logIn() {
        errorMessage = nil
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)

        guard !trimmedEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter your email and password."
            return
        }

        isLoading = true
        Task {
            let success = await AuthManager.shared.login(email: trimmedEmail, password: password)
            isLoading = false
            if success {
                onLoginSuccess?()
            } else {
                errorMessage = AuthManager.shared.errorMessage ?? "Something went wrong."
            }
        }
    }
}

struct RegisterView: View {
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var errorMessage: String? = nil
    @State private var isLoading = false

    var onNavigateToLogin: (() -> Void)? = nil
    var onRegisterSuccess: (() -> Void)? = nil
    var onBack: (() -> Void)? = nil

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                backgroundMint.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: max(40, (geometry.size.height - 700) / 2))

                        if let onBack {
                            HStack {
                                Button(action: onBack) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "chevron.left")
                                            .font(.system(size: 16, weight: .semibold))
                                        Text("Back")
                                            .font(.system(size: 16, weight: .medium))
                                    }
                                    .foregroundColor(primaryGreen)
                                }
                                Spacer()
                            }
                            .padding(.bottom, 16)
                        }

                        Text("Register")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Color(white: 0.2))
                            .padding(.bottom, 40)

                        VStack(spacing: 18) {
                            HStack(spacing: 14) {
                                InputField(
                                    label: "First Name",
                                    placeholder: "John",
                                    text: $firstName,
                                    autocapitalization: .words
                                )

                                InputField(
                                    label: "Last Name",
                                    placeholder: "Doe",
                                    text: $lastName,
                                    autocapitalization: .words
                                )
                            }

                            InputField(
                                label: "E-mail",
                                placeholder: "Enter your email",
                                text: $email,
                                keyboardType: .emailAddress
                            )

                            InputField(
                                label: "Password",
                                placeholder: "*********",
                                text: $password,
                                isSecure: true,
                                helperText: "must contain 8 char."
                            )

                            InputField(
                                label: "Confirm Password",
                                placeholder: "*********",
                                text: $confirmPassword,
                                isSecure: true
                            )

                            if let errorMessage {
                                Text(errorMessage)
                                    .font(.system(size: 13))
                                    .foregroundColor(.red)
                                    .multilineTextAlignment(.center)
                            }

                            Button(action: createAccount) {
                                Group {
                                    if isLoading {
                                        ProgressView().tint(.white)
                                    } else {
                                        Text("Create Account")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(primaryGreen)
                                .cornerRadius(25)
                            }
                            .disabled(isLoading)
                            .padding(.top, 12)
                        }

                        Text("By continuing, you agree to our [Terms of Service](https://example.com/terms) and [Privacy Policy](https://example.com/privacy).")
                            .font(.system(size: 12))
                            .tint(.blue)
                            .foregroundColor(Color(white: 0.5))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .padding(.top, 32)

                        Spacer()
                            .frame(height: 60)
                    }
                    .padding(.horizontal, 32)
                }
            }
        }
    }

    private func createAccount() {
        errorMessage = nil
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)

        guard !firstName.isEmpty, !lastName.isEmpty, !trimmedEmail.isEmpty else {
            errorMessage = "Please fill out all fields."
            return
        }
        guard password.count >= 8 else {
            errorMessage = "Password must be at least 8 characters."
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Passwords don't match."
            return
        }

        isLoading = true
        Task {
            let success = await AuthManager.shared.register(
                firstName: firstName,
                lastName: lastName,
                email: trimmedEmail,
                password: password
            )
            isLoading = false
            if success {
                onRegisterSuccess?()
            } else {
                errorMessage = AuthManager.shared.errorMessage ?? "Something went wrong."
            }
        }
    }
}

struct LoginRootView: View {
    @State private var navigateToRegister: Bool = false
    @State private var navigateToMainTab: Bool = false

    var onBack: (() -> Void)? = nil

    var body: some View {
        LoginView(
            onNavigateToRegister: {
                navigateToRegister = true
            },
            onLoginSuccess: {
                navigateToMainTab = true
            },
            onBack: onBack
        )
        .navigationDestination(isPresented: $navigateToMainTab) {
            MainTabView(onSignOut: { navigateToMainTab = false })
                .navigationBarBackButtonHidden(true)
        }
        .navigationDestination(isPresented: $navigateToRegister) {
            RegisterRootView()
                .navigationBarBackButtonHidden(true)
        }
    }
}

struct RegisterRootView: View {
    @State private var isLogin: Bool = false
    @State private var navigateToMainTab: Bool = false

    var onBack: (() -> Void)? = nil

    var body: some View {
        RegisterView(
            onNavigateToLogin: {
                isLogin = true
            },
            onRegisterSuccess: {
                navigateToMainTab = true
            },
            onBack: onBack
        )
        .navigationDestination(isPresented: $navigateToMainTab) {
            MainTabView(onSignOut: { navigateToMainTab = false })
                .navigationBarBackButtonHidden(true)
        }
        .navigationDestination(isPresented: $isLogin) {
            LoginRootView(onBack: { isLogin = false })
                .navigationBarBackButtonHidden(true)
        }
    }
}

struct LoginRootView_Previews: PreviewProvider {
    static var previews: some View {
        LoginRootView()
    }
}
