//
//  InAppPurchaseManager.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 10/1/24.
//

import StoreKit
import SwiftUICore

class InAppPurchaseManager: NSObject, ObservableObject {
    
    @Published var products: [Product] = []
//    @Published var transactionState: SKPaymentTransactionState?
    @Published var hasProducts = false // To check if products are being fetched
   
    static let shared = InAppPurchaseManager()
//    private var productRequest: SKProductsRequest!
    @Published var adsRemoved: Bool = false
    override init() {
        super.init()
        Task {
                        products = try await fetchProducts()
                    }
        observeTransactionUpdates()
      
    }
    func observeTransactionUpdates() {
        Task {
            for await verificationResult in Transaction.updates {
                switch verificationResult {
                case .verified(let transaction):
                    // Transaction is verified, unlock content
                    print("Transaction verified: \(transaction)")
                    adsRemoved = true
                    UserDefaults.standard.set(true, forKey: Constants.AppKey.AdRemoves) // Save the purchase
                    // Perform actions like unlocking content
                    await transaction.finish() // Mark transaction as complete
                case .unverified(let transaction, let error):
                    adsRemoved = false
                    UserDefaults.standard.set(false, forKey: Constants.AppKey.AdRemoves) // Save the purchase
                    // Transaction verification failed
                    print("Transaction unverified: \(error.localizedDescription)")
                    // Handle the unverified transaction (e.g., ignore, log, etc.)
                }
            }
        }
    }
//
//    func fetchProducts() {
//        let productIDs = Set([Constants.AppKey.ProductId]) // Replace with your Product ID
//        productRequest = SKProductsRequest(productIdentifiers: productIDs)
//        productRequest.delegate = self
//        productRequest.start()
//      
//    }
    func fetchProducts() async throws -> [Product] {
        let productIDs = [Constants.AppKey.ProductId] // Replace with your product IDs
        let products = try await Product.products(for: productIDs)
        return products
    }
//    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
//        DispatchQueue.main.async {
//            self.hasProducts = true
//            self.products = response.products
//        }
//    }
    func purchaseProduct(product: Product) async {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    adsRemoved = true
                    UserDefaults.standard.set(true, forKey: Constants.AppKey.AdRemoves) // Save the purchase
                    print("Purchase successful: \(transaction)")
                    await transaction.finish() // Finish the transaction
                case .unverified(_, let error):
                    // Verification failed
                    adsRemoved = false
                    UserDefaults.standard.set(false, forKey: Constants.AppKey.AdRemoves) // Save the purchase
                }
            case .userCancelled:
                adsRemoved = false
                UserDefaults.standard.set(false, forKey: Constants.AppKey.AdRemoves) // Save the purchase
                print("User cancelled the purchase.")
            case .pending:
                print("Purchase pending.")
            }
        } catch {
            adsRemoved = false
            UserDefaults.standard.set(false, forKey: Constants.AppKey.AdRemoves) // Save the purchase
            print("Purchase error: \(error.localizedDescription)")
        }
    }
//    func purchase(product: SKProduct) {
//        guard AppStore.canMakePayments else {
//            print("In-App Purchases are disabled.")
//            return
//        }
//        
//        let payment = SKPayment(product: product)
//        SKPaymentQueue.default().add(payment)
//    }
    
//    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
//        for transaction in transactions {
//            switch transaction.transactionState {
//            case .purchased:
//                SKPaymentQueue.default().finishTransaction(transaction)
//                adsRemoved = true
//                UserDefaults.standard.set(true, forKey: Constants.AppKey.AdRemoves) // Save the purchase
//                transactionState = .purchased
//                SKPaymentQueue.default().finishTransaction(transaction)
//            case .restored:
//                SKPaymentQueue.default().finishTransaction(transaction)
//                adsRemoved = true
//                UserDefaults.standard.set(true, forKey: Constants.AppKey.AdRemoves) // Restore purchase
//                transactionState = .restored
//            case .failed:
//                if let error = transaction.error as NSError?, error.code != SKError.paymentCancelled.rawValue {
//                    print("Transaction Failed: \(error.localizedDescription)")
//                }
//                SKPaymentQueue.default().finishTransaction(transaction)
//                transactionState = .failed
//            default:
//                break
//            }
//        }
//    }
//    
    func restorePurchases() async -> Bool {
        do {
            let result = try await  AppStore.sync()
            return true
        }catch {
            return false
        }
    }
   
}
