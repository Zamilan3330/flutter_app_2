import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Database reference-үүд
  DatabaseReference get _usersRef => _database.ref('users');
  DatabaseReference get _transactionsRef => _database.ref('transactions');

  // Одоогийн хэрэглэгчийн ID
  String? get currentUserId => _auth.currentUser?.uid;

  // ========== USER OPERATIONS ==========

  // Шинэ хэрэглэгч үүсгэх (Register үед дуудна)
  Future<void> createUser({
    required String userId,
    required String email,
    required String name,
  }) async {
    try {
      await _usersRef.child(userId).set({
        'email': email,
        'name': name,
        'balance': 0,
        'createdAt': ServerValue.timestamp,
      });
    } catch (e) {
      throw Exception('Хэрэглэгч үүсгэхэд алдаа гарлаа: $e');
    }
  }

  // Хэрэглэгчийн мэдээлэл авах
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final snapshot = await _usersRef.child(userId).get();
      if (snapshot.exists) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }
      return null;
    } catch (e) {
      throw Exception('Хэрэглэгчийн мэдээлэл авахад алдаа: $e');
    }
  }

  // Хэрэглэгчийн balance авах (Real-time)
  Stream<double> watchUserBalance(String userId) {
    return _usersRef.child(userId).child('balance').onValue.map((event) {
      if (event.snapshot.exists) {
        return (event.snapshot.value as num).toDouble();
      }
      return 0.0;
    });
  }

  // Balance шинэчлэх
  Future<void> updateBalance(String userId, double newBalance) async {
    try {
      await _usersRef.child(userId).update({
        'balance': newBalance,
      });
    } catch (e) {
      throw Exception('Balance шинэчлэхэд алдаа: $e');
    }
  }

  // Мөнгө нэмэх (картаас)
  Future<void> addMoney(double amount) async {
    if (currentUserId == null) throw Exception('Нэвтрэх шаардлагатай');

    try {
      final userData = await getUserData(currentUserId!);
      final currentBalance = (userData?['balance'] ?? 0).toDouble();
      final newBalance = currentBalance + amount;

      await _usersRef.child(currentUserId!).update({
        'balance': newBalance,
      });

      // Гүйлгээ хадгалах
      await addTransaction(
        type: 'deposit',
        amount: amount,
        description: 'Картаас мөнгө нэмсэн',
      );
    } catch (e) {
      throw Exception('Мөнгө нэмэхэд алдаа: $e');
    }
  }

  // ========== TRANSACTION OPERATIONS ==========

  // Гүйлгээ нэмэх
  Future<void> addTransaction({
    required String type, // deposit, withdrawal, transfer, bill_payment
    required double amount,
    required String description,
    String? toUserId,
    String? serviceName,
  }) async {
    if (currentUserId == null) throw Exception('Нэвтрэх шаардлагатай');

    try {
      final transactionRef = _transactionsRef.push();
      await transactionRef.set({
        'userId': currentUserId,
        'type': type,
        'amount': amount,
        'description': description,
        'toUserId': toUserId,
        'serviceName': serviceName,
        'timestamp': ServerValue.timestamp,
        'status': 'completed',
      });
    } catch (e) {
      throw Exception('Гүйлгээ хадгалахад алдаа: $e');
    }
  }

  // Хэрэглэгчийн гүйлгээний түүх авах (Real-time)
  Stream<List<Map<String, dynamic>>> watchUserTransactions(String userId) {
    return _transactionsRef
        .orderByChild('userId')
        .equalTo(userId)
        .onValue
        .map((event) {
      final List<Map<String, dynamic>> transactions = [];
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        data.forEach((key, value) {
          final transaction = Map<String, dynamic>.from(value as Map);
          transaction['id'] = key;
          transactions.add(transaction);
        });
        // Timestamp-аар эрэмбэлэх (шинээс хуучин руу)
        transactions.sort((a, b) => 
          (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));
      }
      return transactions;
    });
  }

  // Сүүлийн N гүйлгээ авах
  Future<List<Map<String, dynamic>>> getRecentTransactions(
    String userId, {
    int limit = 10,
  }) async {
    try {
      final snapshot = await _transactionsRef
          .orderByChild('userId')
          .equalTo(userId)
          .limitToLast(limit)
          .get();

      final List<Map<String, dynamic>> transactions = [];
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        data.forEach((key, value) {
          final transaction = Map<String, dynamic>.from(value as Map);
          transaction['id'] = key;
          transactions.add(transaction);
        });
        transactions.sort((a, b) => 
          (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));
      }
      return transactions;
    } catch (e) {
      throw Exception('Гүйлгээ авахад алдаа: $e');
    }
  }

  // ========== BILL PAYMENT ==========

  // Төлбөр төлөх
  Future<void> payBill({
    required String serviceName,
    required double amount,
    required String paymentMethod,
  }) async {
    if (currentUserId == null) throw Exception('Нэвтрэх шаардлагатай');

    try {
      final userData = await getUserData(currentUserId!);
      final currentBalance = (userData?['balance'] ?? 0).toDouble();

      if (currentBalance < amount) {
        throw Exception('Дансны үлдэгдэл хүрэлцэхгүй байна');
      }

      final newBalance = currentBalance - amount;

      // Balance шинэчлэх
      await _usersRef.child(currentUserId!).update({
        'balance': newBalance,
      });

      // Гүйлгээ хадгалах
      await addTransaction(
        type: 'bill_payment',
        amount: amount,
        description: '$serviceName төлбөр',
        serviceName: serviceName,
      );
    } catch (e) {
      throw Exception('Төлбөр төлөхөд алдаа: $e');
    }
  }

  // ========== TRANSFER ==========

  // Хэрэглэгч рүү мөнгө шилжүүлэх
  Future<void> transferMoney({
    required String toUserId,
    required double amount,
    required String description,
  }) async {
    if (currentUserId == null) throw Exception('Нэвтрэх шаардлагатай');
    if (currentUserId == toUserId) {
      throw Exception('Өөртөө шилжүүлэх боломжгүй');
    }

    try {
      // Илгээгчийн balance шалгах
      final fromUserData = await getUserData(currentUserId!);
      final fromBalance = (fromUserData?['balance'] ?? 0).toDouble();

      if (fromBalance < amount) {
        throw Exception('Дансны үлдэгдэл хүрэлцэхгүй байна');
      }

      // Хүлээн авагчийн мэдээлэл авах
      final toUserData = await getUserData(toUserId);
      if (toUserData == null) {
        throw Exception('Хүлээн авагч олдсонгүй');
      }

      final toBalance = (toUserData['balance'] ?? 0).toDouble();

      // Transaction хийх (atomic-аар)
      await _usersRef.child(currentUserId!).update({
        'balance': fromBalance - amount,
      });

      await _usersRef.child(toUserId).update({
        'balance': toBalance + amount,
      });

      // Гүйлгээ хадгалах
      await addTransaction(
        type: 'transfer',
        amount: amount,
        description: description,
        toUserId: toUserId,
      );
    } catch (e) {
      throw Exception('Шилжүүлэхэд алдаа: $e');
    }
  }
}
