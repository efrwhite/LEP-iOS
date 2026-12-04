import FirebaseAuth
import FirebaseFirestore

@MainActor
@Observable
final class AuthManager {

    static let shared = AuthManager()

    private(set) var currentUser: User? = Auth.auth().currentUser
    private(set) var errorMessage: String? = nil

    private let db = Firestore.firestore()

    private init() {
        // Keep currentUser in sync when auth state changes
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentUser = user
            }
        }
    }

    var isLoggedIn: Bool { currentUser != nil }

    // MARK: - Login
    func login(email: String, password: String) async -> Bool {
        errorMessage = nil
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            currentUser = result.user
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Register
    func register(firstName: String, lastName: String, email: String, password: String) async -> Bool {
        errorMessage = nil
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            currentUser = result.user

            // Store extra profile info in Firestore
            try await db.collection("users").document(result.user.uid).setData([
                "firstName": firstName,
                "lastName": lastName,
                "email": email,
                "createdAt": FieldValue.serverTimestamp()
            ])
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Sign Out
    func signOut() {
        try? Auth.auth().signOut()
        currentUser = nil
    }
}
