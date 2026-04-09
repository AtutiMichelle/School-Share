//
//  FirebaseService.swift
//  SchoolShare2
//
//  Created on 24/03/2026.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
import Combine

class FirebaseService: ObservableObject {
    static let shared = FirebaseService()
    
    let db = Firestore.firestore()
    
    @Published var equipment: [Equipment] = []
    @Published var loans: [Loan] = []
    @Published var schools: [School] = []
    @Published var currentUser: SchoolShareUser?  
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Authentication
    @Published var isLoggedIn = false
    @Published var currentAuthUser: FirebaseAuth.User?
    @Published var authErrorMessage: String?
    
    // MARK: - Dashboard Stats
    func fetchDashboardStats(completion: @escaping (DashboardStats?) -> Void) {
        var activeLoans = 0
        var availableEquipment = 0
        var overdueLoans = 0
        
        let group = DispatchGroup()
        
        group.enter()
        db.collection("loans")
            .whereField("status", isEqualTo: "active")
            .getDocuments { snapshot, error in
                activeLoans = snapshot?.documents.count ?? 0
                group.leave()
            }
        
        group.enter()
        db.collection("equipment")
            .whereField("status", isEqualTo: "available")
            .getDocuments { snapshot, error in
                availableEquipment = snapshot?.documents.count ?? 0
                group.leave()
            }
        
        group.enter()
        db.collection("loans")
            .whereField("status", isEqualTo: "overdue")
            .getDocuments { snapshot, error in
                overdueLoans = snapshot?.documents.count ?? 0
                group.leave()
            }
        
        group.notify(queue: .main) {
            let stats = DashboardStats(
                activeLoans: activeLoans,
                availableEquipment: availableEquipment,
                overdueLoans: overdueLoans
            )
            completion(stats)
        }
    }
    
