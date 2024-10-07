//
//  PurchaseManager.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 10/3/24.
//

import StoreKit
import SwiftUI

@MainActor
class PurchaseManager: ObservableObject {


    @Published var products: [Product] = []
    @Published var purchasedProducts: [Product] = []
    @Published var purchaseError: PurchaseError?
    

    init() {
        Task {
            await fetchProducts()
        }
    }
    
    // Fetch in-app purchase products from App Store
    func fetchProducts() async {
        do {
            let products = try await Product.products(for: [Constants.AppKey.ProductId])
            self.products = products
            print("fetch products: \(products)")
        } catch {
            print("Failed to fetch products: \(error)")
            purchaseError = PurchaseError(error: error) 
        }
    }
    
    // Purchase a product
    func purchase(product: Product , onCompletion: @escaping () -> Void) async {
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    // Transaction successful and verified
                    handlePurchased(transaction: transaction,onCompletion:onCompletion)
                case .unverified(_, _):
                   
                    // Transaction failed verification
                    print("Transaction unverified.")
                }
            case .userCancelled:
              
                // User canceled the transaction
                print("Purchase cancelled.")
            case .pending:
              
                // Transaction is pending
                print("Purchase pending.")
            @unknown default:
              
                print("Unknown transaction state.")
            }
        } catch {
            print("Purchase failed: \(error)")
            purchaseError = PurchaseError(error: error) 
        }
    }
    
    // Handle a completed purchase
    func handlePurchased(transaction: StoreKit.Transaction, onCompletion: @escaping () -> Void) {
        print("Purchased \(transaction.productID)")
        if let purchasedProduct = products.first(where: { $0.id == transaction.productID }) {
            purchasedProducts.append(purchasedProduct)
            onCompletion()
        }
        
        // Finish the transaction
        Task {
            await transaction.finish()
            
        }
    }
    
    // Restore purchases
    func restorePurchases(onCompletion: @escaping () -> Void) async {
        do {
            for await result in Transaction.currentEntitlements {
                switch result {
                case .verified(let transaction):
                    handlePurchased(transaction: transaction,onCompletion: onCompletion)
                case .unverified(_, _):
                
                    print("Unverified transaction.")
                }
            }
        } catch {
           
            print("Failed to restore purchases: \(error)")
        }
    }
}
