import SwiftUI

struct PostComposerView: View {
    @ObservedObject var service: LASKOService
    @Environment(\.dismiss) private var dismiss
    
    @State private var content = ""
    @State private var author = "user_\(Int.random(in: 1000...9999))"
    @State private var isPosting = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("LaskoBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Author field
                    HStack {
                        Text("Author:")
                            .foregroundColor(.white)
                        TextField("Your username", text: $author)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .foregroundColor(.black)
                    }
                    .padding(.horizontal)
                    
                    // Content field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What's happening?")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        TextEditor(text: $content)
                            .frame(minHeight: 120)
                            .padding(8)
                            .background(Color.white)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.accentColor, lineWidth: 1)
                            )
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // Post button
                    Button(action: {
                        Task {
                            await postContent()
                        }
                    }) {
                        HStack {
                            if isPosting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "paperplane.fill")
                            }
                            Text(isPosting ? "Posting..." : "Post to LASKO")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(content.isEmpty ? Color.gray : Color.accentColor)
                        .cornerRadius(25)
                        .disabled(content.isEmpty || isPosting)
                    }
                    .padding(.horizontal)
                }
                .padding(.top)
            }
            .navigationTitle("New Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color.accentColor)
                }
            }
        }
    }
    
    private func postContent() async {
        guard !content.isEmpty else { return }
        
        isPosting = true
        
        let success = await service.createPost(content: content, author: author)
        
        isPosting = false
        
        if success {
            dismiss()
        }
    }
}

#Preview {
    PostComposerView(service: LASKOService())
} 