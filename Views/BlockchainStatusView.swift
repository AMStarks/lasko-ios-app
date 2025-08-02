import SwiftUI

struct BlockchainStatusView: View {
    @ObservedObject var service: LASKOService
    @State private var blockHeight: Int = 0
    @State private var nextBlockTime: Date?
    @State private var isLoading = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Connection Status
            HStack {
                Circle()
                    .fill(service.isConnectedToTelestai ? Color.green : Color.red)
                    .frame(width: 12, height: 12)
                
                Text(service.isConnectedToTelestai ? "Connected to Telestai" : "Disconnected from Telestai")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            if service.isConnectedToTelestai {
                // Blockchain Info
                VStack(spacing: 12) {
                    HStack {
                        Text("Current Block:")
                            .foregroundColor(.white.opacity(0.8))
                        Spacer()
                        Text("\(blockHeight)")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    
                    if let nextTime = nextBlockTime {
                        HStack {
                            Text("Next Block:")
                                .foregroundColor(.white.opacity(0.8))
                            Spacer()
                            Text(timeUntilString(from: nextTime))
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding()
                .background(Color("LaskoCardBackground"))
                .cornerRadius(12)
                
                // Refresh Button
                Button(action: {
                    Task {
                        await refreshBlockchainInfo()
                    }
                }) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "arrow.clockwise")
                        }
                        Text("Refresh Blockchain Info")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color.accentColor)
                    .cornerRadius(22)
                }
                .disabled(isLoading)
            } else {
                // Connection Error
                VStack(spacing: 12) {
                    Image(systemName: "wifi.slash")
                        .font(.title)
                        .foregroundColor(.red)
                    
                    Text("Unable to connect to Telestai network")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Check your internet connection and try again")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding()
                .background(Color("LaskoCardBackground"))
                .cornerRadius(12)
                
                // Retry Button
                Button(action: {
                    Task {
                        await service.testTelestaiConnection()
                    }
                }) {
                    Text("Retry Connection")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.accentColor)
                        .cornerRadius(22)
                }
            }
            
            // Error Message
            if let errorMessage = service.errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .onAppear {
            Task {
                await refreshBlockchainInfo()
            }
        }
    }
    
    private func refreshBlockchainInfo() async {
        isLoading = true
        
        // Get current block height
        if let blockchainInfo = await service.getBlockchainInfo() {
            blockHeight = blockchainInfo.height
        }
        
        // Get next block timing
        if let nextBlock = await service.getNextBlockTiming() {
            nextBlockTime = nextBlock.estimatedTime
        }
        
        isLoading = false
    }
    
    private func timeUntilString(from date: Date) -> String {
        let timeInterval = date.timeIntervalSinceNow
        
        if timeInterval <= 0 {
            return "Now"
        }
        
        let minutes = Int(timeInterval / 60)
        let seconds = Int(timeInterval.truncatingRemainder(dividingBy: 60))
        
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
}

#Preview {
    BlockchainStatusView(service: LASKOService())
        .background(Color("LaskoBackground"))
} 