import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/party_model.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';
import '../models/bill_model.dart';
import '../models/worker_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Parties
  Stream<List<Party>> getParties() {
    return _db.collection('parties').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Party.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  Future<void> addParty(Party party) {
    return _db.collection('parties').add(party.toJson());
  }

  Future<void> updateParty(Party party) {
    return _db.collection('parties').doc(party.id).update(party.toJson());
  }

  Future<void> updatePartyBalance(String id, double amountChange) {
    return _db.collection('parties').doc(id).update({
      'balance': FieldValue.increment(amountChange),
    });
  }

  // Bills
  Future<void> addBill(Bill bill) {
    return _db.collection('bills').add(bill.toJson());
  }

  Stream<List<Bill>> getBills({String? partyId}) {
    Query query = _db.collection('bills').orderBy('date', descending: true);
    if (partyId != null) {
      query = query.where('partyId', isEqualTo: partyId);
    }
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Bill.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  // Transactions (Rojmel/Ledger)
  Stream<List<TransactionModel>> getTransactions({String? partyId}) {
    Query query = _db.collection('transactions').orderBy('date', descending: true);
    if (partyId != null) {
      query = query.where('partyId', isEqualTo: partyId);
    }
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => TransactionModel.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  Future<void> addTransaction(TransactionModel transaction) {
    return _db.collection('transactions').add(transaction.toJson());
  }

  // Stock
  Stream<List<Product>> getProducts() {
    return _db.collection('products').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Product.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  Future<void> addProduct(Product product) {
    return _db.collection('products').add(product.toJson());
  }

  Future<void> updateProductStock(String productId, double quantityChange) {
    return _db.collection('products').doc(productId).update({
      'quantity': FieldValue.increment(quantityChange),
    });
  }

  Future<void> deleteProduct(String id) {
    return _db.collection('products').doc(id).delete();
  }

  // Workers
  Stream<List<WorkerModel>> getWorkers() {
    return _db.collection('workers').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => WorkerModel.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  Future<void> addWorker(WorkerModel worker) {
    return _db.collection('workers').add(worker.toJson());
  }

  Future<void> deleteWorker(String id) {
    return _db.collection('workers').doc(id).delete();
  }
}
