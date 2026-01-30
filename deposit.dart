import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import '../main.dart' show MyApp;
import 'deposit_success.dart';

class DepositScreen extends StatefulWidget {
  final String username;
  
  const DepositScreen({super.key, required this.username});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  String _amount = '0';
  String? _selectedPreset;
  String? _selectedPaymentMethod;
  String? _selectedPhoneNumber;
  List<Map<String, String>> _linkedPhones = [];
  bool _isLoading = false;
  bool _isLoadingPhones = false;

  @override
  void initState() {
    super.initState();
  }

  void _onNumberPressed(String number) {
    setState(() {
      _selectedPreset = null;
      
      // Remove any formatting
      String cleanAmount = _amount.replaceAll('ZMW ', '').replaceAll(' ', '');
      
      // If it's 0.00 or 0, start fresh
      if (cleanAmount == '0.00' || cleanAmount == '0') {
        cleanAmount = number;
      } else {
        // Check if we already have 2 decimal places
        if (cleanAmount.contains('.')) {
          final parts = cleanAmount.split('.');
          if (parts.length == 2 && parts[1].length >= 2) {
            // Already has 2 decimal places, don't add more
            return;
          }
        }
        cleanAmount += number;
      }
      
      // Store the amount without forcing .00 format
      _amount = cleanAmount;
    });
  }

  void _onDotPressed() {
    setState(() {
      _selectedPreset = null;
      String cleanAmount = _amount.replaceAll('ZMW ', '').replaceAll(' ', '');
      
      if (!cleanAmount.contains('.')) {
        if (cleanAmount == '0' || cleanAmount == '0.00' || cleanAmount.isEmpty) {
          _amount = '0.';
        } else {
          _amount = '$cleanAmount.';
        }
      }
    });
  }

  void _onDeletePressed() {
    setState(() {
      _selectedPreset = null;
      String cleanAmount = _amount.replaceAll('ZMW ', '').replaceAll(' ', '');
      
      if (cleanAmount.length > 1) {
        cleanAmount = cleanAmount.substring(0, cleanAmount.length - 1);
        // If we deleted the last character, reset to 0
        if (cleanAmount.isEmpty || cleanAmount == '.') {
          _amount = '0';
        } else {
          _amount = cleanAmount;
        }
      } else {
        _amount = '0';
      }
    });
  }

  void _onPresetPressed(String preset) {
    setState(() {
      _selectedPreset = preset;
      String cleanAmount = preset.replaceAll('K', '').replaceAll(',', '');
      _amount = cleanAmount;
    });
  }

  void _onPaymentMethodSelected(String provider) {
    setState(() {
      _selectedPaymentMethod = provider;
      _selectedPhoneNumber = null; // Reset selected phone when provider changes
      _linkedPhones = []; // Clear previous phones
    });
    _fetchLinkedPhones(provider);
  }

