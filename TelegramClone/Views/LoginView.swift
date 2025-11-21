import SwiftUI

struct LoginView: View {
    @EnvironmentObject var accountManager: AccountManager
    @State private var inputID = ""
    @State private var inputPassword = ""
    @State private var showSignup = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isLoading = false
    @FocusState private var isInputFocused: Bool
    @FocusState private var isPasswordFocused: Bool
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 0) {
                        // Top section with logo and welcome
                        topSection
                            .frame(minHeight: geometry.size.height * 0.35)
                        
                        // Login form section
                        loginFormSection
                            .frame(minHeight: geometry.size.height * 0.65)
                    }
                }
                .scrollDismissesKeyboard(.immediately)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemGray6)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .preferredColorScheme(.dark)
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showSignup) {
            SignupView()
                .environmentObject(accountManager)
        }
        .alert("خطای ورود", isPresented: $showError) {
            Button("تلاش دوباره") { }
            Button("ساخت حساب") {
                showSignup = true
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var topSection: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // App logo/icon
            VStack(spacing: 16) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .overlay {
                        Image(systemName: "message.fill")
                            .font(.system(size: 36, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .shadow(color: .blue.opacity(0.3), radius: 20, x: 0, y: 8)
                
                VStack(spacing: 8) {
                    Text("خوش آمدید")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("برای ورود آیدی و رمز عبور خود را وارد کنید")
                        .font(.system(size: 17))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            }
            
            Spacer()
        }
    }
    
    private var loginFormSection: some View {
        VStack(spacing: 24) {
            VStack(spacing: 16) {
                // ID input field
                VStack(alignment: .leading, spacing: 8) {
                    Text("آیدی کاربری")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.leading, 4)
                    
                    HStack(spacing: 12) {
                        Image(systemName: "at")
                            .font(.system(size: 18))
                            .foregroundColor(.secondary)
                            .frame(width: 20)
                        
                        TextField("آیدی خود را وارد کنید", text: $inputID)
                            .textFieldStyle(PlainTextFieldStyle())
                            .font(.system(size: 17))
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                            .focused($isInputFocused)
                            .onSubmit {
                                isPasswordFocused = true
                            }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        isInputFocused ? Color.blue : Color.clear,
                                        lineWidth: 2
                                    )
                            )
                    )
                }
                
                // Password input field
                VStack(alignment: .leading, spacing: 8) {
                    Text("رمز عبور")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.leading, 4)
                    
                    HStack(spacing: 12) {
                        Image(systemName: "lock")
                            .font(.system(size: 18))
                            .foregroundColor(.secondary)
                            .frame(width: 20)
                        
                        SecureField("رمز عبور خود را وارد کنید", text: $inputPassword)
                            .textFieldStyle(PlainTextFieldStyle())
                            .font(.system(size: 17))
                            .focused($isPasswordFocused)
                            .onSubmit {
                                loginAction()
                            }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        isPasswordFocused ? Color.blue : Color.clear,
                                        lineWidth: 2
                                    )
                            )
                    )
                }
                
                // Login button
                Button(action: loginAction) {
                    HStack(spacing: 8) {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 18))
                        }
                        
                        Text(isLoading ? "در حال ورود..." : "ورود")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                isFormValid ?
                                LinearGradient(
                                    colors: [.blue, .blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ) :
                                LinearGradient(
                                    colors: [Color.gray.opacity(0.6), Color.gray.opacity(0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .shadow(
                        color: isFormValid ? .blue.opacity(0.3) : .clear,
                        radius: 8,
                        x: 0,
                        y: 4
                    )
                }
                .disabled(!isFormValid || isLoading)
                .animation(.easeInOut(duration: 0.2), value: isFormValid)
                .animation(.easeInOut(duration: 0.2), value: isLoading)
            }
            
            // Divider
            HStack {
                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(height: 1)
                
                Text("یا")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
                
                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(height: 1)
            }
            .padding(.vertical, 8)
            
            // Sign up button
            Button(action: { showSignup = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 16))
                    
                    Text("ساخت حساب جدید")
                        .font(.system(size: 17, weight: .medium))
                }
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.blue.opacity(0.5), lineWidth: 1)
                        )
                )
            }
            
            Spacer()
            
            // Footer
            Text("با ورود شما شرایط استفاده را می‌پذیرید")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.bottom, 20)
        }
        .padding(.horizontal, 24)
        .background(Color(.systemBackground))
        .clipShape(
            RoundedRectangle(cornerRadius: 24)
        )
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: -5)
    }
    
    private var isFormValid: Bool {
        !inputID.trimmingCharacters(in: .whitespaces).isEmpty &&
        !inputPassword.trimmingCharacters(in: .whitespaces).isEmpty &&
        inputPassword.count >= 4 // Minimum password length
    }
    
    private func loginAction() {
        isInputFocused = false
        isPasswordFocused = false
        
        guard isFormValid else { return }
        
        isLoading = true
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // Check if user exists and password matches
            if let user = accountManager.currentUser,
               user.id == inputID.trimmingCharacters(in: .whitespaces) {
                
                // Here you would normally verify the password against stored hash
                // For now, we'll simulate password verification
                let trimmedPassword = inputPassword.trimmingCharacters(in: .whitespaces)
                
                // Simulate password check (in real app, compare with hashed password)
                if trimmedPassword.count >= 4 { // Simple validation for demo
                    // Password correct - login successful
                    isLoading = false
                    // The environment will handle the navigation
                } else {
                    // Wrong password
                    isLoading = false
                    errorMessage = "رمز عبور نادرست است."
                    showError = true
                }
            } else {
                // User not found
                isLoading = false
                errorMessage = "حسابی با این آیدی پیدا نشد. آیا می‌خواهید حساب جدید بسازید؟"
                showError = true
            }
        }
    }
}

