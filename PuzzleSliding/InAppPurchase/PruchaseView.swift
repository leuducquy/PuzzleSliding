//
//  PruchaseView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 10/3/24.
//
import SwiftUI

struct PurchaseView: View {
    @StateObject private var purchaseManager = PurchaseManager()
    @State private var isPurchasing = false
    @State private var hasPuchased = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text(NSLocalizedString("removeAds", comment: ""))
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding()
                .foregroundColor(Color.white)
                .shadow(radius: 10)

            Text("removeAdsBenefits")
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            if isPurchasing {
                ProgressView("Processing...")
                    .foregroundColor(.yellow)
            }

            List(purchaseManager.products, id: \.id) { product in
                HStack(spacing: 15) {
                    Text(product.displayPrice)
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                        .padding()
                        .background(Constants.Colors.WoodColor)
                        .cornerRadius(10)
                    
                    Spacer()
                    
                    Button(action: {
                        isPurchasing = true
                        Task {
                            await purchaseManager.purchase(product: product) { 
                                dismiss()
                            }
                            isPurchasing = false
                        }
                    }) {

                        TextAdsView(textTitle: product.displayName)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .listRowBackground(Color.clear)
            }
            .listStyle(PlainListStyle())

            Button(action: {
                Task {
                    await purchaseManager.restorePurchases {  
                        dismiss()
                    }
                }
            }) {
                Text(NSLocalizedString("restorePuchase", comment: ""))
                    .font(.system(size: 20))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding()
                    .background(Constants.Colors.WoodColor)
                    .cornerRadius(10)
                    .shadow(radius: 5)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding()
        .onAppear {
            Task {
                isPurchasing = true
                await purchaseManager.fetchProducts()
                isPurchasing = false
            }
        }
        .background(
            ZStack {
                Image("stone-texture-background") // Use your background image here
                    .resizable()
                    .scaledToFill()
                    .edgesIgnoringSafeArea(.all)
                Color.black.opacity(0.5)
                    .edgesIgnoringSafeArea(.all)
            }
        )
        .alert(item: $purchaseManager.purchaseError) { error in
            Alert(
                title: Text("Purchase Error"),
                message: Text(error.localizedDescription),
                dismissButton: .default(Text("OK"))
            )
        }
        .modifier(NavigationBack())
    }
}

struct PurchaseError: Identifiable {
    let id = UUID()
    let error: Error
    var localizedDescription: String {
            return error.localizedDescription
        }
}
#Preview {
    PurchaseView()
}

