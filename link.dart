import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../main.dart' show MyApp;

class LinkScreen extends StatefulWidget {
  final String username;
  
  const LinkScreen({super.key, required this.username});

  @override
  State<LinkScreen> createState() => _LinkScreenState();
}

class _LinkScreenState extends State<LinkScreen> {
  String? _selectedNetwork;
  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  bool _isOtpScreen = false;
  bool _isLoading = false;
  bool _isRemovalMode = false;
  String? _phoneToRemove;
  bool _isLoadingPhones = false;
  
  // Linked phone numbers from backend
  List<Map<String, String>> _linkedPhones = [];

  @override
  void initState() {
    super.initState();
    _fetchLinkedPhones();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _otpFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchLinkedPhones() async {
    setState(() {
      _isLoadingPhones = true;
    });

    try {
      final url = Uri.parse('http://127.0.0.1:8000/api/linkage/list/?username=${widget.username}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final linkedPhonesList = data['linked_phones'] as List?;
        
        setState(() {
          _linkedPhones = (linkedPhonesList ?? []).map<Map<String, String>>((item) {
            // Remove +260 prefix for display
            String phone = item['phone_number'] ?? '';
            if (phone.startsWith('+260')) {
              phone = '0' + phone.substring(4);
            }
            return {
              'phone': phone,
              'network': item['provider'] ?? 'airtel',
            };
          }).toList();
          _isLoadingPhones = false;
        });
      } else {
        setState(() {
          _isLoadingPhones = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingPhones = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading linked phones: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getNetworkIconPath(String network) {
    switch (network.toLowerCase()) {
      case 'airtel':
        return 'assets/images/iconss/airtel.png';
      case 'mtn':
        return 'assets/images/iconss/mtn.jpg';
      case 'zamtel':
        return 'assets/images/iconss/zamtel.jpeg';
      default:
        return 'assets/images/iconss/airtel.png';
    }
  }

  String _getNetworkName(String network) {
    switch (network.toLowerCase()) {
      case 'airtel':
        return 'Airtel';
      case 'mtn':
        return 'MTN';
      case 'zamtel':
        return 'Zamtel';
      default:
        return 'Airtel';
    }
  }

  Future<void> _onContinuePressed() async {
    if (_selectedNetwork == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a network'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a phone number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Format phone number (remove spaces, ensure it starts with 0)
      String phoneNumber = _phoneController.text.trim().replaceAll(' ', '');
      if (!phoneNumber.startsWith('0')) {
        phoneNumber = '0$phoneNumber';
      }

      final url = Uri.parse('http://127.0.0.1:8000/api/linkage/send-otp/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': widget.username,
          'phone_number': phoneNumber,
          'provider': _selectedNetwork,
        }),
      );

      setState(() {
        _isLoading = false;
      });

      if (response.statusCode == 200) {
        // Navigate to OTP screen for linking
        setState(() {
          _isOtpScreen = true;
          _isRemovalMode = false;
          _phoneToRemove = null;
        });
        // Auto-focus first OTP field
        Future.delayed(const Duration(milliseconds: 100), () {
          _otpFocusNodes[0].requestFocus();
        });
      } else {
        final errorData = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorData['error'] ?? 'Failed to send OTP'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _onRemovePhonePressed(String phone, String network) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Format phone number (add +260 prefix)
      String phoneNumber = phone;
      if (!phoneNumber.startsWith('+260')) {
        if (phoneNumber.startsWith('0')) {
          phoneNumber = '+260' + phoneNumber.substring(1);
        } else {
          phoneNumber = '+260' + phoneNumber;
        }
      }

      // First, send OTP for removal (code is empty)
      final url = Uri.parse('http://127.0.0.1:8000/api/linkage/remove/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': widget.username,
          'phone_number': phoneNumber,
          'code': '', // Empty code triggers OTP sending
        }),
      );

      setState(() {
        _isLoading = false;
      });

      if (response.statusCode == 200) {
        // Navigate to OTP screen for removal
        setState(() {
          _isOtpScreen = true;
          _isRemovalMode = true;
          _phoneToRemove = phoneNumber;
        });
        // Auto-focus first OTP field
        Future.delayed(const Duration(milliseconds: 100), () {
          _otpFocusNodes[0].requestFocus();
        });
      } else {
        final errorData = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorData['error'] ?? 'Failed to send removal OTP'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _onConfirmOtp() async {
    String otpCode = _otpControllers.map((controller) => controller.text).join();
    
    if (otpCode.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the complete 6-digit OTP'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String phoneNumber;
      if (_isRemovalMode && _phoneToRemove != null) {
        phoneNumber = _phoneToRemove!;
      } else {
        // Format phone number for linking
        String phone = _phoneController.text.trim().replaceAll(' ', '');
        if (!phone.startsWith('+260')) {
          if (phone.startsWith('0')) {
            phoneNumber = '+260' + phone.substring(1);
          } else {
            phoneNumber = '+260' + phone;
          }
        } else {
          phoneNumber = phone;
        }
      }

      String url;
      if (_isRemovalMode) {
        url = 'http://127.0.0.1:8000/api/linkage/remove/';
      } else {
        url = 'http://127.0.0.1:8000/api/linkage/verify-otp/';
      }

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': widget.username,
          'phone_number': phoneNumber,
          'code': otpCode,
        }),
      );

      setState(() {
        _isLoading = false;
      });

      if (response.statusCode == 200) {
        // Clear OTP fields
        for (var controller in _otpControllers) {
          controller.clear();
        }

        if (_isRemovalMode) {
          // Refresh linked phones list
          await _fetchLinkedPhones();
          
          setState(() {
            _isOtpScreen = false;
            _isRemovalMode = false;
            _phoneToRemove = null;
          });

          // Show success message
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Success!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: MyApp.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Phone number removed successfully',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close dialog
                    },
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        color: MyApp.azureBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        } else {
          // Refresh linked phones list
          await _fetchLinkedPhones();
          
          // Show success message
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Success!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: MyApp.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Phone number linked successfully',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close dialog
                      Navigator.of(context).pop(); // Go back to home
                    },
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        color: MyApp.azureBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        }
      } else {
        final errorData = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorData['error'] ?? 'Invalid OTP. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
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
          icon: Icon(_isOtpScreen ? Icons.arrow_back : Icons.arrow_back),
          onPressed: () {
            if (_isOtpScreen) {
              setState(() {
                _isOtpScreen = false;
                _isRemovalMode = false;
                _phoneToRemove = null;
                // Clear OTP fields
                for (var controller in _otpControllers) {
                  controller.clear();
                }
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Text(
          _isOtpScreen 
              ? (_isRemovalMode ? 'Verify OTP to Remove' : 'Verify OTP')
              : 'Link Phone Number',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: MyApp.navy,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isOtpScreen ? _buildOtpScreen() : _buildLinkScreen(),
      ),
    );
  }

  Widget _buildLinkScreen() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Linked Phone Numbers Section
                const Text(
                  'Linked Phone Numbers',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: MyApp.navy,
                  ),
                ),
                const SizedBox(height: 12),
                if (_isLoadingPhones)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(
                        color: MyApp.azureBlue,
                      ),
                    ),
                  )
                else if (_linkedPhones.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'No linked phone numbers',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  )
                else
                  ..._linkedPhones.map((phoneData) => _buildLinkedPhoneCard(phoneData)),
                const SizedBox(height: 32),
                
                // Network Selection
                const Text(
                  'Select Network',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: MyApp.navy,
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _PaymentMethodIcon(
                        imagePath: 'assets/images/iconss/airtel.png',
                        label: 'Airtel',
                        isSelected: _selectedNetwork == 'airtel',
                        onTap: () {
                          setState(() {
                            _selectedNetwork = 'airtel';
                          });
                        },
                      ),
                      _PaymentMethodIcon(
                        imagePath: 'assets/images/iconss/mtn.jpg',
                        label: 'MTN',
                        isSelected: _selectedNetwork == 'mtn',
                        onTap: () {
                          setState(() {
                            _selectedNetwork = 'mtn';
                          });
                        },
                      ),
                      _PaymentMethodIcon(
                        imagePath: 'assets/images/iconss/zamtel.jpeg',
                        label: 'Zamtel',
                        isSelected: _selectedNetwork == 'zamtel',
                        onTap: () {
                          setState(() {
                            _selectedNetwork = 'zamtel';
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Phone Number Input
                const Text(
                  'Phone Number',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MyApp.navy,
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
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: 'Enter phone number',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 16),
                      prefixText: '+260 ',
                      prefixStyle: TextStyle(
                        color: MyApp.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Continue Button fixed at bottom
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
              ),
              onPressed: _isLoading ? null : _onContinuePressed,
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
                      'Continue',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLinkedPhoneCard(Map<String, String> phoneData) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: phoneData['network'] == 'zamtel'
                  ? Border.all(
                      color: Colors.grey.shade300,
                      width: 1,
                    )
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                _getNetworkIconPath(phoneData['network']!),
                width: 40,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 40,
                    height: 40,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.phone, size: 20, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getNetworkName(phoneData['network']!),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: MyApp.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  phoneData['phone']!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 20,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
              size: 22,
            ),
            onPressed: () => _onRemovePhonePressed(phoneData['phone']!, phoneData['network']!),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpScreen() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  _isRemovalMode
                      ? 'Enter the 6-digit code we sent to confirm removal of this phone number.'
                      : 'Enter the 6-digit code we sent to verify your phone number.',
                  style: const TextStyle(
                    color: MyApp.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'One-time password (OTP)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: MyApp.navy,
                  ),
                ),
                const SizedBox(height: 16),
                _buildOtpFields(),
                const SizedBox(height: 16),
                const Text(
                  'Didn\'t get a code? Check your SMS.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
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
              ),
              onPressed: _isLoading ? null : _onConfirmOtp,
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
                      'Confirm',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpFields() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        6,
        (index) => Flexible(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < 5 ? 4.0 : 0.0,
            ),
            child: SizedBox(
              width: 44,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEEEE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _otpControllers[index],
                  focusNode: _otpFocusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  onChanged: (value) {
                    if (value.length == 1 && index < _otpControllers.length - 1) {
                      FocusScope.of(context).nextFocus();
                    } else if (value.isEmpty && index > 0) {
                      FocusScope.of(context).previousFocus();
                    }
                  },
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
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