  Future<void> _fetchLinkedPhones(String provider) async {
    setState(() {
      _isLoadingPhones = true;
    });

    try {
      final url = Uri.parse(
        'http://127.0.0.1:8000/api/wallet/deposit/linked-phones/?username=${widget.username}&provider=$provider'
      );
      final response = await http.post(url);

      setState(() {
        _isLoadingPhones = false;
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> phones = data['linked_phones'] ?? [];
        
        setState(() {
          _linkedPhones = phones.map((phone) => {
            'phone_number': phone['phone_number'] as String,
            'provider': phone['provider'] as String,
          }).toList().cast<Map<String, String>>();
        });

        // Auto-select if only one phone
        if (_linkedPhones.length == 1) {
          setState(() {
            _selectedPhoneNumber = _linkedPhones[0]['phone_number'];
          });
        } else if (_linkedPhones.isEmpty) {
          // Show error if no phones found
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No linked phone numbers found for this network. Please link a phone first.'),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 3),
              ),
            );
          }
        } else {
          // Show selection dialog if multiple phones
          _showPhoneSelectionDialog();
        }
      } else {
        final errorData = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorData['error'] ?? 'Failed to fetch linked phones'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoadingPhones = false;
      });
      if (mounted) {
        String errorMessage;
        if (e is SocketException || e.toString().contains('Failed host lookup') || e.toString().contains('Network is unreachable')) {
          errorMessage = 'No internet connection. Please check your network.';
        } else if (e is TimeoutException || e.toString().contains('timeout')) {
          errorMessage = 'Request timed out. Please try again.';
        } else if (e.toString().contains('Connection refused') || e.toString().contains('Connection reset')) {
          errorMessage = 'Unable to connect to server. Please try again later.';
        } else {
          errorMessage = 'Failed to load phone numbers. Please try again.';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.wifi_off, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _showPhoneSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Phone Number'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _linkedPhones.length,
              itemBuilder: (context, index) {
                final phone = _linkedPhones[index];
                return ListTile(
                  title: Text(phone['phone_number'] ?? ''),
                  subtitle: Text(phone['provider']?.toUpperCase() ?? ''),
                  onTap: () {
                    setState(() {
                      _selectedPhoneNumber = phone['phone_number'];
                    });
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  bool _validateInputs() {
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a payment network'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    if (_selectedPhoneNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a phone number'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    String cleanAmount = _amount.replaceAll('ZMW ', '').replaceAll(' ', '');
    double? amount = double.tryParse(cleanAmount);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    if (amount < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimum deposit amount is 10 ZMW'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    if (amount > 10000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum deposit amount is 10,000 ZMW'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }

  Future<void> _initiateDeposit() async {
    if (!_validateInputs()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String cleanAmount = _amount.replaceAll('ZMW ', '').replaceAll(' ', '');
      
      // Generate idempotency key (using timestamp + random)
      final idempotencyKey = 'dep_${DateTime.now().millisecondsSinceEpoch}_${widget.username}';

      final url = Uri.parse('http://127.0.0.1:8000/api/wallet/deposit/initiate/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': widget.username,
          'phone_number': _selectedPhoneNumber,
          'provider': _selectedPaymentMethod,
          'amount': cleanAmount,
          'idempotency_key': idempotencyKey,
        }),
      );

      setState(() {
        _isLoading = false;
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final deposit = data['deposit'] ?? {};
        
        // Navigate to success screen
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => DepositSuccessScreen(
                username: widget.username,
                amount: deposit['amount']?.toString() ?? cleanAmount,
                referenceNumber: deposit['reference_number'] ?? 'N/A',
                status: deposit['status'] ?? 'pending',
                transactionId: deposit['transaction_id'],
                phoneNumber: _selectedPhoneNumber ?? '',
                provider: _selectedPaymentMethod ?? '',
              ),
            ),
          );
        }
      } else {
        final errorData = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorData['error'] ?? errorData['details'] ?? 'Failed to initiate deposit'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        String errorMessage;
        if (e is SocketException || e.toString().contains('Failed host lookup') || e.toString().contains('Network is unreachable')) {
          errorMessage = 'No internet connection. Please check your network and try again.';
        } else if (e is TimeoutException || e.toString().contains('timeout')) {
          errorMessage = 'Request timed out. Please check your connection and try again.';
        } else if (e.toString().contains('Connection refused') || e.toString().contains('Connection reset')) {
          errorMessage = 'Unable to connect to server. Please try again later.';
        } else {
          errorMessage = 'An error occurred. Please try again.';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.wifi_off, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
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
          'Deposit Money',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: MyApp.navy,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      // Payment Method Icons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _PaymentMethodIcon(
                              imagePath: 'assets/images/iconss/airtel.png',
                              label: 'Airtel',
                              isSelected: _selectedPaymentMethod == 'airtel',
                              onTap: () => _onPaymentMethodSelected('airtel'),
                            ),
                            _PaymentMethodIcon(
                              imagePath: 'assets/images/iconss/mtn.jpg',
                              label: 'MTN',
                              isSelected: _selectedPaymentMethod == 'mtn',
                              onTap: () => _onPaymentMethodSelected('mtn'),
                            ),
                            _PaymentMethodIcon(
                              imagePath: 'assets/images/iconss/zamtel.jpeg',
                              label: 'Zamtel',
                              isSelected: _selectedPaymentMethod == 'zamtel',
                              onTap: () => _onPaymentMethodSelected('zamtel'),
                            ),
                          ],
                        ),
                      ),
                      // Show loading indicator when fetching phones
                      if (_isLoadingPhones)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(),
                        ),
                      // Show selected phone number if available
                      if (_selectedPhoneNumber != null && !_isLoadingPhones)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: MyApp.azureBlue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.phone, size: 16, color: MyApp.azureBlue),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _selectedPhoneNumber!,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: MyApp.azureBlue,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      // Amount Display
                      Text(
                        'ZMW $_amount',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          color: MyApp.navy,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Preset Amount Buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: _PresetButton(
                                label: 'K50',
                                isSelected: _selectedPreset == 'K50',
                                onTap: () => _onPresetPressed('K50'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PresetButton(
                                label: 'K100',
                                isSelected: _selectedPreset == 'K100',
                                onTap: () => _onPresetPressed('K100'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PresetButton(
                                label: 'K200',
                                isSelected: _selectedPreset == 'K200',
                                onTap: () => _onPresetPressed('K200'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PresetButton(
                                label: 'K500',
                                isSelected: _selectedPreset == 'K500',
                                onTap: () => _onPresetPressed('K500'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Numeric Keypad
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _KeypadButton(
                                  label: '1',
                                  onTap: () => _onNumberPressed('1'),
                                ),
                                _KeypadButton(
                                  label: '2',
                                  onTap: () => _onNumberPressed('2'),
                                ),
                                _KeypadButton(
                                  label: '3',
                                  onTap: () => _onNumberPressed('3'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _KeypadButton(
                                  label: '4',
                                  onTap: () => _onNumberPressed('4'),
                                ),
                                _KeypadButton(
                                  label: '5',
                                  onTap: () => _onNumberPressed('5'),
                                ),
                                _KeypadButton(
                                  label: '6',
                                  onTap: () => _onNumberPressed('6'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _KeypadButton(
                                  label: '7',
                                  onTap: () => _onNumberPressed('7'),
                                ),
                                _KeypadButton(
                                  label: '8',
                                  onTap: () => _onNumberPressed('8'),
                                ),
                                _KeypadButton(
                                  label: '9',
                                  onTap: () => _onNumberPressed('9'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _KeypadButton(
                                  label: '.',
                                  onTap: _onDotPressed,
                                ),
                                _KeypadButton(
                                  label: '0',
                                  onTap: () => _onNumberPressed('0'),
                                ),
                                _KeypadButton(
                                  label: '⌫',
                                  onTap: _onDeletePressed,
                                  icon: Icons.backspace_outlined,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Deposit Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MyApp.azureBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              disabledBackgroundColor: Colors.grey,
                            ),
                            onPressed: _isLoading ? null : _initiateDeposit,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text(
                                    'Deposit',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PresetButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? MyApp.azureBlue : const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : MyApp.navy,
            ),
          ),
        ),
      ),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  const _KeypadButton({
    required this.label,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(27.5),
        child: Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: icon != null
                ? Icon(
                    icon,
                    size: 20,
                    color: MyApp.navy,
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: MyApp.navy,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodIcon extends StatelessWidget {
  final String imagePath;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodIcon({
    required this.imagePath,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: (label == 'Airtel' || label == 'MTN')
                      ? null
                      : Border.all(
                          color: isSelected ? MyApp.azureBlue : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    imagePath,
                    width: 50,
                    height: 50,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('Error loading image: $imagePath - $error');
                      return Container(
                        width: 50,
                        height: 50,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image, size: 24, color: Colors.grey),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? MyApp.azureBlue : MyApp.navy,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
