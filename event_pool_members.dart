import 'package:flutter/material.dart';
import '../main.dart' show MyApp;
import 'event_pool_contribution.dart';

class EventPoolMembersScreen extends StatefulWidget {
  final String eventName;
  final String totalCost;

  const EventPoolMembersScreen({
    super.key,
    required this.eventName,
    required this.totalCost,
  });

  @override
  State<EventPoolMembersScreen> createState() => _EventPoolMembersScreenState();
}

class _EventPoolMembersScreenState extends State<EventPoolMembersScreen> {
  bool _isEqualShare = true;
  // In a real app, this would come from a state management solution
  final List<Map<String, dynamic>> _participants = [];

  void _requestContributions() {
    if (_participants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one participant'),
        ),
      );
      return;
    }

    // In a real app, this would send requests to all participants
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Contribution requests sent to all participants'),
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
          'Pool Members',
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
              const SizedBox(height: 16),
              // Event Info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: MyApp.azureBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.eventName.isNotEmpty
                          ? widget.eventName
                          : 'Unnamed Event',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: MyApp.navy,
                      ),
                    ),
                    if (widget.totalCost.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Total Cost: K${widget.totalCost}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Equal / Custom Share Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Contribution Type',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: MyApp.navy,
                    ),
                  ),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: GestureDetector(
                            onTap: () => setState(() => _isEqualShare = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _isEqualShare
                                    ? MyApp.azureBlue
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: MyApp.azureBlue,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Equal Share',
                                style: TextStyle(
                                  color: _isEqualShare
                                      ? Colors.white
                                      : MyApp.azureBlue,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: GestureDetector(
                            onTap: () => setState(() => _isEqualShare = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: !_isEqualShare
                                    ? MyApp.azureBlue
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: MyApp.azureBlue,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Custom Share',
                                style: TextStyle(
                                  color: !_isEqualShare
                                      ? Colors.white
                                      : MyApp.azureBlue,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Participants List
              const Text(
                'Participants',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: MyApp.navy,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _participants.isEmpty
                    ? _buildEmptyState()
                    : _buildParticipantsList(),
              ),
              const SizedBox(height: 16),
              // Request Contributions Button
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
                  onPressed: _requestContributions,
                  child: const Text(
                    'Request Contributions',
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 24),
          const Text(
            'No participants added yet.',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: MyApp.navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsList() {
    return ListView.builder(
      itemCount: _participants.length,
      itemBuilder: (context, index) {
        final participant = _participants[index];
        return _buildParticipantCard(
          displayName: participant['displayName'] ?? participant['walletId'] ?? 'Unknown',
          walletId: participant['walletId'] ?? '',
          status: participant['status'] ?? 'Not Contributed',
        );
      },
    );
  }

  Widget _buildParticipantCard({
    required String displayName,
    required String walletId,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 24,
            backgroundColor: MyApp.azureBlue.withOpacity(0.1),
            child: Icon(
              Icons.person,
              color: MyApp.azureBlue,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Participant Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: MyApp.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  walletId.isNotEmpty ? 'Wallet ID: $walletId' : '',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    fontFamily: 'Courier New',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Status: $status',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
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

