import 'package:flutter/material.dart';
import '../main.dart' show MyApp;
import 'chain_pay_my_chain.dart';

class ChainPayAddWalletScreen extends StatefulWidget {
  const ChainPayAddWalletScreen({super.key});

  @override
  State<ChainPayAddWalletScreen> createState() =>
      _ChainPayAddWalletScreenState();
}

class _ChainPayAddWalletScreenState extends State<ChainPayAddWalletScreen> {
  final TextEditingController _walletIdController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  @override
  void dispose() {
    _walletIdController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _addMember() {
    final walletId = _walletIdController.text.trim();
    final amount = _amountController.text.trim();

    if (walletId.isEmpty || amount.isEmpty) {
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
        content: Text('Chain member added successfully'),
      ),
    );

    // Navigate to My Chain to see the added member
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const ChainPayMyChainScreen(),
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
          'Add Chain Member',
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
              // Amount Field
              _buildInputField(
                label: 'Amount',
                controller: _amountController,
                hintText: 'Enter amount per payout',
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
                  onPressed: _addMember,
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