    // MARK: - Fetch Equipment
    func fetchEquipment() {
        isLoading = true
        db.collection("equipment").getDocuments { [weak self] snapshot, error in
            self?.isLoading = false
            
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }
            
            guard let documents = snapshot?.documents else { return }
            
            self?.equipment = documents.compactMap { document in
                let data = document.data()
                return Equipment(
                    id: document.documentID,
                    name: data["name"] as? String ?? "",
                    description: data["description"] as? String ?? "",
                    category: data["category"] as? String ?? "",
                    serialNumber: data["serialNumber"] as? String ?? "",
                    owningSchool: data["owningSchool"] as? String ?? "",
                    status: EquipmentStatus(rawValue: data["status"] as? String ?? "available") ?? .available,
                    imageUrl: data["imageUrl"] as? String
                )
            }
        }
    }
    
    // MARK: - Fetch Loans
    func fetchLoans() {
        isLoading = true
        db.collection("loans").getDocuments { [weak self] snapshot, error in
            self?.isLoading = false
            
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }
            
            guard let documents = snapshot?.documents else { return }
            
            self?.loans = documents.compactMap { document in
                let data = document.data()
                
                let checkoutDate = (data["checkoutDate"] as? Timestamp)?.dateValue() ?? Date()
                let expectedReturn = (data["expectedReturn"] as? Timestamp)?.dateValue() ?? Date()
                let actualReturn = (data["actualReturn"] as? Timestamp)?.dateValue()
                
                return Loan(
                    id: document.documentID,
                    equipmentId: data["equipmentId"] as? String ?? "",
                    equipmentName: data["equipmentName"] as? String ?? "",
                    equipmentOwner: data["equipmentOwner"] as? String ?? "",
                    borrowingSchool: data["borrowingSchool"] as? String ?? "",
                    borrowerName: data["borrowerName"] as? String ?? "",
                    borrowerEmail: data["borrowerEmail"] as? String ?? "",
                    checkoutDate: checkoutDate,
                    expectedReturn: expectedReturn,
                    actualReturn: actualReturn,
                    status: LoanStatus(rawValue: data["status"] as? String ?? "active") ?? .active,
                    conditionAtCheckout: data["conditionAtCheckout"] as? String
                )
            }
        }
    }
    
    // MARK: - Fetch Schools
    func fetchSchools() {
        isLoading = true
        db.collection("schools").getDocuments { [weak self] snapshot, error in
            self?.isLoading = false
            
            if let error = error {
                self?.errorMessage = error.localizedDescription
                return
            }
            
            guard let documents = snapshot?.documents else { return }
            
            self?.schools = documents.compactMap { document in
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
    }
    
    // MARK: - Fetch Alerts
    func fetchAlerts(completion: @escaping ([AlertItem]) -> Void) {
        var alerts: [AlertItem] = []
        
        db.collection("loans")
            .whereField("status", isEqualTo: "overdue")
            .getDocuments { snapshot, error in
                for document in snapshot?.documents ?? [] {
                    let data = document.data()
                    let equipmentName = data["equipmentName"] as? String ?? "Equipment"
                    let borrowerName = data["borrowerName"] as? String ?? "Unknown"
                    let schoolName = data["borrowingSchool"] as? String
                    let dueDate = (data["expectedReturn"] as? Timestamp)?.dateValue()
                    
                    let alert = AlertItem(
                        type: .overdue,
                        title: "\(equipmentName) overdue",
                        message: "Borrowed by \(borrowerName)",
                        schoolName: schoolName,
                        dueDate: dueDate
                    )
                    alerts.append(alert)
                }
                completion(alerts)
            }
    }
    
    // MARK: - Fetch Recent Activity
    func fetchRecentActivity(completion: @escaping ([RecentActivity]) -> Void) {
        db.collection("loans")
            .order(by: "checkoutDate", descending: true)
            .limit(to: 5)
            .getDocuments { snapshot, error in
                var activities: [RecentActivity] = []
                
                for document in snapshot?.documents ?? [] {
                    let data = document.data()
                    let equipmentName = data["equipmentName"] as? String ?? ""
                    let borrowerName = data["borrowerName"] as? String ?? ""
                    let schoolName = data["borrowingSchool"] as? String
                    let timestamp = (data["checkoutDate"] as? Timestamp)?.dateValue() ?? Date()
                    
                    let activity = RecentActivity(
                        action: "borrowed",
                        equipmentName: equipmentName,
                        borrowerName: borrowerName,
                        timestamp: timestamp,
                        schoolName: schoolName
                    )
                    activities.append(activity)
                }
                completion(activities)
            }
    }
    
    // MARK: - Authentication
    func signUp(email: String, password: String, name: String, school: String, completion: @escaping (Bool) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                self?.authErrorMessage = error.localizedDescription
                completion(false)
                return
            }
            
            guard let userId = result?.user.uid else {
                completion(false)
                return
            }
            
            let userData: [String: Any] = [
                "id": userId,
                "name": name,
                "email": email,
                "role": "teacher",
                "school": school
            ]
            
            self?.db.collection("users").document(userId).setData(userData) { error in
                if let error = error {
                    self?.authErrorMessage = error.localizedDescription
                    completion(false)
                } else {
                    self?.currentAuthUser = result?.user
                    self?.isLoggedIn = true
                    completion(true)
                }
            }
        }
    }
    
    func signIn(email: String, password: String, completion: @escaping (Bool) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                self?.authErrorMessage = error.localizedDescription
                completion(false)
                return
            }
            
            self?.currentAuthUser = result?.user
            self?.isLoggedIn = true
            completion(true)
        }
    }
    
    func signOut() {
        do {
            try Auth.auth().signOut()
            isLoggedIn = false
            currentAuthUser = nil
        } catch {
            authErrorMessage = error.localizedDescription
        }
    }
    
    func fetchCurrentUser(completion: @escaping (SchoolShareUser?) -> Void) {
        guard let userId = Auth.auth().currentUser?.uid else {
            completion(nil)
            return
        }
        
        db.collection("users").document(userId).getDocument { snapshot, error in
            if let data = snapshot?.data() {
                let user = SchoolShareUser(
                    id: userId,
                    name: data["name"] as? String ?? "",
                    email: data["email"] as? String ?? "",
                    role: UserRole(rawValue: data["role"] as? String ?? "teacher") ?? .teacher,
                    school: data["school"] as? String ?? ""
                )
                self.currentUser = user
                completion(user)
            } else {
                completion(nil)
            }
        }
    }
}
