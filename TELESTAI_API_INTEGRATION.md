# Telestai API Integration for LASKO iOS App

## Overview

This document outlines the integration between the LASKO iOS app and the Telestai blockchain network, based on the official Telestai Project repositories.

## 🔗 Key Telestai Repositories

### Core APIs
- **[telestai-rpc](https://github.com/orgs/Telestai-Project/repositories?type=all)** - Main RPC client for blockchain communication
- **[telestai-rpc-proxy](https://github.com/orgs/Telestai-Project/repositories?type=all)** - Secure RPC proxy for production use
- **[telestai-lib](https://github.com/orgs/Telestai-Project/repositories?type=all)** - JavaScript library for Telestai operations

### Wallet Integration
- **[telestai-jswallet](https://github.com/orgs/Telestai-Project/repositories?type=all)** - JavaScript wallet library
- **[telestai-key](https://github.com/orgs/Telestai-Project/repositories?type=all)** - Address generation and key management
- **[telestai-sign-transaction](https://github.com/orgs/Telestai-Project/repositories?type=all)** - Transaction signing utilities

### Content & Messages
- **[telestai-message](https://github.com/orgs/Telestai-Project/repositories?type=all)** - Message signing and verification

## 🎯 Required API Calls

### 1. Blockchain Information
```swift
// Get current blockchain status
GET /api/blockchain/info
Response: TelestaiBlock

// Get specific block
GET /api/blocks/{height}
Response: TelestaiBlock

// Get next block timing (for LASKO sequential codes)
GET /api/blocks/next
Response: { nextBlockHeight: Int, estimatedTime: Int }
```

### 2. Address & Balance
```swift
// Get address balance
GET /api/address/{address}
Response: TelestaiAddress

// Get address transactions
GET /api/address/{address}/transactions?limit={limit}
Response: [TelestaiTransaction]
```

### 3. Message Signing & Verification
```swift
// Sign a message
POST /api/message/sign
Body: { message: String, address: String, privateKey: String }
Response: TelestaiMessage

// Verify a message
POST /api/message/verify
Body: { message: String, signature: String, address: String }
Response: { valid: Boolean }
```

### 4. LASKO-Specific APIs
```swift
// Submit LASKO post to blockchain
POST /api/lasko/post
Body: { content: String, userAddress: String, signature: String, timestamp: Int, type: "lasko_post" }
Response: { txid: String }

// Get LASKO posts from blockchain
GET /api/lasko/posts?limit={limit}
Response: [TelestaiTransaction]
```

## 🏗️ Architecture Integration

### Layer 1.5 Bridge (Halo Indexer)
```
LASKO iOS App → Halo Indexer → Telestai Blockchain
```

### Data Flow
1. **User creates post** in LASKO iOS app
2. **App signs message** using Telestai wallet
3. **Post submitted** to Halo indexer
4. **Indexer assigns** sequential code (LAS#...)
5. **Post imprinted** on next Telestai block
6. **Post indexed** and displayed in feed

### Sequential Code System
- **Format**: `LAS#0000000000000000000000000000001`
- **Uniqueness**: timestamp + user_address + nonce
- **Block Timing**: Coordinated with Telestai block creation

## 🔧 Implementation Details

### TelestaiAPIService.swift
- **Core RPC Methods**: Blockchain info, block queries
- **Address Methods**: Balance, transaction history
- **Message Methods**: Signing and verification
- **LASKO Methods**: Post submission and retrieval

### LASKOService.swift Integration
- **Dual Mode**: Telestai blockchain + local indexer fallback
- **Connection Status**: Real-time blockchain connectivity
- **Error Handling**: Graceful fallback to local storage

### BlockchainStatusView.swift
- **Connection Status**: Visual indicator of Telestai connectivity
- **Block Information**: Current height, next block timing
- **Error Display**: Connection issues and retry options

## 🚀 Production Configuration

### Endpoints
```swift
// Production
private let rpcEndpoint = "https://api.telestai.io"
private let rpcProxyEndpoint = "https://rpc.telestai.io"

// Testnet (for development)
private let rpcEndpoint = "https://testnet-api.telestai.io"
private let rpcProxyEndpoint = "https://testnet-rpc.telestai.io"
```

### Security Considerations
- **RPC Proxy**: Use secure proxy for production
- **Message Signing**: Client-side signing for privacy
- **Rate Limiting**: Respect API rate limits
- **Error Handling**: Graceful degradation

## 📱 iOS App Features

### Current Implementation
- ✅ **Blockchain Connection**: Real-time status monitoring
- ✅ **Post Creation**: Dual-mode (blockchain + local)
- ✅ **Feed Display**: Blockchain posts with fallback
- ✅ **Status UI**: Connection status in profile

### Planned Features
- 🔄 **Wallet Integration**: Native Telestai wallet
- 🔄 **Message Signing**: Client-side post signing
- 🔄 **Sequential Codes**: LAS# code display
- 🔄 **Block Timing**: Next block countdown

## 🐛 Troubleshooting

### Common Issues
1. **Connection Failed**: Check network and API endpoints
2. **Authentication Error**: Verify API keys and permissions
3. **Rate Limit Exceeded**: Implement request throttling
4. **Blockchain Sync**: Monitor block height synchronization

### Debug Commands
```bash
# Test Telestai connection
curl https://api.telestai.io/api/blockchain/info

# Check RPC proxy
curl https://rpc.telestai.io/api/blockchain/info
```

## 📚 References

- [Telestai Project GitHub](https://github.com/orgs/Telestai-Project/repositories?type=all)
- [Telestai Documentation](https://github.com/Telestai-Project/documentation-telestai)
- [Telestai RPC Guide](https://github.com/Telestai-Project/telestai-rpc)
- [Telestai Message API](https://github.com/Telestai-Project/telestai-message)

---

**Built for the decentralized future of social media** 🚀 