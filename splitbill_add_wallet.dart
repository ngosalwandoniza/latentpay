import 'package:flutter/material.dart';
import '../main.dart' show MyApp;
import 'splitbill_check.dart';

class SplitBillAddWalletScreen extends StatefulWidget {
  final String potName;
  final String totalAmount;

  const SplitBillAddWalletScreen({
    super.key,
    required this.potName,
    required this.totalAmount,
  });

  @override
  State<SplitBillAddWalletScreen> createState() =>
      _SplitBillAddWalletScreenState();
}

class _SplitBillAddWalletScreenState extends State<SplitBillAddWalletScreen> {
  final TextEditingController _walletIdController = TextEditingController();
  final TextEditingController _shareAmountController = TextEditingController();

  @override
  void dispose() {
    _walletIdController.dispose();
    _shareAmountController.dispose();
    super.dispose();
  }

  void _addParticipant() {
    final walletId = _walletIdController.text.trim();
    final shareAmount = _shareAmountController.text.trim();

    if (walletId.isEmpty || shareAmount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
        ),
      );
      return;
    }

    // In a real app, you would save this to a state management solution
    // For now, just show success and navigate back
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Participant added successfully'),
      ),
    );

    // Navigate to Check SplitPot to see the added participant
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SplitBillCheckScreen(
          potName: widget.potName,
          totalAmount: widget.totalAmount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: MyApp.navy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Add Person',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: MyApp.navy,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Wallet ID Field
              _buildInputField(
                label: 'Wallet ID',
                controller: _walletIdController,
                hintText: 'Enter recipient wallet ID',
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 24),
              // Share Amount Field
              _buildInputField(
                label: 'Share Amount',
                controller: _shareAmountController,
                hintText: 'Amount this participant will pay',
                keyboardType: TextInputType.number,
              ),
              const Spacer(),
              // Add Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyApp.azureBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _addParticipant,
                  child: const Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required TextInputType keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: MyApp.navy,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFEEEEEE),
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hintText,
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }
}











