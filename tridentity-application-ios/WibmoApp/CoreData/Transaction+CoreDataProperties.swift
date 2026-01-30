//
//  Transaction+CoreDataProperties.swift
//  WibmoAuthenticator
//
//  Created by Sushil Sahoo on 17/12/18.
//
//

import Foundation
import CoreData


extension Transaction {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Transaction> {
        return NSFetchRequest<Transaction>(entityName: "Transaction")
    }

    @NSManaged public var amount: String?
    @NSManaged public var merchantName: String?
    @NSManaged public var productId: String?
    @NSManaged public var timeStamp: String?
    @NSManaged public var expTimeStamp: Double
    @NSManaged public var type: String?
    @NSManaged public var transactionId: String?
    @NSManaged public var requesterTxnId: String?
    @NSManaged public var authenticationType: String?


}
