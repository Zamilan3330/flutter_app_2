import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _dbService = DatabaseService();
  User? _user;

  @override
  void initState() {
    super.initState();
    _user = _authService.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    final userName = _user?.displayName ?? 'Хэрэглэгч';
    
    return Scaffold(
      backgroundColor: const Color(0xFF4A9B8E),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Өглөөний мэнд?',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                        onPressed: () {},
                      ),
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
            
            // Balance Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF357A6E),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Нийт үлдэгдэл',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.more_horiz, color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _user != null
                        ? StreamBuilder<double>(
                            stream: _dbService.watchUserBalance(_user!.uid),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const CircularProgressIndicator(
                                  color: Colors.white,
                                );
                              }
                              final balance = snapshot.data ?? 0.0;
                              return Text(
                                '₮ ${balance.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            },
                          )
                        : const Text(
                            '₮ 0.00',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                    const SizedBox(height: 24),
                    _user != null
                        ? StreamBuilder<List<Map<String, dynamic>>>(
                            stream: _dbService.watchUserTransactions(_user!.uid),
                            builder: (context, snapshot) {
                              double lastIncome = 0.0;
                              double lastExpense = 0.0;

                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return Row(
                                  children: [
                                    Expanded(
                                      child: _buildBalanceItem(
                                        icon: Icons.arrow_downward,
                                        label: 'Орлого',
                                        amount: '₮ 0.00',
                                        isIncome: true,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildBalanceItem(
                                        icon: Icons.arrow_upward,
                                        label: 'Зарлага',
                                        amount: '₮ 0.00',
                                        isIncome: false,
                                      ),
                                    ),
                                  ],
                                );
                              }

                              if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                                // Find most recent income and expense transactions by timestamp
                                int lastIncomeTimestamp = 0;
                                int lastExpenseTimestamp = 0;
                                
                                for (var transaction in snapshot.data!) {
                                  final type = transaction['type'] ?? '';
                                  final amount = (transaction['amount'] ?? 0).toDouble();
                                  final timestamp = transaction['timestamp'] ?? 0;
                                  
                                  if ((type == 'deposit' || type == 'transfer_in') && timestamp > lastIncomeTimestamp) {
                                    lastIncome = amount;
                                    lastIncomeTimestamp = timestamp;
                                  } else if ((type == 'payment' || type == 'bill_payment') && timestamp > lastExpenseTimestamp) {
                                    lastExpense = amount;
                                    lastExpenseTimestamp = timestamp;
                                  }
                                }
                              }

                              return Row(
                                children: [
                                  Expanded(
                                    child: _buildBalanceItem(
                                      icon: Icons.arrow_downward,
                                      label: 'Орлого',
                                      amount: '₮ ${lastIncome.toStringAsFixed(2)}',
                                      isIncome: true,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _buildBalanceItem(
                                      icon: Icons.arrow_upward,
                                      label: 'Зарлага',
                                      amount: '₮ ${lastExpense.toStringAsFixed(2)}',
                                      isIncome: false,
                                    ),
                                  ),
                                ],
                              );
                            },
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: _buildBalanceItem(
                                  icon: Icons.arrow_downward,
                                  label: 'Орлого',
                                  amount: '₮ 0.00',
                                  isIncome: true,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildBalanceItem(
                                  icon: Icons.arrow_upward,
                                  label: 'Зарлага',
                                  amount: '₮ 0.00',
                                  isIncome: false,
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Transaction History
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
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Гүйлгээний Түүх',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Бүгдийг харах',
                              style: TextStyle(
                                color: Color(0xFF4A9B8E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _user != null
                          ? StreamBuilder<List<Map<String, dynamic>>>(
                              stream: _dbService.watchUserTransactions(_user!.uid),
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
                                    final isIncome = type == 'deposit' || type == 'transfer_in';
                                    final amount = (transaction['amount'] ?? 0).toDouble();
                                    
                                    final timestamp = transaction['timestamp'];
                                    String date = 'Unknown';
                                    if (timestamp != null) {
                                      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp as int);
                                      final now = DateTime.now();
                                      if (dateTime.year == now.year && dateTime.month == now.month && dateTime.day == now.day) {
                                        date = 'Өнөөдөр';
                                      } else if (dateTime.year == now.year && dateTime.month == now.month && dateTime.day == now.day - 1) {
                                        date = 'Өчигдөр';
                                      } else {
                                        date = '${dateTime.month}/${dateTime.day}/${dateTime.year}';
                                      }
                                    }

                                    String iconText = 'T';
                                    Color iconColor = Colors.grey;
                                    final description = transaction['description'] ?? 'Transaction';
                                    
                                    if (description.isNotEmpty) {
                                      iconText = description.substring(0, 1).toUpperCase();
                                    }
                                    
                                    if (type == 'deposit') {
                                      iconColor = Colors.green;
                                    } else if (type == 'payment' || type == 'bill_payment') {
                                      iconColor = Colors.red;
                                    } else if (type == 'transfer_in') {
                                      iconColor = Colors.blue;
                                    }

                                    return _buildTransactionItem(
                                      description,
                                      date,
                                      '₮ ${amount.toStringAsFixed(2)}',
                                      isIncome,
                                      iconColor,
                                      iconText,
                                    );
                                  },
                                );
                              },
                            )
                          : const Center(
                              child: Text(
                                'Нэвтэрч орно уу',
                                style: TextStyle(color: Colors.grey),
                              ),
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

  Widget _buildBalanceItem({
    required IconData icon,
    required String label,
    required String amount,
    required bool isIncome,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          amount,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(
    String title,
    String date,
    String amount,
    bool isIncome,
    Color iconColor,
    String iconText,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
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
          Text(
            '${isIncome ? '+' : '-'} $amount',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isIncome ? Colors.green : Colors.red,
            ),
          ),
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
              _buildNavItem(Icons.home, true, '/home'),
              _buildNavItem(Icons.bar_chart, false, null),
              _buildNavItem(Icons.account_balance_wallet, false, '/wallet'),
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
