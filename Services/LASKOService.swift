import Foundation

class LASKOService: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isConnectedToTelestai = false
    
    private let baseURL = "http://localhost:3000/api"
    private let telestaiService = TelestaiAPIService()
    
    init() {
        loadMockData()
        Task {
            await testTelestaiConnection()
        }
    }
    
    // MARK: - Telestai Integration
    
    private func testTelestaiConnection() async {
        isConnectedToTelestai = await telestaiService.testConnection()
    }
    
    // MARK: - Mock Data for Development
    func loadMockData() {
        posts = Post.mockPosts
    }
    
    // MARK: - API Methods
    
    func fetchPosts() async {
        isLoading = true
        errorMessage = nil
        
        // First try to get posts from Telestai blockchain
        if isConnectedToTelestai {
            if let telestaiPosts = await telestaiService.getLaskoPosts(limit: 50) {
                // Convert Telestai transactions to Post objects
                let blockchainPosts = telestaiPosts.compactMap { transaction in
                    // Parse transaction data to extract post content
                    // This would need to be implemented based on actual transaction format
                    return Post(
                        id: transaction.txid,
                        content: "Blockchain post from \(transaction.txid.prefix(8))...",
                        author: "telestai_user",
                        timestamp: Date(timeIntervalSince1970: TimeInterval(transaction.timestamp)),
                        likes: 0,
                        replies: 0
                    )
                }
                
                DispatchQueue.main.async {
                    self.posts = blockchainPosts
                    self.isLoading = false
                }
                return
            }
        }
        
        // Fallback to local indexer
        do {
            let url = URL(string: "\(baseURL)/posts")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let fetchedPosts = try JSONDecoder().decode([Post].self, from: data)
            
            DispatchQueue.main.async {
                self.posts = fetchedPosts
                self.isLoading = false
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to fetch posts: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    func createPost(content: String, author: String) async -> Bool {
        // First try to submit to Telestai blockchain
        if isConnectedToTelestai {
            // For now, we'll use a mock signature
            // In production, this would be signed by the user's wallet
            let mockSignature = "mock_signature_\(Date().timeIntervalSince1970)"
            let mockAddress = "TLS_\(author)_\(Int.random(in: 1000...9999))"
            
            if let txid = await telestaiService.submitLaskoPost(
                content: content,
                userAddress: mockAddress,
                signature: mockSignature
            ) {
                let newPost = Post(
                    id: txid,
                    content: content,
                    author: author,
                    timestamp: Date(),
                    likes: 0,
                    replies: 0
                )
                
                DispatchQueue.main.async {
                    self.posts.insert(newPost, at: 0)
                }
                return true
            }
        }
        
        // Fallback to local indexer
        do {
            let url = URL(string: "\(baseURL)/posts")!
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let postData = [
                "content": content,
                "author": author
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: postData)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                let newPost = try JSONDecoder().decode(Post.self, from: data)
                DispatchQueue.main.async {
                    self.posts.insert(newPost, at: 0)
                }
                return true
            } else {
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to create post"
                }
                return false
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Error creating post: \(error.localizedDescription)"
            }
            return false
        }
    }
    
    func likePost(_ post: Post) async {
        // Mock implementation for now
        DispatchQueue.main.async {
            if let index = self.posts.firstIndex(where: { $0.id == post.id }) {
                self.posts[index] = Post(
                    id: post.id,
                    content: post.content,
                    author: post.author,
                    timestamp: post.timestamp,
                    likes: post.likes + 1,
                    replies: post.replies,
                    isLiked: true
                )
            }
        }
    }
    
    // MARK: - Telestai Blockchain Methods
    
    func getBlockchainInfo() async -> TelestaiBlock? {
        return await telestaiService.getBlockchainInfo()
    }
    
    func getNextBlockTiming() async -> (height: Int, estimatedTime: Date)? {
        return await telestaiService.getNextBlockTiming()
    }
    
    func getAddressBalance(address: String) async -> TelestaiAddress? {
        return await telestaiService.getAddressBalance(address: address)
    }
    
    func signMessage(message: String, address: String, privateKey: String) async -> TelestaiMessage? {
        return await telestaiService.signMessage(message: message, address: address, privateKey: privateKey)
    }
    
    func verifyMessage(message: String, signature: String, address: String) async -> Bool {
        return await telestaiService.verifyMessage(message: message, signature: signature, address: address)
    }
} 