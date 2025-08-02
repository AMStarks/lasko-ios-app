import SwiftUI

@main
struct LASKOApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        NavigationView {
            ZStack {
                // Dark teal background matching your brand
                Color("LaskoBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // LASKO Logo
                    VStack(spacing: 15) {
                        // Logo with orange background and white L
                        ZStack {
                            // Orange background shape (slightly tilted)
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.accentColor) // LASKO orange
                                .frame(width: 80, height: 80)
                                .rotationEffect(.degrees(5))
                            
                            // White L
                            Text("L")
                                .font(.system(size: 40, weight: .bold, design: .default))
                                .foregroundColor(.white)
                        }
                        
                        // LASKO text
                        Text("LASKO")
                            .font(.system(size: 28, weight: .bold, design: .default))
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 10) {
                        Text("Decentralized Social Media")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    VStack(spacing: 20) {
                        FeatureRow(icon: "message.fill", title: "Decentralized Posts", description: "Your content, your control")
                        FeatureRow(icon: "shield.fill", title: "Privacy First", description: "No algorithms, no tracking")
                        FeatureRow(icon: "link", title: "Blockchain Powered", description: "Built on Telestai network")
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    Button(action: {
                        // Launch app functionality
                    }) {
                        Text("Get Started")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.accentColor) // LASKO orange
                            .cornerRadius(25)
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("LASKO")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarTitleTextColor(.white)
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color.accentColor) // LASKO orange
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(10)
    }
}

extension View {
    func navigationBarTitleTextColor(_ color: Color) -> some View {
        self.toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("LASKO")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(color)
                }
            }
    }
}

#Preview {
    ContentView()
} 