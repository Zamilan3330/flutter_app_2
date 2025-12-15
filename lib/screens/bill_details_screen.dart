import 'package:flutter/material.dart';

// Төлбөрийн дэлгэрэнгүй хуудас
class BillDetailsScreen extends StatefulWidget {
  final String serviceName;
  final String date;
  final String amount;
  final Color iconColor;
  final String iconText;
  final int? billTimestamp; // Optional - only exists for pending bills

  const BillDetailsScreen({
    super.key,
    required this.serviceName,
    required this.date,
    required this.amount,
    required this.iconColor,
    required this.iconText,
    this.billTimestamp,
  });

  @override
  State<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends State<BillDetailsScreen> {
  String _selectedPaymentMethod = 'Дебит карт';

  @override
  Widget build(BuildContext context) {
    // Үнийн дүнг салгаж авах (₮ тэмдэгийг хасаад)
    final double baseAmount = double.parse(widget.amount.replaceAll('\$ ', '').replaceAll('₮ ', '').replaceAll('₮', '').replaceAll(',', '').trim());
    final double fee = 1.99;
    final double total = baseAmount + fee;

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
                    'Bill Details',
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Үйлчилгээний мэдээлэл
                            Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: widget.iconColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: widget.iconText.isNotEmpty
                                        ? Text(
                                            widget.iconText,
                                            style: TextStyle(
                                              color: widget.iconColor,
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          )
                                        : Icon(Icons.payment, color: widget.iconColor, size: 28),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.serviceName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.date,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            const SizedBox(height: 32),

                            // Үнийн дэлгэрэнгүй
                            _buildPriceRow('Үнэ', '₮ ${baseAmount.toStringAsFixed(2)}'),
                            const SizedBox(height: 16),
                            _buildPriceRow('Хураамж', '₮ ${fee.toStringAsFixed(2)}'),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            _buildPriceRow(
                              'Нийт',
                              '₮ ${total.toStringAsFixed(2)}',
                              isBold: true,
                            ),

                            const SizedBox(height: 32),

                            // Төлбөрийн хэрэгсэл сонгох
                            const Text(
                              'Төлбөрийн хэрэгсэлээ сонго',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Дебит карт
                            _buildPaymentOption(
                              icon: Icons.credit_card,
                              iconColor: const Color(0xFF4A9B8E),
                              title: 'Дебит карт',
                              isSelected: _selectedPaymentMethod == 'Дебит карт',
                              onTap: () {
                                setState(() {
                                  _selectedPaymentMethod = 'Дебит карт';
                                });
                              },
                            ),

                            const SizedBox(height: 16),

                            // Paypal
                            _buildPaymentOption(
                              icon: Icons.payment,
                              iconColor: Colors.blue,
                              title: 'Paypal',
                              isSelected: _selectedPaymentMethod == 'Paypal',
                              onTap: () {
                                setState(() {
                                  _selectedPaymentMethod = 'Paypal';
                                });
                              },
                            ),

                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),

                    // Төлөх товч
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '/bill_payment',
                              arguments: {
                                'serviceName': widget.serviceName,
                                'amount': '\$ ${total.toStringAsFixed(2)}',
                                'baseAmount': '\$ ${baseAmount.toStringAsFixed(2)}',
                                'fee': '\$ ${fee.toStringAsFixed(2)}',
                                'paymentMethod': _selectedPaymentMethod,
                                'iconColor': widget.iconColor,
                                'iconText': widget.iconText,
                                'billTimestamp': widget.billTimestamp, // Pass timestamp to payment screen
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A9B8E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Төлөх',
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
      bottomNavigationBar: _buildBottomNavBar(),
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

  Widget _buildPaymentOption({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? iconColor.withValues(alpha: 0.1) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? iconColor : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 16,
                ),
              ),
          ],
        ),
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
