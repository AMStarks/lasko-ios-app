import SwiftUI

struct PostView: View {
    let post: Post
    let service: LASKOService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(String(post.author.prefix(1)).uppercased())
                            .font(.headline)
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.author)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(timeAgoString(from: post.timestamp))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
            }
            
            // Content
            Text(post.content)
                .font(.body)
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
            
            // Actions
            HStack(spacing: 20) {
                Button(action: {
                    Task {
                        await service.likePost(post)
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: post.isLiked ? "heart.fill" : "heart")
                            .foregroundColor(post.isLiked ? .red : Color.accentColor)
                        Text("\(post.likes)")
                            .foregroundColor(Color.accentColor)
                    }
                }
                
                Button(action: {
                    // Reply functionality
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "message")
                            .foregroundColor(Color.accentColor)
                        Text("\(post.replies)")
                            .foregroundColor(Color.accentColor)
                    }
                }
                
                Spacer()
            }
            .font(.caption)
        }
        .padding()
        .background(Color("LaskoCardBackground"))
        .cornerRadius(12)
    }
    
    private func timeAgoString(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    PostView(post: Post.mockPosts[0], service: LASKOService())
        .background(Color("LaskoBackground"))
} 