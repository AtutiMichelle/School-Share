//
//  LoginView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 24/03/2026.
//

import Foundation
import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @StateObject private var firebaseService = FirebaseService.shared
    @State private var email = ""
    @State private var password = ""
    @State private var isPasswordVisible = false
    @State private var showingSignUp = false
    @State private var isLoggedIn = false
    
    var body: some View {
        if isLoggedIn {
            MainTabView()
        } else {
            NavigationStack {
                ZStack {
                    // Background: brandPrimaryLight
                    Color.brandPrimaryLight
                        .ignoresSafeArea()
                    
                    ScrollView {
                        VStack(spacing: 0) {
                            // Logo and Title
                            VStack(spacing: Spacing.md) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 100, height: 100)
                                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                    
                                    Image(systemName: "books.vertical.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.brandPrimary)
                                }
                                .padding(.bottom, Spacing.sm)
                                
                                Text("SchoolShare")
                                    .font(.system(size: 38, weight: .bold, design: .rounded))
                                    .foregroundColor(.textPrimary)
                                
                                Text("Equipment Sharing Platform")
                                    .font(Typography.body)
                                    .foregroundColor(.textSecondary)
                            }
                            .padding(.top, 60)
                            .padding(.bottom, 40)
                            
                            // Login Card
                            VStack(spacing: Spacing.lg) {
                                Text("Welcome Back")
                                    .font(Typography.title2)
                                    .foregroundColor(.textPrimary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                // Email Field
                                VStack(alignment: .leading, spacing: Spacing.xs) {
                                    Text("Email")
                                        .font(Typography.caption1)
                                        .foregroundColor(.textSecondary)
                                    
                                    HStack {
                                        Image(systemName: "envelope.fill")
                                            .foregroundColor(.brandPrimary)
                                            .font(.subheadline)
                                        
                                        TextField("", text: $email)
                                            .font(Typography.body)
                                            .textInputAutocapitalization(.never)
                                            .autocorrectionDisabled()
                                            .placeholder(when: email.isEmpty) {
                                                Text("Enter your email")
                                                    .foregroundColor(.textTertiary)
                                            }
                                    }
                                    .padding(.vertical, Spacing.sm)
                                    .padding(.horizontal, Spacing.md)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                }
                                
                                // Password Field
                                VStack(alignment: .leading, spacing: Spacing.xs) {
                                    Text("Password")
                                        .font(Typography.caption1)
                                        .foregroundColor(.textSecondary)
                                    
                                    HStack {
                                        Image(systemName: "lock.fill")
                                            .foregroundColor(.brandPrimary)
                                            .font(.subheadline)
                                        
                                        if isPasswordVisible {
                                            TextField("", text: $password)
                                                .font(Typography.body)
                                                .textContentType(.none)
                                                .autocorrectionDisabled(true)
                                                .textInputAutocapitalization(.never)
                                                .placeholder(when: password.isEmpty) {
                                                    Text("Enter your password")
                                                        .foregroundColor(.textTertiary)
                                                }
                                        } else {
                                            SecureField("", text: $password)
                                                .font(Typography.body)
                                                .textContentType(.none)
                                                .autocorrectionDisabled(true)
                                                .textInputAutocapitalization(.never)
                                                .placeholder(when: password.isEmpty) {
                                                    Text("Enter your password")
                                                        .foregroundColor(.textTertiary)
                                                }
                                        }
                                        
                                        Button(action: {
                                            isPasswordVisible.toggle()
                                        }) {
                                            Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                                .foregroundColor(.textSecondary)
                                        }
                                    }
                                    .padding(.vertical, Spacing.sm)
                                    .padding(.horizontal, Spacing.md)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                }
                                
                                if let error = firebaseService.authErrorMessage {
                                    Text(error)
                                        .font(Typography.caption1)
                                        .foregroundColor(.error)
                                        .multilineTextAlignment(.center)
                                }
                                
                                // Sign In Button
                                Button(action: login) {
                                    Text("Sign In")
                                        .font(Typography.headline)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, Spacing.md)
                                        .background(Color.brandPrimary)
                                        .cornerRadius(12)
                                }
                                
                                // Sign Up Link
                                HStack(spacing: Spacing.xs) {
                                    Text("Don't have an account?")
                                        .font(Typography.subheadline)
                                        .foregroundColor(.textSecondary)
                                    
                                    Button(action: {
                                        showingSignUp = true
                                    }) {
                                        Text("Sign Up")
                                            .font(Typography.subheadlineBold)
                                            .foregroundColor(.brandPrimary)
                                    }
                                }
                                .padding(.top, Spacing.xs)
                            }
                            .padding(Spacing.xl)
                            .background(Color.white)
                            .cornerRadius(30)
                            .padding(.horizontal, Spacing.lg)
                            
                            Spacer(minLength: 40)
                        }
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
                .navigationDestination(isPresented: $showingSignUp) {
                    SignUpView(isShowingSignUp: $showingSignUp)
                }
            }
            .onAppear {
                checkExistingLogin()
            }
        }
    }
    
    private func login() {
        guard !email.isEmpty, !password.isEmpty else {
            firebaseService.authErrorMessage = "Please enter email and password"
            return
        }
        
        firebaseService.signIn(email: email, password: password) { success in
            if success {
                isLoggedIn = true
            }
        }
    }
    
    private func checkExistingLogin() {
        if Auth.auth().currentUser != nil {
            isLoggedIn = true
        }
    }
}

// Placeholder Extension
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    LoginView()
}
