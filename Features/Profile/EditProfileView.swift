//
//  EditProfileView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 26/03/2026.
//

import Foundation
import SwiftUI
import FirebaseFirestore

struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @State private var name: String
    @State private var school: String
    @State private var schools: [School] = []
    @State private var isLoadingSchools = true
    
    let onSave: (String, String) -> Void
    
    init(userName: String, userSchool: String, onSave: @escaping (String, String) -> Void) {
        _name = State(initialValue: userName)
        _school = State(initialValue: userSchool)
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Icon
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 80, height: 80)
                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                            
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.brandPrimary)
                        }
                        .padding(.top, 20)
                        
                        Text("Edit Profile")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.textPrimary)
                        
                        // Form Card
                        VStack(spacing: 20) {
                            // Name Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Full Name")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                TextField("", text: $name)
                                    .font(Typography.body)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 14)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                            }
                            
                            // School Picker
                            VStack(alignment: .leading, spacing: 8) {
                                Text("School")
                                    .font(Typography.caption1)
                                    .foregroundColor(.textSecondary)
                                
                                if isLoadingSchools {
                                    HStack {
                                        Spacer()
                                        ProgressView()
                                        Spacer()
                                    }
                                    .padding(.vertical, 12)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                } else {
                                    Menu {
                                        ForEach(schools) { school in
                                            Button(action: {
                                                self.school = school.name
                                            }) {
                                                HStack {
                                                    Text(school.name)
                                                    if self.school == school.name {
                                                        Image(systemName: "checkmark")
                                                            .foregroundColor(.brandPrimary)
                                                    }
                                                }
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Text(school.isEmpty ? "Select a school" : school)
                                                .foregroundColor(school.isEmpty ? .textTertiary : .textPrimary)
                                            Spacer()
                                            Image(systemName: "chevron.down")
                                                .foregroundColor(.textSecondary)
                                                .font(.caption)
                                        }
                                        .padding(.vertical, 12)
                                        .padding(.horizontal, 14)
                                        .background(Color.white)
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                        )
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .padding(.horizontal, 16)
                        
                        Spacer(minLength: 20)
                        
                        // Save Button
                        Button(action: save) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Changes")
                                    .font(Typography.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(isFormValid ? Color.brandPrimary : Color.gray)
                            .cornerRadius(14)
                        }
                        .disabled(!isFormValid)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.brandPrimaryLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.subheadline)
                            Text("Back")
                        }
                        .foregroundColor(.brandPrimary)
                    }
                }
            }
            .onAppear {
                loadSchools()
            }
        }
    }
    
    private var isFormValid: Bool {
        !name.isEmpty && !school.isEmpty
    }
    
    private func loadSchools() {
        isLoadingSchools = true
        let db = Firestore.firestore()
        db.collection("schools").getDocuments { snapshot, error in
            DispatchQueue.main.async {
                if let documents = snapshot?.documents {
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
                }
                isLoadingSchools = false
            }
        }
    }
    
    private func save() {
        onSave(name, school)
        dismiss()
    }
}

#Preview {
    EditProfileView(userName: "John Doe", userSchool: "East High School") { _, _ in }
}