// MARK: - SignupView (You'll need to update this too)
struct SignuppageView: View {
    @EnvironmentObject var accountManager: AccountManager
    @Environment(\.dismiss) private var dismiss
    @State private var inputID = ""
    @State private var inputPassword = ""
    @State private var confirmPassword = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isLoading = false
    @FocusState private var focusedField: SignupField?
    
    enum SignupField {
        case id, password, confirmPassword
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        Text("ساخت حساب جدید")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("اطلاعات زیر را برای ساخت حساب وارد کنید")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 40)
                    
                    // Form
                    VStack(spacing: 20) {
                        // ID field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("آیدی کاربری")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            TextField("آیدی دلخواه خود را وارد کنید", text: $inputID)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .id)
                                .onSubmit { focusedField = .password }
                        }
                        
                        // Password field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("رمز عبور")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            SecureField("رمز عبور خود را وارد کنید", text: $inputPassword)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .focused($focusedField, equals: .password)
                                .onSubmit { focusedField = .confirmPassword }
                            
                            Text("حداقل 4 کاراکتر")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        
                        // Confirm Password field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("تکرار رمز عبور")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            SecureField("رمز عبور خود را دوباره وارد کنید", text: $confirmPassword)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .focused($focusedField, equals: .confirmPassword)
                                .onSubmit { signupAction() }
                            
                            if !confirmPassword.isEmpty && inputPassword != confirmPassword {
                                Text("رمز عبور مطابقت ندارد")
                                    .font(.system(size: 12))
                                    .foregroundColor(.red)
                            }
                        }
                        
                        // Signup button
                        Button(action: signupAction) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 18))
                                }
                                
                                Text(isLoading ? "در حال ساخت..." : "ساخت حساب")
                                    .font(.system(size: 17, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(isSignupFormValid ? Color.blue : Color.gray)
                            )
                        }
                        .disabled(!isSignupFormValid || isLoading)
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer()
                }
            }
            .background(Color(.systemBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("لغو") {
                        dismiss()
                    }
                }
            }
        }
        .alert("خطا", isPresented: $showError) {
            Button("تمام") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var isSignupFormValid: Bool {
        !inputID.trimmingCharacters(in: .whitespaces).isEmpty &&
        !inputPassword.trimmingCharacters(in: .whitespaces).isEmpty &&
        inputPassword.count >= 4 &&
        inputPassword == confirmPassword
    }
    
    private func signupAction() {
        focusedField = nil
        
        guard isSignupFormValid else { return }
        
        isLoading = true
        
        // Simulate account creation
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // Here you would normally create the account with hashed password
            // For now, we'll simulate account creation
            
            // Check if user ID already exists
            if let existingUser = accountManager.currentUser,
               existingUser.id == inputID.trimmingCharacters(in: .whitespaces) {
                isLoading = false
                errorMessage = "این آیدی قبلاً استفاده شده است."
                showError = true
            } else {
                // Create new user account
                // In a real app, you would hash the password and store it securely
                isLoading = false
                dismiss()
                // Handle successful account creation
            }
        }
    }
}
