//
//  LoginView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var selectedRole = "parent"
    private let roles = ["parent", "teacher"]
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var bridgeUser: BridgeUser?
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image("bridgelogo")
                .resizable()
                .scaledToFit()
                .frame(width: 150, height: 150)
            // Header
            VStack(spacing: 8) {
                Text("Bridge")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.cyan)
            
            }
        
            VStack(spacing: 16) {
                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal, 24)
            
            Picker("Account Type", selection: $selectedRole) {
                ForEach(roles, id: \.self) { role in
                    Text(role.capitalized).tag(role)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 24)
            
            VStack(spacing: 12) {
                Button {
                    Task {
                        await signIn()
                    }
                } label: {
                    Text("Sign In")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .tint(.accentColor)
                .disabled(email.isEmpty || password.count < 6)
                
                Button {
                    Task {
                        await createUser()
                    }
                } label: {
                    Text("Create Account")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.bordered)
                .tint(.accentColor)
                .disabled(email.isEmpty || password.count < 6)
            }
            .padding(.horizontal, 24)
            
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .alert("Error", isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
        .fullScreenCover(item: $bridgeUser) { user in
            RootView(bridgeUser: user) {
                // onLogout closure
                do {
                    try Auth.auth().signOut()
                } catch {
                    print("😡 ERROR: signOut failed: \(error.localizedDescription)")
                }
                bridgeUser = nil
                email = ""
                password = ""
            }
        }
    }
    
    private func deviceLanguageCode() -> String {
        let preferred = Locale.preferredLanguages.first ?? "en"
        if preferred.hasPrefix("es") { return "es" }
        else if preferred.hasPrefix("vi") { return "vi" }
        else { return "en" }
    }
    
    private func createUser() async {
        do {
            let authResult = try await Auth.auth().createUser(withEmail: email, password: password)
            let user = authResult.user
            
            var newUser = BridgeUser()
            newUser.id = user.uid
            newUser.email = email
            newUser.role = selectedRole
            newUser.language = deviceLanguageCode()
            
            if await BridgeUserViewModel.save(user: newUser) != nil {
                await MainActor.run {
                    bridgeUser = newUser
                }
            } else {
                alertMessage = "Failed to save user profile"
                showingAlert = true
            }
        } catch {
            alertMessage = "Sign up failed: \(error.localizedDescription)"
            showingAlert = true
        }
    }

    
    private func signIn() async {
        do {
            let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
            let user = authResult.user
            
            if let fetchedUser = await BridgeUserViewModel.fetchUser(uid: user.uid) {
                await MainActor.run {
                    bridgeUser = fetchedUser   
                }
            } else {
                alertMessage = "Failed to load user profile"
                showingAlert = true
            }
        } catch {
            alertMessage = "Sign in failed: \(error.localizedDescription)"
            showingAlert = true
        }
    }
}

#Preview {
    LoginView()
}

