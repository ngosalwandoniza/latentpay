import 'package:flutter/material.dart';
import '../main.dart' show MyApp;
import 'event_pool_members.dart';

class EventPoolAddWalletScreen extends StatefulWidget {
  final String eventName;
  final String totalCost;

  const EventPoolAddWalletScreen({
    super.key,
    required this.eventName,
    required this.totalCost,
  });

  @override
  State<EventPoolAddWalletScreen> createState() =>
      _EventPoolAddWalletScreenState();
}

class _EventPoolAddWalletScreenState extends State<EventPoolAddWalletScreen> {
  final TextEditingController _walletIdController = TextEditingController();

  @override
  void dispose() {
    _walletIdController.dispose();
    super.dispose();
  }

  void _addParticipant() {
    final walletId = _walletIdController.text.trim();

    if (walletId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a wallet ID'),
        ),
      );
      return;
    }

    // In a real app, you would save this to a state management solution
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Participant added successfully'),
      ),
    );

    // Navigate to Pool Members to see the added participant
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => EventPoolMembersScreen(
          eventName: widget.eventName,
          totalCost: widget.totalCost,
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
          'Add Participant',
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
                hintText: 'Enter participant wallet ID',
                keyboardType: TextInputType.text,
              ),
              const Spacer(),
              // Add Participant Button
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
                    'Add Participant',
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











