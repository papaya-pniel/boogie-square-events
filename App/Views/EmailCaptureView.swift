import SwiftUI

struct EmailCaptureView: View {
    @State private var email: String = ""
    @State private var isValid: Bool = true
    let onSubmit: (String) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Get the final video tonight")
                .font(.title2.bold())
                .foregroundColor(.white)
            TextField("Email address", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .frame(maxWidth: 360)
            if !isValid {
                Text("Please enter a valid email.")
                    .foregroundColor(.red)
            }
            Button("Submit") {
                isValid = isValidEmail(email)
                if isValid {
                    onSubmit(email)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(Color.black.ignoresSafeArea())
    }

    private func isValidEmail(_ value: String) -> Bool {
        value.contains("@") && value.contains(".")
    }
}
