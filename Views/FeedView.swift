import SwiftUI

struct FeedView: View {
    @StateObject private var service = LASKOService()
    @State private var showingNewPost = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("LaskoBackground")
                    .ignoresSafeArea()
                
                if service.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color.accentColor))
                        .scaleEffect(1.5)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(service.posts) { post in
                                PostView(post: post, service: service)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("LASKO Feed")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingNewPost = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color.accentColor)
                    }
                }
            }
            .sheet(isPresented: $showingNewPost) {
                PostComposerView(service: service)
            }
        }
        .onAppear {
            Task {
                await service.fetchPosts()
            }
        }
    }
}

#Preview {
    FeedView()
} 