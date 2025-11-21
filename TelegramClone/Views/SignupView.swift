import SwiftUI

struct SignupView: View {
    @EnvironmentObject var accountManager: AccountManager
    @State private var displayName = ""
    @State private var userId = ""
    @State private var showImagePicker = false
    @State private var pickedImage: UIImage?
    @State private var showAlert = false
    @State private var isCreatingAccount = false
    @State private var alertMessage = ""
    @Environment(\.presentationMode) var presentation
    @Environment(\.colorScheme) var colorScheme
    @FocusState private var focusedField: Field?
    
    enum Field {
        case displayName, userId
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Liquid glass background
                liquidGlassBackground
                
                GeometryReader { geometry in
                    ScrollView {
                        VStack(spacing: 0) {
                            // Header section
                            headerSection
                                .frame(minHeight: geometry.size.height * 0.3)
                            
                            // Form section with liquid glass card
                            formSection
                                .frame(minHeight: geometry.size.height * 0.7)
                        }
                    }
                    .scrollDismissesKeyboard(.immediately)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("انصراف") {
                        presentation.wrappedValue.dismiss()
                    }
                    .foregroundStyle(.white)
                    .font(.system(size: 16, weight: .medium))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("ذخیره") {
                        createAccount()
                    }
                    .foregroundStyle(isFormValid ? .white : .white.opacity(0.5))
                    .font(.system(size: 16, weight: .medium))
                    .disabled(!isFormValid || isCreatingAccount)
                }
            }
            .toolbarBackground(.clear, for: .navigationBar)
        }
        .alert("خطای ثبت‌نام", isPresented: $showAlert) {
            Button("باشه") { }
        } message: {
            Text(alertMessage)
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView(image: $pickedImage)
        }
    }
    
    private var liquidGlassBackground: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.2, blue: 0.4),
                    Color(red: 0.2, green: 0.1, blue: 0.3),
                    Color(red: 0.1, green: 0.3, blue: 0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Floating glass orbs
            ForEach(0..<6, id: \.self) { index in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.15),
                                Color.white.opacity(0.05),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 100
                        )
                    )
                    .frame(width: CGFloat.random(in: 60...120))
                    .offset(
                        x: CGFloat.random(in: -200...200),
                        y: CGFloat.random(in: -400...400)
                    )
                    .blur(radius: 1)
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 20) {
            Spacer()
            
            VStack(spacing: 16) {
                Text("ساخت حساب جدید")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("اطلاعات خود را برای ساخت حساب وارد کنید")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
    }
    
    private var formSection: some View {
        VStack(spacing: 24) {
            // Profile picture section
            profilePictureSection
            
            // Form fields
            VStack(spacing: 20) {
                // Display name field
                inputField(
                    title: "نام نمایشی",
                    placeholder: "نام کامل خود را وارد کنید",
                    text: $displayName,
                    icon: "person.fill",
                    field: .displayName
                )
                
                // User ID field
                inputField(
                    title: "آیدی کاربری",
                    placeholder: "آیدی منحصر به فرد (مثال: soheil123)",
                    text: $userId,
                    icon: "at",
                    field: .userId,
                    isLowercase: true
                )
            }
            
            // Create account button
            createAccountButton
            
            Spacer()
            
            // Footer
            footerSection
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 32)
        .background(
            // Liquid glass card effect
            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.3),
                                    .white.opacity(0.1),
                                    .white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(
                    color: .black.opacity(0.3),
                    radius: 20,
                    x: 0,
                    y: 10
                )
        )
        .padding(.horizontal, 20)
    }
    
    private var profilePictureSection: some View {
        VStack(spacing: 16) {
            Button(action: { showImagePicker = true }) {
                ZStack {
                    if let img = pickedImage {
                        Image(uiImage: img)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 110, height: 110)
                            .clipShape(Circle())
                            .overlay {
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.blue.opacity(0.8), .cyan.opacity(0.6)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 3
                                    )
                            }
                    } else {
                        Circle()
                            .fill(.thinMaterial)
                            .frame(width: 110, height: 110)
                            .overlay {
                                VStack(spacing: 8) {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 28))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.blue, .cyan],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    
                                    Text("عکس")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.primary)
                                }
                            }
                            .overlay {
                                Circle()
                                    .stroke(.white.opacity(0.2), lineWidth: 2)
                            }
                    }
                    
                    // Liquid glass edit button
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 36, height: 36)
                                .overlay {
                                    Circle()
                                        .stroke(.white.opacity(0.3), lineWidth: 1)
                                }
                                .overlay {
                                    Image(systemName: pickedImage == nil ? "camera" : "pencil")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.blue, .cyan],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                }
                                .offset(x: 8, y: 8)
                        }
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            Text("عکس پروفایل")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.primary)
            
            Text("(اختیاری)")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
        }
        .padding(.top, 20)
    }
    
    private func inputField(
        title: String,
        placeholder: String,
        text: Binding<String>,
        icon: String,
        field: Field,
        isLowercase: Bool = false
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.primary)
                .padding(.leading, 4)
            
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(
                        LinearGradient(
                            colors: focusedField == field ? [.blue, .cyan] : [.secondary, .secondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 20)
                
                TextField(placeholder, text: text)
                    .textFieldStyle(PlainTextFieldStyle())
                    .font(.system(size: 17))
                    .autocapitalization(isLowercase ? .none : .words)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: field)
                    .onChange(of: text.wrappedValue) { newValue in
                        if isLowercase {
                            text.wrappedValue = newValue.lowercased()
                        }
                    }
                
                if !text.wrappedValue.isEmpty {
                    Button(action: { text.wrappedValue = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.thinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                focusedField == field ?
                                LinearGradient(
                                    colors: [.blue.opacity(0.8), .cyan.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ) :
                                LinearGradient(
                                    colors: [.white.opacity(0.1), .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: focusedField == field ? 2 : 1
                            )
                    )
            )
            .animation(.easeInOut(duration: 0.3), value: focusedField)
        }
    }
    
    private var createAccountButton: some View {
        Button(action: createAccount) {
            HStack(spacing: 12) {
                if isCreatingAccount {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.9)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18))
                }
                
                Text(isCreatingAccount ? "در حال ساخت حساب..." : "ساخت حساب")
                    .font(.system(size: 18, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        !isFormValid ?
                        LinearGradient(
                            colors: [.gray.opacity(0.4), .gray.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [
                                Color(red: 0.0, green: 0.5, blue: 1.0),
                                Color(red: 0.3, green: 0.7, blue: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .shadow(
                color: !isFormValid ? .clear : .blue.opacity(0.4),
                radius: 12,
                x: 0,
                y: 6
            )
        }
        .disabled(!isFormValid || isCreatingAccount)
        .scaleEffect(isCreatingAccount ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isFormValid)
        .animation(.easeInOut(duration: 0.2), value: isCreatingAccount)
        .padding(.top, 12)
    }
    
    private var footerSection: some View {
        VStack(spacing: 16) {
            Text("با ساخت حساب شما شرایط استفاده و حریم خصوصی را می‌پذیرید")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            
            Button("قبلاً حساب دارید؟ ورود") {
                presentation.wrappedValue.dismiss()
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(
                LinearGradient(
                    colors: [.blue, .cyan],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .padding(.bottom, 20)
    }
    
    private var isFormValid: Bool {
        !displayName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !userId.trimmingCharacters(in: .whitespaces).isEmpty &&
        userId.trimmingCharacters(in: .whitespaces).count >= 3
    }
    
    private func createAccount() {
        focusedField = nil
        
        guard isFormValid else {
            alertMessage = "لطفاً نام و آیدی را وارد کنید. آیدی باید حداقل ۳ کاراکتر باشد."
            showAlert = true
            return
        }
        
        let trimmedUserId = userId.trimmingCharacters(in: .whitespaces)
        let trimmedDisplayName = displayName.trimmingCharacters(in: .whitespaces)
        
        // Validate user ID format
        let userIdRegex = "^[a-z0-9_]{3,20}$"
        let userIdPredicate = NSPredicate(format: "SELF MATCHES %@", userIdRegex)
        
        guard userIdPredicate.evaluate(with: trimmedUserId) else {
            alertMessage = "آیدی باید فقط شامل حروف انگلیسی کوچک، اعداد و _ باشد و بین ۳ تا ۲۰ کاراکتر داشته باشد."
            showAlert = true
            return
        }
        
        isCreatingAccount = true
        
        // Simulate account creation delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            var avatarPath: String? = nil
            
            if let img = pickedImage {
                avatarPath = saveImageToDocuments(img: img, fileName: "\(trimmedUserId)-avatar.png")
            }
            
            let user = User(
                id: trimmedUserId,
                displayName: trimmedDisplayName,
                avatarPath: avatarPath
            )
            
            accountManager.save(user: user)
            isCreatingAccount = false
            presentation.wrappedValue.dismiss()
        }
    }
    
    private func saveImageToDocuments(img: UIImage, fileName: String) -> String? {
        guard let data = img.pngData() else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(fileName)
        do {
            try data.write(to: url)
            return url.path
        } catch {
            print("save avatar error:", error)
            return nil
        }
    }
}
