import Foundation

// MARK: - Telestai API Models
struct TelestaiBlock: Codable {
    let height: Int
    let hash: String
    let timestamp: Int
    let transactions: [String]
}

struct TelestaiTransaction: Codable {
    let txid: String
    let blockHeight: Int
    let timestamp: Int
    let inputs: [String]
    let outputs: [String]
}

struct TelestaiAddress: Codable {
    let address: String
    let balance: Double
    let unconfirmedBalance: Double
    let txCount: Int
}

struct TelestaiMessage: Codable {
    let message: String
    let signature: String
    let address: String
    let timestamp: Int
}

// MARK: - Telestai API Service
class TelestaiAPIService: ObservableObject {
    @Published var isConnected = false
    @Published var lastBlockHeight: Int = 0
    @Published var errorMessage: String?
    
    // Configuration
    private let rpcEndpoint = "https://api.telestai.io" // Production endpoint
    private let rpcProxyEndpoint = "https://rpc.telestai.io" // RPC proxy
    private let networkType = "mainnet" // or "testnet"
    
    // MARK: - Core RPC Methods
    
    /// Get current blockchain info
    func getBlockchainInfo() async -> TelestaiBlock? {
        let endpoint = "\(rpcEndpoint)/api/blockchain/info"
        
        do {
            let (data, _) = try await URLSession.shared.data(from: URL(string: endpoint)!)
            let block = try JSONDecoder().decode(TelestaiBlock.self, from: data)
            
            DispatchQueue.main.async {
                self.lastBlockHeight = block.height
                self.isConnected = true
            }
            
            return block
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to get blockchain info: \(error.localizedDescription)"
                self.isConnected = false
            }
            return nil
        }
    }
    
    /// Get block by height
    func getBlock(height: Int) async -> TelestaiBlock? {
        let endpoint = "\(rpcEndpoint)/api/blocks/\(height)"
        
        do {
            let (data, _) = try await URLSession.shared.data(from: URL(string: endpoint)!)
            return try JSONDecoder().decode(TelestaiBlock.self, from: data)
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to get block \(height): \(error.localizedDescription)"
            }
            return nil
        }
    }
    
    /// Get next block timing (for LASKO sequential codes)
    func getNextBlockTiming() async -> (height: Int, estimatedTime: Date)? {
        let endpoint = "\(rpcEndpoint)/api/blocks/next"
        
        do {
            let (data, _) = try await URLSession.shared.data(from: URL(string: endpoint)!)
            let response = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            
            if let height = response?["nextBlockHeight"] as? Int,
               let estimatedTime = response?["estimatedTime"] as? Int {
                return (height, Date(timeIntervalSince1970: TimeInterval(estimatedTime)))
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to get next block timing: \(error.localizedDescription)"
            }
        }
        return nil
    }
    
    // MARK: - Address & Balance Methods
    
    /// Get address balance
    func getAddressBalance(address: String) async -> TelestaiAddress? {
        let endpoint = "\(rpcEndpoint)/api/address/\(address)"
        
        do {
            let (data, _) = try await URLSession.shared.data(from: URL(string: endpoint)!)
            return try JSONDecoder().decode(TelestaiAddress.self, from: data)
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to get address balance: \(error.localizedDescription)"
            }
            return nil
        }
    }
    
    /// Get address transactions
    func getAddressTransactions(address: String, limit: Int = 50) async -> [TelestaiTransaction]? {
        let endpoint = "\(rpcEndpoint)/api/address/\(address)/transactions?limit=\(limit)"
        
        do {
            let (data, _) = try await URLSession.shared.data(from: URL(string: endpoint)!)
            return try JSONDecoder().decode([TelestaiTransaction].self, from: data)
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to get address transactions: \(error.localizedDescription)"
            }
            return nil
        }
    }
    
    // MARK: - Message & Content Methods (for LASKO posts)
    
    /// Sign a message with address
    func signMessage(message: String, address: String, privateKey: String) async -> TelestaiMessage? {
        let endpoint = "\(rpcEndpoint)/api/message/sign"
        
        do {
            var request = URLRequest(url: URL(string: endpoint)!)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let payload = [
                "message": message,
                "address": address,
                "privateKey": privateKey
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            
            let (data, _) = try await URLSession.shared.data(for: request)
            return try JSONDecoder().decode(TelestaiMessage.self, from: data)
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to sign message: \(error.localizedDescription)"
            }
            return nil
        }
    }
    
    /// Verify a signed message
    func verifyMessage(message: String, signature: String, address: String) async -> Bool {
        let endpoint = "\(rpcEndpoint)/api/message/verify"
        
        do {
            var request = URLRequest(url: URL(string: endpoint)!)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let payload = [
                "message": message,
                "signature": signature,
                "address": address
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                return httpResponse.statusCode == 200
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to verify message: \(error.localizedDescription)"
            }
        }
        return false
    }
    
    // MARK: - LASKO-Specific Methods
    
    /// Submit a LASKO post to the blockchain
    func submitLaskoPost(content: String, userAddress: String, signature: String) async -> String? {
        let endpoint = "\(rpcEndpoint)/api/lasko/post"
        
        do {
            var request = URLRequest(url: URL(string: endpoint)!)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let payload = [
                "content": content,
                "userAddress": userAddress,
                "signature": signature,
                "timestamp": Int(Date().timeIntervalSince1970),
                "type": "lasko_post"
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                let responseData = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                return responseData?["txid"] as? String
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to submit LASKO post: \(error.localizedDescription)"
            }
        }
        return nil
    }
    
    /// Get LASKO posts from blockchain
    func getLaskoPosts(limit: Int = 50) async -> [TelestaiTransaction]? {
        let endpoint = "\(rpcEndpoint)/api/lasko/posts?limit=\(limit)"
        
        do {
            let (data, _) = try await URLSession.shared.data(from: URL(string: endpoint)!)
            return try JSONDecoder().decode([TelestaiTransaction].self, from: data)
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to get LASKO posts: \(error.localizedDescription)"
            }
            return nil
        }
    }
    
    // MARK: - Connection Test
    
    /// Test connection to Telestai network
    func testConnection() async -> Bool {
        return await getBlockchainInfo() != nil
    }
} 