import 'package:flutter/material.dart';
import '../main.dart' show MyApp;

class ChainPayMyChainScreen extends StatelessWidget {
  const ChainPayMyChainScreen({super.key});

  // In a real app, this would come from a state management solution
  // For now, we'll use an empty list to show the empty state
  final List<Map<String, dynamic>> _chainMembers = const [];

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
          'My Chain',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: MyApp.navy,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _chainMembers.isEmpty
            ? _buildEmptyState()
            : _buildChainMembersList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.link_off,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 24),
            const Text(
              'No chain mates added',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: MyApp.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChainMembersList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemCount: _chainMembers.length,
      itemBuilder: (context, index) {
        final member = _chainMembers[index];
        return _buildChainMemberCard(
          displayName: member['displayName'] ?? 'Unknown',
          walletId: member['walletId'] ?? '',
          amount: member['amount'] ?? '0',
        );
      },
    );
  }

  Widget _buildChainMemberCard({
    required String displayName,
    required String walletId,
    required String amount,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 30,
            backgroundColor: MyApp.azureBlue.withOpacity(0.1),
            child: Icon(
              Icons.person,
              color: MyApp.azureBlue,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          // Member Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: MyApp.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Wallet ID: $walletId',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontFamily: 'Courier New',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Receives: K$amount per payout',
                  style: TextStyle(
                    fontSize: 14,
                    color: MyApp.azureBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}











