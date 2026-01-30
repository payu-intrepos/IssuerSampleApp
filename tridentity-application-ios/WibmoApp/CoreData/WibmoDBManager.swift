//
//  WibmoDBManager.swift
//  WibmoApp
//
//  Created by mamatha YN on 21/01/21.
//

import Foundation
import CoreData

protocol DBDelegate : class {
    func didFinish(_ result: NSFetchedResultsController<Transaction>)
    func didFinish(_ result: [Transaction])
    func didFailed()
}

class WibmoDBManager{
    var coreDataStack: CoreDataStack
    weak var delegate: DBDelegate?
    
    init(CoreDataStack stck: CoreDataStack,Delegate del:DBDelegate?) {
        coreDataStack = stck
        delegate = del
    }    
    
    func fetchFrmContext() {//-> [Transaction]?
        coreDataStack.childContext.perform {
            var fetchResults:[Transaction]

            do {
                let fetchRequest : NSFetchRequest<Transaction> = Transaction.fetchRequest()
                fetchResults = try self.coreDataStack.childContext.fetch(fetchRequest)
                self.delegate?.didFinish(fetchResults)
            } catch {
                self.delegate?.didFailed()
                print("DB Context: Fetch failed")
            }
        }
        //return fetchResults
    }
    func fetchTransaction(trnxId trnid:String) {//-> [Transaction]?
        coreDataStack.childContext.perform {
            var fetchResults:[Transaction]

            do {
                let fetchRequest : NSFetchRequest<Transaction> = Transaction.fetchRequest()
                let predicate = NSPredicate(format: "%K = %@", "transactionId",trnid)
                fetchRequest.predicate = predicate
                fetchResults = try self.coreDataStack.childContext.fetch(fetchRequest)
                self.delegate?.didFinish(fetchResults)
            } catch {
                self.delegate?.didFailed()
                print("DB Context: Fetch trnasaction:\(trnid) failed")
            }
        }
        //return fetchResults
    }
    func fetchFrmController()->NSFetchedResultsController<Transaction>{
        let fetchRequest : NSFetchRequest<Transaction> = Transaction.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key:"timeStamp", ascending: false)]
        let controller = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: coreDataStack.childContext, sectionNameKeyPath: nil, cacheName: nil)
        
        do {
            try controller.performFetch()
        }
        catch {
            print("DB fetch: Fetch failed")
        }
        return controller
    }
    
    //Perform is async background thread which is associated with PrivateQ
    public func insertTransaction(ctrl: TranxConvertor){
       //TODO: check for duplicate entity
        
        coreDataStack.childContext.perform {
            let tr = Transaction(context: self.coreDataStack.childContext)
            tr.merchantName = ctrl.tranInfo?.merchantName
            tr.productId = ctrl.tranInfo?.productId
            tr.amount = ctrl.tranInfo?.amount
            tr.timeStamp = ctrl.tranInfo?.timeStamp
            tr.expTimeStamp = ctrl.tranInfo?.expTimeStamp ?? Double(0)
            tr.transactionId = ctrl.tranInfo?.transactionId
            tr.requesterTxnId = ctrl.tranInfo?.requesterTxnId
            tr.authenticationType = ctrl.tranInfo?.authenticationType
            self.saveChanges()
            print("DB insert: Insertion Success")
        }
    }
    private func saveChanges() {
        self.coreDataStack.childContext.perform {
            guard self.coreDataStack.childContext.hasChanges else { return }

            do {
                //Once child is saved its parent is also saved
                try self.coreDataStack.childContext.save()
            } catch {
                let saveError = error as NSError

                print("DB Error:Unable to Save Changes")
                print("\(saveError), \(saveError.localizedDescription)")
            }
        }
    }
    
    func deleteFrmContext(TransactionID trxID: String){
        self.coreDataStack.childContext.perform {
            
            let fetchRequest : NSFetchRequest<Transaction> = Transaction.fetchRequest()
            
            let predicate = NSPredicate(format: "%K = %@", "transactionId",trxID)
            fetchRequest.predicate = predicate
            do {
                let records = try self.coreDataStack.childContext.fetch(fetchRequest) as! [NSManagedObject]

                for record in records {
                    self.coreDataStack.childContext.delete(record)
                }
                print("DB Delete ")
                self.saveChanges()
            }
            catch {
                print("DB : Error :Unable to delete")
            }
        }
        
    }
    
    //call should be main MainThread
    func deleteFrmController(TransactionIndex fetchedResultsController: NSFetchedResultsController<NSFetchRequestResult>,
                             indexPath: IndexPath){
        let trnxEntry = fetchedResultsController.object(at: indexPath) as! NSManagedObject
        coreDataStack.mainContext.delete(trnxEntry)
        coreDataStack.saveContext()
    }
    
}
