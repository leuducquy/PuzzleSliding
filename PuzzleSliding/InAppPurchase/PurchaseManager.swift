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

    @Published var purchaseError: PurchaseError?
    

    static func observePurchases() async {
        for await result in Transaction.updates {
            guard case .verified(let transaction) = result,
                  transaction.productID == Constants.AppKey.ProductId else { continue }
            UserDefaults.standard.set(transaction.revocationDate == nil, forKey: Constants.AppKey.AdRemoves)
            await transaction.finish()
        }
    }

    static func refreshAccess() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  transaction.productID == Constants.AppKey.ProductId,
                  transaction.revocationDate == nil else { continue }
            UserDefaults.standard.set(true, forKey: Constants.AppKey.AdRemoves)
            return
        }
        UserDefaults.standard.set(false, forKey: Constants.AppKey.AdRemoves)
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
        guard transaction.productID == Constants.AppKey.ProductId,
              transaction.revocationDate == nil else { return }
        UserDefaults.standard.set(true, forKey: Constants.AppKey.AdRemoves)
        onCompletion()
        Task { await transaction.finish() }
    }

    func restorePurchases(onCompletion: @escaping () -> Void) async {
        do {
            try await AppStore.sync()
            await Self.refreshAccess()
            if Constants.isAdsRemoved { onCompletion() }
        } catch {
            purchaseError = PurchaseError(error: error)
        }
    }
}
