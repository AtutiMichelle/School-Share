//
//  SignUpView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 24/03/2026.
//

import Foundation
//
//  SignUpView.swift
//  SchoolShare2
//
//  Created on 24/03/2026.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct SignUpView: View {
    @Binding var isShowingSignUp: Bool
    @StateObject private var firebaseService = FirebaseService.shared
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var selectedSchool = ""
    @State private var schools: [School] = []
    @State private var isLoadingSchools = true
    @State private var signUpSuccess = false
    
    @State private var isPasswordVisible = false
    @State private var isConfirmPasswordVisible = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Compact Header
                        VStack(spacing: Spacing.sm) {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 70, height: 70)
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                                
                                Image(systemName: "person.badge.plus")
                                    .font(.system(size: 32))
                                    .foregroundColor(.brandPrimary)
                            }
                            
                            Text("Create Account")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                            
                            Text("Join SchoolShare")
                                .font(Typography.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.top, 40)
                        .padding(.bottom, 30)
                        
                        // Form Card
                        VStack(spacing: Spacing.md) {
                            // Name Field
                            VStack(alignment: .leading, spacing: Spacing.xxs) {
                                Text("Full Name")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.brandPrimary)
                                        .font(.subheadline)
                                    
                                    TextField("", text: $name)
                                        .font(Typography.body)
                                        .autocorrectionDisabled()
                                        .placeholder(when: name.isEmpty) {
                                            Text("Enter your full name")
                                                .foregroundColor(.textTertiary)
                                        }
                                }
                                .padding(.vertical, Spacing.xs)
                                .padding(.horizontal, Spacing.md)
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            // Email Field
                            VStack(alignment: .leading, spacing: Spacing.xxs) {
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
                                        .keyboardType(.emailAddress)
                                        .placeholder(when: email.isEmpty) {
                                            Text("Enter your email")
                                                .foregroundColor(.textTertiary)
                                        }
                                }
                                .padding(.vertical, Spacing.xs)
                                .padding(.horizontal, Spacing.md)
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                            
                            // Password Field
                            VStack(alignment: .leading, spacing: Spacing.xxs) {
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
                                                Text("Create a password")
                                                    .foregroundColor(.textTertiary)
                                            }
                                    } else {
                                        SecureField("", text: $password)
                                            .font(Typography.body)
                                            .textContentType(.none)
                                            .autocorrectionDisabled(true)
                                            .textInputAutocapitalization(.never)
                                            .placeholder(when: password.isEmpty) {
                                                Text("Create a password")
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
                                .padding(.vertical, Spacing.xs)
                                .padding(.horizontal, Spacing.md)
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                                
                                if password.count > 0 && password.count < 6 {
                                    Text("Password must be at least 6 characters")
                                        .font(Typography.caption2)
                                        .foregroundColor(.warning)
                                }
                            }
                            
                            // Confirm Password Field
                            VStack(alignment: .leading, spacing: Spacing.xxs) {
                                Text("Confirm Password")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(.brandPrimary)
                                        .font(.subheadline)
                                    
                                    if isConfirmPasswordVisible {
                                        TextField("", text: $confirmPassword)
                                            .font(Typography.body)
                                            .textContentType(.none)
                                            .autocorrectionDisabled(true)
                                            .textInputAutocapitalization(.never)
                                            .placeholder(when: confirmPassword.isEmpty) {
                                                Text("Confirm your password")
                                                    .foregroundColor(.textTertiary)
                                            }
                                    } else {
                                        SecureField("", text: $confirmPassword)
                                            .font(Typography.body)
                                            .textContentType(.none)
                                            .autocorrectionDisabled(true)
                                            .textInputAutocapitalization(.never)
                                            .placeholder(when: confirmPassword.isEmpty) {
                                                Text("Confirm your password")
                                                    .foregroundColor(.textTertiary)
                                            }
                                    }
                                    
                                    Button(action: {
                                        isConfirmPasswordVisible.toggle()
                                    }) {
                                        Image(systemName: isConfirmPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.textSecondary)
                                    }
                                }
                                .padding(.vertical, Spacing.xs)
                                .padding(.horizontal, Spacing.md)
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                                
                                if confirmPassword.count > 0 && password != confirmPassword {
                                    Text("Passwords do not match")
                                        .font(Typography.caption2)
                                        .foregroundColor(.error)
                                }
                            }
                            
                            // School Picker
                            VStack(alignment: .leading, spacing: Spacing.xxs) {
                                Text("Select Your School")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                if isLoadingSchools {
                                    HStack {
                                        Spacer()
                                        ProgressView()
                                        Spacer()
                                    }
                                    .padding(.vertical, Spacing.sm)
                                    .background(Color.white)
                                    .cornerRadius(10)
                                } else {
                                    Menu {
                                        ForEach(schools) { school in
                                            Button(action: {
                                                selectedSchool = school.name
                                            }) {
                                                Text(school.name)
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Image(systemName: "building.2.fill")
                                                .foregroundColor(.brandPrimary)
                                                .font(.subheadline)
                                            
                                            Text(selectedSchool.isEmpty ? "Select a school" : selectedSchool)
                                                .foregroundColor(selectedSchool.isEmpty ? .textTertiary : .textPrimary)
                                            
                                            Spacer()
                                            
                                            Image(systemName: "chevron.down")
                                                .foregroundColor(.textSecondary)
                                                .font(.caption)
                                        }
                                        .padding(.vertical, Spacing.xs)
                                        .padding(.horizontal, Spacing.md)
                                        .background(Color.white)
                                        .cornerRadius(10)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                        )
                                    }
                                }
                            }
                            
                            if let error = firebaseService.authErrorMessage {
                                Text(error)
                                    .font(Typography.caption1)
                                    .foregroundColor(.error)
                                    .multilineTextAlignment(.center)
                            }
                            
                            // Sign Up Button
                            Button(action: signUp) {
                                Text("Sign Up")
                                    .font(Typography.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, Spacing.sm)
                                    .background(isFormValid ? Color.brandPrimary : Color.gray)
                                    .cornerRadius(10)
                            }
                            .disabled(!isFormValid)
                            .padding(.top, Spacing.xs)
                            
                            // Back to Login Link
                            Button(action: {
                                isShowingSignUp = false
                            }) {
                                HStack(spacing: Spacing.xs) {
                                    Text("Already have an account?")
                                        .font(Typography.subheadline)
                                        .foregroundColor(.textSecondary)
                                    
                                    Text("Sign In")
                                        .font(Typography.subheadlineBold)
                                        .foregroundColor(.brandPrimary)
                                }
                            }
                            .padding(.top, Spacing.md)
                        }
                        .padding(Spacing.lg)
                        .background(Color.white)
                        .cornerRadius(24)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.bottom, 30)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationBarItems(trailing: Button("Cancel") {
                isShowingSignUp = false
            })
            .onAppear {
                loadSchools()
            }
            .navigationDestination(isPresented: $signUpSuccess) {
                MainTabView()
            }
        }
    }
    
    private var isFormValid: Bool {
        !name.isEmpty &&
        !email.isEmpty &&
        password.count >= 6 &&
        password == confirmPassword &&
        !selectedSchool.isEmpty
    }
    
    private func loadSchools() {
        isLoadingSchools = true
        
        firebaseService.db.collection("schools").getDocuments { snapshot, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error loading schools: \(error.localizedDescription)")
                    isLoadingSchools = false
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    isLoadingSchools = false
                    return
                }
                
                schools = documents.compactMap { document in
                    let data = document.data()
                    return School(
                        id: document.documentID,
                        name: data["name"] as? String ?? "",
                        address: data["address"] as? String,
                        contactPerson: data["contactPerson"] as? String,
                        contactEmail: data["contactEmail"] as? String,
                        contactPhone: data["contactPhone"] as? String
                    )
                }
                
                print("Loaded \(schools.count) schools")
                isLoadingSchools = false
            }
        }
    }
    
    private func signUp() {
        firebaseService.signUp(email: email, password: password, name: name, school: selectedSchool) { success in
            if success {
                signUpSuccess = true
            }
        }
    }
}

#Preview {
    SignUpView(isShowingSignUp: .constant(true))
}
