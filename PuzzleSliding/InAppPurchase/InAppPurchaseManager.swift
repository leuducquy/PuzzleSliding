//
//  InAppPurchaseManager.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 10/1/24.
//

import StoreKit
import SwiftUICore

class InAppPurchaseManager: NSObject, ObservableObject, SKProductsRequestDelegate, SKPaymentTransactionObserver {
    
    @Published var products: [SKProduct] = []
    @Published var transactionState: SKPaymentTransactionState?
    @Published var hasProducts = false // To check if products are being fetched
   
    static let shared = InAppPurchaseManager()
    private var productRequest: SKProductsRequest!
    @Published var adsRemoved: Bool = false
    override init() {
        super.init()
        SKPaymentQueue.default().add(self)
      
    }
    
    func fetchProducts() {
        let productIDs = Set([Constants.AppKey.ProductId]) // Replace with your Product ID
        productRequest = SKProductsRequest(productIdentifiers: productIDs)
        productRequest.delegate = self
        productRequest.start()
      
    }
    
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        DispatchQueue.main.async {
            self.hasProducts = true
            self.products = response.products
        }
    }
    
    func purchase(product: SKProduct) {
        guard SKPaymentQueue.canMakePayments() else {
            print("In-App Purchases are disabled.")
            return
        }
        
        let payment = SKPayment(product: product)
        SKPaymentQueue.default().add(payment)
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        for transaction in transactions {
            switch transaction.transactionState {
            case .purchased:
                SKPaymentQueue.default().finishTransaction(transaction)
                adsRemoved = true
                UserDefaults.standard.set(true, forKey: Constants.AppKey.AdRemoves) // Save the purchase
                transactionState = .purchased
                SKPaymentQueue.default().finishTransaction(transaction)
            case .restored:
                SKPaymentQueue.default().finishTransaction(transaction)
                adsRemoved = true
                UserDefaults.standard.set(true, forKey: Constants.AppKey.AdRemoves) // Restore purchase
                transactionState = .restored
            case .failed:
                if let error = transaction.error as NSError?, error.code != SKError.paymentCancelled.rawValue {
                    print("Transaction Failed: \(error.localizedDescription)")
                }
                SKPaymentQueue.default().finishTransaction(transaction)
                transactionState = .failed
            default:
                break
            }
        }
    }
    
    func restorePurchases() {
        SKPaymentQueue.default().restoreCompletedTransactions()
    }
    
    deinit {
        SKPaymentQueue.default().remove(self)
    }
}
