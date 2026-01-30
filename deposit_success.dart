import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../main.dart' show MyApp;
import 'home.dart';
import 'deposit.dart';

class DepositSuccessScreen extends StatefulWidget {
  final String username;
  final String amount;
  final String referenceNumber;
  final String status;
  final String? transactionId;
  final String phoneNumber;
  final String provider;

  const DepositSuccessScreen({
    super.key,
    required this.username,
    required this.amount,
    required this.referenceNumber,
    required this.status,
    this.transactionId,
    required this.phoneNumber,
    required this.provider,
  });

  @override
  State<DepositSuccessScreen> createState() => _DepositSuccessScreenState();
}

class _DepositSuccessScreenState extends State<DepositSuccessScreen> {
  String? _profileAvatarPath;
  String _userDisplayName = '';
  bool _isLoadingProfile = true;
  String _currentStatus = '';
  bool _isCheckingStatus = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.status;
    _fetchUserProfile();
    
    // Auto-poll for status updates if status is pending or processing
    if (_currentStatus.toLowerCase() == 'pending' || _currentStatus.toLowerCase() == 'processing') {
      // Start polling after 3 seconds, then every 5 seconds
      Future.delayed(const Duration(seconds: 3), () {
        _startAutoPolling();
      });
    }
  }
  
  void _startAutoPolling() {
    // Poll every 5 seconds if still pending/processing
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && (_currentStatus.toLowerCase() == 'pending' || _currentStatus.toLowerCase() == 'processing')) {
        _checkStatus();
        _startAutoPolling(); // Continue polling
      }
    });
  }

  Future<void> _fetchUserProfile() async {
    try {
      final url = Uri.parse('http://127.0.0.1:8000/api/wallet/by-username/?username=${widget.username}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _profileAvatarPath = data['profile_avatar_path'];
          _userDisplayName = data['first_name'] ?? data['username'] ?? widget.username;
          _isLoadingProfile = false;
        });
      } else {
        setState(() {
          _userDisplayName = widget.username;
          _isLoadingProfile = false;
        });
      }
    } catch (e) {
      setState(() {
        _userDisplayName = widget.username;
        _isLoadingProfile = false;
      });
    }
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${now.day} ${months[now.month - 1]}, ${now.year}';
  }

  String _getProviderName() {
    switch (widget.provider.toLowerCase()) {
      case 'mtn':
        return 'MTN';
      case 'airtel':
        return 'Airtel';
      case 'zamtel':
        return 'Zamtel';
      default:
        return widget.provider.toUpperCase();
    }
  }

  Color _getStatusColor() {
    switch (_currentStatus.toLowerCase()) {
      case 'completed':
        return Colors.green; // Changed to green for success
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon() {
    switch (_currentStatus.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'pending':
        return Icons.pending;
      case 'failed':
        return Icons.error;
      default:
        return Icons.info;
    }
  }

  String _getStatusMessage() {
    switch (_currentStatus.toLowerCase()) {
      case 'completed':
        return 'Deposit Success!';
      case 'pending':
        return 'Awaiting Approval';
      case 'failed':
        return 'Deposit Failed';
      default:
        return 'Transaction ${_currentStatus.toUpperCase()}';
    }
  }

  Future<void> _checkStatus() async {
    if (!mounted) return;
    
    setState(() {
      _isCheckingStatus = true;
    });

    try {
      final url = Uri.parse('http://127.0.0.1:8000/api/wallet/deposit/check-status/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': widget.username,
          'reference_number': widget.referenceNumber,
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final deposit = data['deposit'] ?? {};
        final newStatus = deposit['status'] ?? _currentStatus;
        
        if (mounted) {
          setState(() {
            _currentStatus = newStatus;
            _isCheckingStatus = false;
          });

          // Show snackbar with status update
          final statusColor = _getStatusColor();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                newStatus.toLowerCase() == 'completed'
                    ? '✅ Deposit Successful!'
                    : 'Status: ${newStatus.toUpperCase()}',
              ),
              backgroundColor: statusColor,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          setState(() {
            _isCheckingStatus = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to check status. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCheckingStatus = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error checking status. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildActionButton() {
    final status = _currentStatus.toLowerCase();
    
    if (status == 'pending') {
      // Show Check Status and Cancel buttons for pending transactions
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: _isCheckingStatus ? null : _checkStatus,
              child: _isCheckingStatus
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Check Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange,
                side: const BorderSide(color: Colors.orange),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                // Go back to home (canceling the pending transaction)
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => HomeScreen(username: widget.username),
                  ),
                );
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
    } else if (status == 'failed') {
      // Show Try Again button for failed transactions
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          onPressed: () {
            // Go back to deposit screen to try again
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => DepositScreen(username: widget.username),
              ),
            );
          },
          child: const Text(
            'Try Again',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    } else {
      // Show Back to Home for completed or other statuses
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green, // Changed to green for success
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => HomeScreen(username: widget.username),
              ),
            );
          },
          child: const Text(
            'Back to Home',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: MyApp.navy),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => HomeScreen(username: widget.username),
              ),
            );
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Status Icon (changes based on status)
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getStatusIcon(),
                    size: 50,
                    color: _getStatusColor(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // User Profile Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: const Color(0xFFEEEEEE),
                      child: _profileAvatarPath != null && _profileAvatarPath!.isNotEmpty
                          ? ClipOval(
                              child: Image.asset(
                                _profileAvatarPath!,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.person,
                                    size: 25,
                                    color: MyApp.navy,
                                  );
                                },
                              ),
                            )
                          : const Icon(
                              Icons.person,
                              size: 25,
                              color: MyApp.navy,
                            ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _userDisplayName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: MyApp.navy,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.username,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Status Message (changes based on status)
                Text(
                  _getStatusMessage(),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _getStatusColor(),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Phone Number / Provider Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: MyApp.azureBlue.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.phone,
                          color: MyApp.azureBlue,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getProviderName(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: MyApp.navy,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.phoneNumber,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Transaction Detail Label
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Transaction Detail',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: MyApp.navy,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Transaction Details
                _DetailRow(
                  label: 'Date',
                  value: _getFormattedDate(),
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'Reference Number',
                  value: widget.referenceNumber,
                ),
                if (widget.transactionId != null && widget.transactionId!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _DetailRow(
                    label: 'Transaction ID',
                    value: widget.transactionId!,
                  ),
                ],
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'Amount',
                  value: 'ZMW ${widget.amount}',
                  isAmount: true,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'Status',
                  value: _currentStatus.toUpperCase(),
                  statusColor: _getStatusColor(),
                ),
                const SizedBox(height: 24),
                
                // Action Button (changes based on status)
                _buildActionButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isAmount;
  final Color? statusColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isAmount = false,
    this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: isAmount ? 16 : 14,
              fontWeight: isAmount ? FontWeight.w700 : FontWeight.w600,
              color: statusColor ?? (isAmount ? MyApp.azureBlue : MyApp.navy),
            ),
          ),
        ),
      ],
    );
  }
}

