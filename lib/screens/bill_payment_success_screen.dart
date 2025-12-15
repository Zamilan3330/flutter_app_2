import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:convert';

// Төлбөр амжилттай төлөгдсөн хуудас
class BillPaymentSuccessScreen extends StatefulWidget {
  const BillPaymentSuccessScreen({super.key});

  @override
  State<BillPaymentSuccessScreen> createState() => _BillPaymentSuccessScreenState();
}

class _BillPaymentSuccessScreenState extends State<BillPaymentSuccessScreen> {
  bool _isExpanded = false;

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

    // Гүйлгээний дугаар үүсгэх
    final String transactionId = '2092913832472..';
    final String currentDate = 'Feb 28, 2022';
    final String currentTime = '08:15 AM';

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
                    onPressed: () {
                      // Wallet screen руу буцах
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/wallet',
                        (route) => route.isFirst,
                      );
                    },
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
                            // Амжилттай гарчиг
                            const Text(
                              'Амжилттай Төлөгдлөө',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A9B8E),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              serviceName,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Check icon
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: const BoxDecoration(
                                color: Color(0xFF4A9B8E),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 48,
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Гүйлгээний дэлгэрэнгүй (Expandable)
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Гүйлгээний дэлгэрэнгүй',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Icon(
                                          _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                          color: Colors.grey[600],
                                        ),
                                      ],
                                    ),
                                    if (_isExpanded) ...[
                                      const SizedBox(height: 16),
                                      const Divider(),
                                      const SizedBox(height: 16),
                                      _buildDetailRow('Төлбөрийн хэрэгсэл', paymentMethod),
                                      const SizedBox(height: 12),
                                      _buildDetailRow('Төлөв', 'Хийгдсэн', valueColor: const Color(0xFF4A9B8E)),
                                      const SizedBox(height: 12),
                                      _buildDetailRow('Цаг', currentTime),
                                      const SizedBox(height: 12),
                                      _buildDetailRow('Огноо', currentDate),
                                      const SizedBox(height: 12),
                                      _buildDetailRow(
                                        'Гүйлгээний дугаар',
                                        transactionId,
                                        showCopy: true,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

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
                                  _buildPriceRow('Хураамж', '- $fee'),
                                  const SizedBox(height: 12),
                                  const Divider(),
                                  const SizedBox(height: 12),
                                  _buildPriceRow('Нийт', amount, isBold: true),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // QR код - Гүйлгээний мэдээлэл агуулсан
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                children: [
                                  // Бодит QR код
                                  QrImageView(
                                    data: jsonEncode({
                                      'transactionId': transactionId,
                                      'serviceName': serviceName,
                                      'amount': amount,
                                      'fee': fee,
                                      'paymentMethod': paymentMethod,
                                      'date': currentDate,
                                      'time': currentTime,
                                      'status': 'success',
                                    }),
                                    version: QrVersions.auto,
                                    size: 160.0,
                                    backgroundColor: Colors.white,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Гүйлгээний QR код',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),

                    // Share Receipt товч
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: () {
                            // TODO: Receipt хуваалцах
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF4A9B8E), width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Share Receipt',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4A9B8E),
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
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor, bool showCopy = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black,
              ),
            ),
            if (showCopy) ...[
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Хуулагдлaa'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                child: Icon(
                  Icons.copy,
                  size: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ],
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
