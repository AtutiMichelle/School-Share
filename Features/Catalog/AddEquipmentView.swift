//
//  AddEquipmentView.swift
//  SchoolShare2
//
//  Created by Apple Lab8 on 26/03/2026.
//

import Foundation

import SwiftUI
import FirebaseFirestore
import FirebaseStorage
import PhotosUI

struct AddEquipmentView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var firebaseService = FirebaseService.shared
    
    // Form Fields
    @State private var name = ""
    @State private var description = ""
    @State private var category = "STEM"
    @State private var serialNumber = ""
    @State private var owningSchool = ""
    @State private var status: EquipmentStatus = .available
    
    // Image Picker
    @State private var selectedImage: UIImage?
    @State private var selectedItem: PhotosPickerItem?
    @State private var isUploading = false
    
    // User Info
    @State private var userRole: UserRole = .teacher
    @State private var userSchool = ""
    
    @State private var schools: [School] = []
    @State private var isLoadingSchools = true
    @State private var isSaving = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    let categories = ["STEM", "Athletics", "Facilities", "Arts", "Tech"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandPrimaryLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        headerSection
                        
                        // Form Card
                        VStack(spacing: 20) {
                            // Image Picker Section
                            imagePickerSection
                            
                            // Equipment Name
                            formField(title: "Equipment Name", placeholder: "e.g., 3D Printer", text: $name)
                            
                            // Description
                            formField(title: "Description", placeholder: "e.g., MakerBot Replicator+", text: $description)
                            
                            // Serial Number
                            formField(title: "Serial Number", placeholder: "e.g., MB-3342-X", text: $serialNumber)
                            
                            // Category
                            categoryPicker
                            
                            // Owning School (Role-based)
                            schoolPicker
                            
                            // Status
                            statusPicker
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(28)
                        .padding(.horizontal, 16)
                        
                        // Error Message
                        if showError {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.error)
                                Text(errorMessage)
                                    .font(Typography.caption1)
                                    .foregroundColor(.error)
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Save Button
                        saveButton
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Add Equipment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
            }
            .onAppear {
                loadUserInfo()
                loadSchools()
            }
            .onChange(of: selectedItem) { oldValue, newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        selectedImage = image
                    }
                }
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 70, height: 70)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.brandPrimary)
            }
            
            Text("Add New Equipment")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Text("Fill in the details below")
                .font(Typography.subheadline)
                .foregroundColor(.textSecondary)
        }
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
    
    // MARK: - Image Picker Section
    private var imagePickerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Equipment Image")
                .font(Typography.headline)
                .foregroundColor(.textPrimary)
            
            PhotosPicker(selection: $selectedItem, matching: .images) {
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                        .cornerRadius(16)
                        .clipped()
                        .overlay(alignment: .topTrailing) {
                            Button(action: {
                                selectedImage = nil
                                selectedItem = nil
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .background(Circle().fill(Color.black.opacity(0.6)))
                            }
                            .padding(8)
                        }
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "photo.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.brandPrimary)
                        
                        Text("Tap to add equipment image")
                            .font(Typography.body)
                            .foregroundColor(.textSecondary)
                    }
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.08))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
    }
    
    // MARK: - Form Field Component
    private func formField(title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Typography.caption1)
                .foregroundColor(.textPrimary)
            
            TextField("", text: text)
                .font(Typography.body)
                .placeholder(when: text.wrappedValue.isEmpty) {
                    Text(placeholder)
                        .foregroundColor(.textTertiary)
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
    
    // MARK: - Category Picker
    private var categoryPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category")
                .font(Typography.caption1)
                .foregroundColor(.textPrimary)
            
            Menu {
                ForEach(categories, id: \.self) { cat in
                    Button(action: { category = cat }) {
                        HStack {
                            Text(cat)
                            if category == cat { Image(systemName: "checkmark") }
                        }
                    }
                }
            } label: {
                HStack {
                    Text(category)
                        .foregroundColor(.textPrimary)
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
    
    // MARK: - School Picker (Role-based)
    private var schoolPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Owning School")
                .font(Typography.caption1)
                .foregroundColor(.textPrimary)
            
            if userRole == .admin {
                // Admin can select any school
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
                            Button(action: { owningSchool = school.name }) {
                                HStack {
                                    Text(school.name)
                                    if owningSchool == school.name { Image(systemName: "checkmark") }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(owningSchool.isEmpty ? "Select a school" : owningSchool)
                                .foregroundColor(owningSchool.isEmpty ? .textTertiary : .textPrimary)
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
            } else {
                // Contact Person - auto-filled, disabled
                HStack {
                    Text(owningSchool.isEmpty ? "Loading..." : owningSchool)
                        .foregroundColor(.textPrimary)
                    Spacer()
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Status Picker
    private var statusPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Status")
                .font(Typography.caption1)
                .foregroundColor(.textPrimary)
            
            Picker("Status", selection: $status) {
                Text("Available").tag(EquipmentStatus.available)
                Text("Checked Out").tag(EquipmentStatus.checkedOut)
                Text("Maintenance").tag(EquipmentStatus.maintenance)
            }
            .pickerStyle(SegmentedPickerStyle())
        }
    }
    
    // MARK: - Save Button
    private var saveButton: some View {
        Button(action: saveEquipment) {
            HStack {
                if isSaving || isUploading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Add Equipment")
                        .font(Typography.headline)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isFormValid ? Color.brandPrimary : Color.gray)
            .cornerRadius(16)
        }
        .disabled(!isFormValid || isSaving || isUploading)
        .padding(.horizontal, 16)
        .padding(.bottom, 30)
    }
    
    private var isFormValid: Bool {
        !name.isEmpty && !description.isEmpty && !serialNumber.isEmpty && !owningSchool.isEmpty
    }
    
    private func loadUserInfo() {
        firebaseService.fetchCurrentUser { user in
            if let user = user {
                userRole = user.role
                userSchool = user.school
                
                // Auto-fill owning school for contact persons
                if userRole == .contactPerson {
                    owningSchool = userSchool
                }
            }
        }
    }
    
    private func loadSchools() {
        isLoadingSchools = true
        firebaseService.fetchSchools()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            schools = firebaseService.schools
            isLoadingSchools = false
        }
    }
    
    private func saveEquipment() {
        isSaving = true
        showError = false
        
        let equipmentId = "eq\(UUID().uuidString.prefix(8))"
        
        if let image = selectedImage {
            uploadImage(image, equipmentId: equipmentId) { imageUrl in
                saveEquipmentToFirestore(equipmentId: equipmentId, imageUrl: imageUrl)
            }
        } else {
            saveEquipmentToFirestore(equipmentId: equipmentId, imageUrl: nil)
        }
    }
    
    private func uploadImage(_ image: UIImage, equipmentId: String, completion: @escaping (String?) -> Void) {
        isUploading = true
        
        guard let imageData = image.jpegData(compressionQuality: 0.5) else {
            completion(nil)
            return
        }
        
        let storageRef = Storage.storage().reference()
        let imageRef = storageRef.child("equipment_images/\(equipmentId).jpg")
        
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        
        imageRef.putData(imageData, metadata: metadata) { _, error in
            if let error = error {
                print("Upload error: \(error)")
                isUploading = false
                completion(nil)
                return
            }
            
            imageRef.downloadURL { url, error in
                isUploading = false
                if let error = error {
                    print("URL error: \(error)")
                    completion(nil)
                } else {
                    completion(url?.absoluteString)
                }
            }
        }
    }
    
    private func saveEquipmentToFirestore(equipmentId: String, imageUrl: String?) {
        var newEquipment: [String: Any] = [
            "name": name,
            "description": description,
            "category": category,
            "serialNumber": serialNumber,
            "owningSchool": owningSchool,
            "status": status.rawValue
        ]
        
        if let imageUrl = imageUrl {
            newEquipment["imageUrl"] = imageUrl
        }
        
        firebaseService.db.collection("equipment").document(equipmentId).setData(newEquipment) { error in
            isSaving = false
            
            if let error = error {
                errorMessage = error.localizedDescription
                showError = true
            } else {
                firebaseService.fetchEquipment()
                dismiss()
            }
        }
    }
}


#Preview {
    AddEquipmentView()
}
