//
//  TransactionViewController.swift
//  CD-BANK
//
//  Created by Sneha on 19/01/24.
//

import UIKit

struct SubParam: Codable {
    let offset: Int
    let totalCount: Int
    let txnHistory: [HistoryResponseModel]?
}

struct HistoryResponseModel: Codable {
    let title: String?
    let reason: String?
    var status: String?
    let authType: String?
    let timeStamp: Double?
    let expiryTime: Double?
    let txnId: String?
    let amount: String?
    let merchant: String?

    init(title: String?, reason: String?, status: String? = nil, authType: String?, timeStamp: Double?, expiryTime: Double?, txnId: String?, amount: String?, merchant: String?) {
        self.title = title
        self.reason = reason
        self.status = status
        self.authType = authType
        self.timeStamp = timeStamp
        self.expiryTime = expiryTime
        self.txnId = txnId
        self.amount = amount
        self.merchant = merchant
    }
}

class TransactionViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var transactionsTableView: UITableView!
    var transactions: [HistoryResponseModel] = []
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return transactions.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        var cell = tableView.dequeueReusableCell(withIdentifier: "Cell")
        if cell == nil {
            cell = UITableViewCell(style: .default, reuseIdentifier: "Cell")
        }
        let transaction = transactions[indexPath.row]
        cell?.textLabel?.numberOfLines = 0
        cell?.textLabel?.text = "Transaction of Amout: \(transaction.amount ?? "") requested by: \(transaction.merchant ?? "") with txn id: \(transaction.txnId ?? "") at: \(transaction.timeStamp ?? 0.0) auth Type: \(transaction.authType ?? "")"
        return cell ?? UITableViewCell()
    }
}

