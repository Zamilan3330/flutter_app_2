import 'package:flutter/material.dart';
import '../services/database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// Төлбөр баталгаажуулах хуудас
class BillPaymentScreen extends StatefulWidget {
  const BillPaymentScreen({super.key});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

class _BillPaymentScreenState extends State<BillPaymentScreen> {
  final DatabaseService _dbService = DatabaseService();
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final String serviceName = args['serviceName'];
    final String amount = args['amount'];
    final String baseAmount = args['baseAmount'];
    final String fee = args['fee'];
    final String paymentMethod = args['paymentMethod'];
    final Color iconColor = args['iconColor'];
    final String iconText = args['iconText'];
    final int? billTimestamp = args['billTimestamp']; // Get bill timestamp if exists

    return Scaffold(
      backgroundColor: const Color(0xFF4A9B8E),
      body: SafeArea(
        child: Column(
          children: [
            // Толгой хэсэг
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'Bill Payment',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // Агуулга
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
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            // Үйлчилгээний icon
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: iconColor.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: iconText.isNotEmpty
                                    ? Text(
                                        iconText,
                                        style: TextStyle(
                                          color: iconColor,
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                    : Icon(Icons.payment, color: iconColor, size: 40),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Мэдээлэл текст
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                  height: 1.5,
                                ),
                                children: [
                                  const TextSpan(text: 'You will pay '),
                                  TextSpan(
                                    text: serviceName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF4A9B8E),
                                    ),
                                  ),
                                  const TextSpan(text: '\nfor one month with '),
                                  TextSpan(
                                    text: paymentMethod,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF4A9B8E),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 40),

                            // Үнийн дэлгэрэнгүй
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  _buildPriceRow('Үнэ', baseAmount),
                                  const SizedBox(height: 12),
                                  _buildPriceRow('Хураамж', fee),
                                  const SizedBox(height: 12),
                                  const Divider(),
                                  const SizedBox(height: 12),
                                  _buildPriceRow('Нийт', amount, isBold: true),
                                ],
                              ),
                            ),

                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),

                    // Баталгаажуулах товч
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isProcessing ? null : () async {
                            setState(() => _isProcessing = true);

                            try {
                              // $ тэмдэгийг арилгаж, тоо болгох
                              final amountStr = amount.replaceAll('\$', '').replaceAll('₮', '').trim();
                              final amountValue = double.parse(amountStr);

                              // Төлбөр төлөх
                              await _dbService.payBill(
                                serviceName: serviceName,
                                amount: amountValue,
                                paymentMethod: paymentMethod,
                              );

                              // Remove bill from pending list if it came from there
                              if (billTimestamp != null) {
                                final prefs = await SharedPreferences.getInstance();
                                final billsJson = prefs.getString('pending_bills');
                                if (billsJson != null) {
                                  final List<dynamic> billsList = json.decode(billsJson);
                                  billsList.removeWhere((bill) => bill['timestamp'] == billTimestamp);
                                  await prefs.setString('pending_bills', json.encode(billsList));
                                }
                              }

                              if (context.mounted) {
                                Navigator.pushNamed(
                                  context,
                                  '/bill_payment_success',
                                  arguments: {
                                    'serviceName': serviceName,
                                    'amount': amount,
                                    'baseAmount': baseAmount,
                                    'fee': fee,
                                    'paymentMethod': paymentMethod,
                                    'iconColor': iconColor,
                                    'iconText': iconText,
                                  },
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Алдаа гарлаа: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _isProcessing = false);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A9B8E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isProcessing
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Баталгаажуулах',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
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
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildPriceRow(String label, String amount, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: isBold ? Colors.black : Colors.grey[700],
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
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
              _buildNavItem(Icons.home, false, '/home', context),
              _buildNavItem(Icons.bar_chart, false, null, context),
              _buildNavItem(Icons.account_balance_wallet, false, '/wallet', context),
              _buildNavItem(Icons.person_outline, false, null, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, bool isActive, String? route, BuildContext context) {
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
