import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// Түрийвч хуудас - Гүйлгээний түүх, үлдэгдэл харуулна
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with SingleTickerProviderStateMixin {
  // Tab - 2 tab-ын хооронд шилжих
  late TabController _tabController;
  final DatabaseService _dbService = DatabaseService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    // Tab controller эхлүүлэх - 2 tab байна
    _tabController = TabController(length: 2, vsync: this);
    
    // Tab өөрчлөлт сонсох
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {}); // UI шинэчлэх
      }
    });
  }

  @override
  void dispose() {
    // Tab controller-г устгах
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A9B8E),
      body: SafeArea(
        child: Column(
          children: [
            // Толгой хэсэг - Буцах, гарчиг, мэдэгдэл
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Буцах товч
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                  ),
                  // Хуудасны гарчиг
                  const Text(
                    'Түрүүвч',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Мэдэгдлийн товч (улаан цэгтэй)
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                        onPressed: () {},
                      ),
                      // Улаан цэг - шинэ мэдэгдэл байгааг харуулна
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Үлдэгдэл харуулах карт
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Үлдэгдлийн гарчиг
                  const Text(
                    'Нийт үлдэгдэл',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Үлдэгдэл - Real-time
                  _auth.currentUser != null
                      ? StreamBuilder<double>(
                          stream: _dbService.watchUserBalance(_auth.currentUser!.uid),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const CircularProgressIndicator();
                            }
                            final balance = snapshot.data ?? 0.0;
                            return Text(
                              '₮ ${balance.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        )
                      : const Text(
                          '₮ 2,548,000.00',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  const SizedBox(height: 24),
                  // Үйлдлийн товчнууд
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(Icons.add, 'Нэмэх'),
                      _buildActionButton(Icons.grid_view, 'Төлбөр'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Tab болон агуулга
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Tab Bar - 2 сонголттой
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: const Color(0xFF4A9B8E),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.grey,
                        dividerColor: Colors.transparent,
                        tabs: const [
                          Tab(
                            height: 40,
                            child: Center(child: Text('Гүйлгээнүүд')),
                          ),
                          Tab(
                            height: 40,
                            child: Center(child: Text('Хүлээгдэж буй гүйлгээ')),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Tab-ын агуулга
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildTransactionsTab(), // Гүйлгээний жагсаалт
                          _buildPendingTab(),      // Хүлээгдэж буй гүйлгээ
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // Үйлдлийн товч үүсгэх (Нэмэх, Төлбөр)
  Widget _buildActionButton(IconData icon, String label) {
    return InkWell(
      onTap: () {
        if (label == 'Нэмэх') {
          // Түрийвч холбох хуудас руу шилжих
          Navigator.pushNamed(context, '/connect_wallet');
        } else if (label == 'Төлбөр') {
          // Төлбөр нэмэх хуудас руу шилжих
          Navigator.pushNamed(context, '/add_expense');
        }
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: const Color(0xFF4A9B8E),
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // Гүйлгээний tab
  Widget _buildTransactionsTab() {
    if (_auth.currentUser == null) {
      // Mock data - нэвтрээгүй бол
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          _buildTransactionItem(
            'Upwork',
            'Today',
            '₮ 850,000.00',
            true,
            Colors.green,
            'U',
          ),
          _buildTransactionItem(
            'Transfer',
            'Yesterday',
            '₮ 85,000.00',
            false,
            Colors.grey,
            '',
          ),
          _buildTransactionItem(
            'Paypal',
            'Jan 30, 2022',
            '₮ 1,406,000.00',
            true,
            Colors.blue,
            'P',
          ),
          _buildTransactionItem(
            'Youtube',
            'Jan 16, 2022',
            '₮ 11,990.00',
            false,
            Colors.red,
            'Y',
          ),
        ],
      );
    }

    // Real-time transactions - нэвтэрсэн бол
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _dbService.watchUserTransactions(_auth.currentUser!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'Гүйлгээ байхгүй байна',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        final transactions = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];
            final type = transaction['type'] ?? '';
            final isIncome = type == 'deposit' || type == 'transfer';
            final amount = (transaction['amount'] ?? 0).toDouble();
            
            // Timestamp-ийг огноо болгох
            final timestamp = transaction['timestamp'];
            String date = 'Unknown';
            if (timestamp != null) {
              final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp as int);
              date = '${dateTime.month}/${dateTime.day}/${dateTime.year}';
            }

            return _buildTransactionItem(
              transaction['description'] ?? 'Transaction',
              date,
              '₮ ${amount.toStringAsFixed(2)}',
              isIncome,
              isIncome ? Colors.green : Colors.red,
              (transaction['description'] ?? 'T').substring(0, 1).toUpperCase(),
            );
          },
        );
      },
    );
  }

  // Хүлээгдэж буй гүйлгээний tab
  Widget _buildPendingTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getPendingBills(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                'Хүлээгдэж буй төлбөр байхгүй',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final bill = snapshot.data![index];
            return _buildTransactionItem(
              bill['name'],
              bill['date'],
              '₮ ${bill['amount']}',
              false,
              _getCategoryColor(bill['category']),
              bill['icon'],
              showPayButton: true,
              billTimestamp: bill['timestamp'],
            );
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _getPendingBills() async {
    final prefs = await SharedPreferences.getInstance();
    final billsJson = prefs.getString('pending_bills');
    if (billsJson == null) return [];
    
    final List<dynamic> billsList = json.decode(billsJson);
    return billsList.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'netflix':
        return Colors.red;
      case 'spotify':
        return Colors.green;
      case 'shopping':
        return Colors.blue;
      case 'food':
        return Colors.orange;
      case 'transport':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  // Гүйлгээний нэг бичлэг харуулах
  Widget _buildTransactionItem(
    String title,     // Гүйлгээний нэр
    String date,      // Огноо
    String amount,    // Дүн
    bool isIncome,    // Орлого эсвэл зарлага
    Color iconColor,  // Icon-ий өнгө
    String iconText,  // Icon дээрх текст
    {bool showPayButton = false,  // Төлөх товч харуулах эсэх
    int? billTimestamp}  // Төлбөрийн timestamp (хүлээгдэж буй гүйлгээнд л байна)
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          // Гүйлгээний icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: iconText.isNotEmpty
                  ? Text(
                      iconText,
                      style: TextStyle(
                        color: iconColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : Icon(Icons.person, color: iconColor),
            ),
          ),
          const SizedBox(width: 12),
          // Гүйлгээний нэр, огноо
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          // Дүн (орлого/зарлага)
          Text(
            '${isIncome ? '+' : '-'} $amount',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isIncome ? Colors.green : Colors.red, // Ногоон - орлого, Улаан - зарлага
            ),
          ),
          // Төлөх товч
          if (showPayButton) ...[
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () {
                // Remove ₮ symbol and parse amount
                final cleanAmount = amount.replaceAll('₮', '').replaceAll(',', '').trim();
                
                Navigator.pushNamed(
                  context,
                  '/bill_details',
                  arguments: {
                    'serviceName': title,
                    'date': date,
                    'amount': cleanAmount,
                    'iconColor': Color(iconColor.value),
                    'iconText': iconText,
                    'billTimestamp': billTimestamp, // Pass timestamp to identify the bill
                  },  
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A9B8E),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Төлөх',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(Icons.home, false, '/home'),
              _buildNavItem(Icons.bar_chart, false, null),
              _buildNavItem(Icons.account_balance_wallet, true, '/wallet'),
              _buildNavItem(Icons.person_outline, false, null),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, bool isActive, String? route) {
    return IconButton(
      icon: Icon(
        icon,
        color: isActive ? const Color(0xFF4A9B8E) : Colors.grey,
        size: 28,
      ),
      onPressed: () {
        if (route != null) {
          Navigator.pushReplacementNamed(context, route);
        }
      },
    );
  }
}
