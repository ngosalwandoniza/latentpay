import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import '../main.dart' show MyApp;
import 'profile_picture_setup.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  // For now we only implement Step 1 UI.
  // Later steps can be added here and controlled with a step index.

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());

  final RegExp _emailRegex =
      RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$", caseSensitive: false);
  final RegExp _usernameRegex =
      RegExp(r"^[a-zA-Z0-9._-]{3,20}$"); // simple, user-friendly rule
  bool _isResendingOtp = false;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  bool _useEmail = false;
  int _currentStep = 1;
  String? _selectedGender;
  late final ConfettiController _confettiController;
  String? _deviceName;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _dobController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    _confettiController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
    _getDeviceName();
  }

  Future<void> _getDeviceName() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        setState(() {
          _deviceName = "${androidInfo.manufacturer} ${androidInfo.model}";
        });
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        setState(() {
          _deviceName = "${iosInfo.name} (${iosInfo.model})";
        });
      } else {
        setState(() {
          _deviceName = "Unknown Device";
        });
      }
    } catch (e) {
      setState(() {
        _deviceName = "Unknown Device";
      });
    }
  }

  Future<bool> registerStep1() async {
    // Frontend validation first
    if (_usernameController.text.trim().isEmpty) {
      _showError("Please add a username to continue.");
      return false;
    }
    if (!_usernameRegex.hasMatch(_usernameController.text.trim())) {
      _showError(
          "Username needs 3–20 characters (letters, numbers, . _ -).");
      return false;
    }
    if (_useEmail) {
      if (_emailController.text.trim().isEmpty) {
        _showError("Please enter your email address.");
        return false;
      }
      if (!_emailRegex.hasMatch(_emailController.text.trim())) {
        _showError("That email looks incorrect. Try again.");
        return false;
      }
    } else {
      final phoneLocal = _phoneController.text.trim().replaceAll(" ", "");
      if (phoneLocal.isEmpty) {
        _showError("Please enter your mobile number.");
        return false;
      }
      if (phoneLocal.length < 9 || phoneLocal.length > 12) {
        _showError("Use a valid Zambian number (9–12 digits).");
        return false;
      }
    }

    String url = "http://127.0.0.1:8000/api/register/step1/";

    Map<String, dynamic> data = {
      "username": _usernameController.text.trim(),
    };
    if (_useEmail) {
      data["email"] = _emailController.text.trim();
    } else {
      // Always send the full international format expected by the backend.
      final phoneLocal = _phoneController.text.trim().replaceAll(" ", "");
      data["phone"] = "+260$phoneLocal";
    }

    try {
      var response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        return true; //success
      } else {
        print(response.body);
        return false; // backend error
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  Future<bool> registerStep2() async {
    // Validate DOB and gender before calling backend
    if (_dobController.text.trim().isEmpty) {
      _showError("Add your date of birth so we can verify age.");
      return false;
    }
    if (_selectedGender == null) {
      _showError("Please choose a gender option.");
      return false;
    }

    String url = "http://127.0.0.1:8000/api/register/step2/";
    
    // Convert date from "DD / MM / YYYY" to "YYYY-MM-DD" format
    String dobStr = _dobController.text.trim();
    String dobFormatted = "";
    if (dobStr.isNotEmpty) {
      // Remove spaces and convert "25/12/2000" to "2000-12-25"
      List<String> parts = dobStr.replaceAll(" ", "").split("/");
      if (parts.length == 3) {
        dobFormatted = "${parts[2]}-${parts[1]}-${parts[0]}"; // YYYY-MM-DD
      }
    }
    
    // Convert gender: "Male" -> "M", "Female" -> "F"
    String genderValue = "";
    if (_selectedGender == "Male") {
      genderValue = "M";
    } else if (_selectedGender == "Female") {
      genderValue = "F";
    }
    
    Map<String, dynamic> data = {
      "username": _usernameController.text.trim(),
      "dob": dobFormatted,
      "gender": genderValue,
    };
    
    try {
      var response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 200) {
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  Future<bool> registerStep3() async {
    // Require first/last name
    if (_firstNameController.text.trim().isEmpty ||
        _lastNameController.text.trim().isEmpty) {
      _showError("Please add your first and last name.");
      return false;
    }

    String url = "http://127.0.0.1:8000/api/register/step3/";
    
    Map<String, dynamic> data = {
      "username": _usernameController.text.trim(),
      "first_name": _firstNameController.text.trim(),
      "last_name": _lastNameController.text.trim(),
    };
    
    try {
      var response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 200) {
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  Future<bool> registerPassword() async {
    String url = "http://127.0.0.1:8000/api/register/password/";
    
    // Check if passwords match
    if (_passwordController.text != _confirmPasswordController.text) {
      return false; // Passwords don't match
    }
    if (!_isStrongPassword(_passwordController.text)) {
      _showError(
          "Password needs 8+ chars with upper, lower, number, and symbol.");
      return false;
    }
    
    Map<String, dynamic> data = {
      "username": _usernameController.text.trim(),
      "password": _passwordController.text,
      "device_name": _deviceName ?? "Unknown Device",
    };
    
    try {
      var response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 200) {
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  Future<bool> sendOtp() async {
    String url = "http://127.0.0.1:8000/api/register/send-otp/";
    
    Map<String, dynamic> data = {
      "username": _usernameController.text.trim(),
      // Ensure backend knows where to send the OTP.
      "method": _useEmail ? "email" : "phone",
    };
    
    try {
      var response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 200) {
        _startResendCooldown();
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  Future<bool> verifyOtp() async {
    // Combine all 6 OTP digits into one string
    String otpCode = _otpControllers.map((controller) => controller.text).join();
    if (otpCode.length != 6) {
      _showError("Please enter all 6 OTP digits.");
      return false;
    }

    String url = "http://127.0.0.1:8000/api/register/verify-otp/";
    
    Map<String, dynamic> data = {
      "username": _usernameController.text.trim(),
      "code": otpCode,
    };
    
    try {
      var response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 200) {
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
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
          onPressed: () {
            if (_currentStep > 1) {
              setState(() {
                _currentStep -= 1;
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: const Text('Create account'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_currentStep == 1) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _useEmail = !_useEmail;
                          });
                        },
                        child: Text(
                          _useEmail
                              ? 'Use mobile number instead'
                              : 'Use email instead',
                          style: const TextStyle(
                            color: MyApp.azureBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (!_useEmail) ...[
                      _buildInputField(
                        label: 'Mobile number (Zambia)',
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: const BoxDecoration(
                                color: Colors.transparent,
                              ),
                              child: const Text(
                                '+260',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: MyApp.navy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  hintText: '0974086084',
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      _buildInputField(
                        label: 'Email address',
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'you@example.com',
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildInputField(
                      label: 'Username',
                      child: TextField(
                        controller: _usernameController,
                        decoration: const InputDecoration(
                          hintText: 'Choose a unique name',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This is what friends will see when you send money.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ] else if (_currentStep == 2) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Just a few more details so we can keep your Impiy account safe.',
                      style: TextStyle(
                        color: MyApp.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      label: 'Date of birth',
                      child: TextField(
                        controller: _dobController,
                        readOnly: true,
                        onTap: _pickBirthDate,
                        decoration: const InputDecoration(
                          hintText: 'DD / MM / YYYY',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                          suffixIcon: Icon(
                            Icons.calendar_today,
                            size: 18,
                            color: MyApp.navy,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      label: 'Gender',
                      child: Row(
                        children: [
                          _buildGenderOption(
                            label: 'Female',
                            icon: Icons.female,
                            accentColor: Colors.pinkAccent,
                          ),
                          const SizedBox(width: 12),
                          _buildGenderOption(
                            label: 'Male',
                            icon: Icons.male,
                            accentColor: MyApp.azureBlue,
                          ),
                        ],
                      ),
                    ),
                  ] else if (_currentStep == 3) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Tell us who you are so friends can easily find you.',
                      style: TextStyle(
                        color: MyApp.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      label: 'First name',
                      child: TextField(
                        controller: _firstNameController,
                        decoration: const InputDecoration(
                          hintText: 'Enter your first name',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      label: 'Last name',
                      child: TextField(
                        controller: _lastNameController,
                        decoration: const InputDecoration(
                          hintText: 'Enter your last name',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ] else if (_currentStep == 4) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Secure your Impiy account with a strong password.',
                      style: TextStyle(
                        color: MyApp.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      label: 'Password',
                      child: TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Create a password',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInputField(
                      label: 'Confirm password',
                      child: TextField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Re-enter your password',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ] else if (_currentStep == 5) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Enter the 6-digit code we sent to verify your account.',
                      style: TextStyle(
                        color: MyApp.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'One-time password (OTP)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: MyApp.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildOtpFields(context),
                    const SizedBox(height: 8),
                    const Text(
                      'Didn\'t get a code? Check your SMS or email.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        _resendSeconds > 0
                            ? 'Resend available in $_resendSeconds s'
                            : 'Didn\'t get it?',
                        style: TextStyle(
                          color: _resendSeconds > 0 ? Colors.grey : MyApp.navy,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton(
                        onPressed:
                            (_resendSeconds > 0 || _isResendingOtp) ? null : _handleResendOtp,
                        child: _isResendingOtp
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(MyApp.azureBlue),
                                ),
                              )
                            : Text(
                                'Resend OTP',
                                style: TextStyle(
                                  color: (_resendSeconds > 0)
                                      ? Colors.grey
                                      : MyApp.azureBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ],
                  ),
                  ] else ...[
                    const Spacer(),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Welcome aboard, ${_firstNameController.text.isNotEmpty ? _firstNameController.text : 'Impiy user'}!',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: MyApp.navy,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Your Impiy account is ready. Start exploring fast, friendly payments with total confidence.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Tap "Finish" to head to your Impiy home.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_currentStep <= 5) const Spacer(),
                  Row(
                    children: [
                      if (_currentStep > 1 && _currentStep < 6)
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: const BorderSide(color: MyApp.azureBlue),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _currentStep =
                                    _currentStep > 1 ? _currentStep - 1 : 1;
                              });
                            },
                            child: const Text(
                              'Previous',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: MyApp.azureBlue,
                              ),
                            ),
                          ),
                        ),
                      if (_currentStep > 1 && _currentStep < 6) const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MyApp.azureBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () async {
                            bool ok = false;
                            
                            if (_currentStep == 1) {
                              ok = await registerStep1();
                            } else if (_currentStep == 2) {
                              ok = await registerStep2();
                            } else if (_currentStep == 3) {
                              ok = await registerStep3();
                            } else if (_currentStep == 4) {
                              // Check if passwords match before sending
                              if (_passwordController.text != _confirmPasswordController.text) {
                                _showError("Passwords don’t match. Please re-enter.");
                                return;
                              }
                              ok = await registerPassword();
                            } else if (_currentStep == 5) {
                              // Verify OTP
                              ok = await verifyOtp();
                            }
                            
                            if (!ok && _currentStep <= 5) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Registration failed",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            
                            if (_currentStep < 6) {
                              setState(() {
                                _currentStep += 1;
                              });
                              
                              // Auto-send OTP when entering step 5
                              if (_currentStep == 5) {
                                bool otpSent = await sendOtp();
                                if (!otpSent) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Failed to send OTP. Please try again.",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  // Go back to previous step if OTP send fails
                                  setState(() {
                                    _currentStep -= 1;
                                  });
                                  return;
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        _useEmail
                                            ? "OTP sent to your email"
                                            : "OTP sent to your phone",
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              }
                              
                              if (_currentStep == 6) {
                                _confettiController.play();
                              }
                            } else {
                              _confettiController.stop();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProfilePictureSetupScreen(
                                        username: _usernameController.text.trim(),
                                        gender: _selectedGender ?? "Male",
                                      ),
                                ),
                              );
                            }
                          },
                          child: Text(
                            _currentStep < 5
                                ? 'Next'
                                : _currentStep == 5
                                    ? 'Confirm'
                                    : 'Finish',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_currentStep == 6)
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  emissionFrequency: 0.05,
                  numberOfParticles: 20,
                  maxBlastForce: 20,
                  minBlastForce: 5,
                  gravity: 0.3,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() {
      _resendSeconds = 30;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() {
          _resendSeconds = 0;
        });
      } else {
        setState(() {
          _resendSeconds -= 1;
        });
      }
    });
  }

  Future<void> _handleResendOtp() async {
    if (_resendSeconds > 0 || _isResendingOtp) return;
    setState(() {
      _isResendingOtp = true;
    });
    final ok = await sendOtp();
    setState(() {
      _isResendingOtp = false;
    });
    if (!ok) {
      _showError("Could not resend OTP. Please try again.");
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: const Text(
            "OTP resent. Check your inbox.",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }
  }

  Widget _buildInputField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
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
          child: child,
        ),
      ],
    );
  }

  Widget _buildOtpFields(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        6,
        (index) => SizedBox(
          width: 44,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _otpControllers[index],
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
    );
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    // Minimum age: 5 years
    final latest = DateTime(now.year - 5, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: latest,
      firstDate: DateTime(1900),
      lastDate: latest,
    );

    if (picked != null) {
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      final year = picked.year.toString();
      setState(() {
        _dobController.text = '$day / $month / $year';
      });
    }
  }

  Widget _buildGenderOption({
    required String label,
    required IconData icon,
    required Color accentColor,
  }) {
    final bool isSelected = _selectedGender == label;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            _selectedGender = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? accentColor.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? accentColor : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? accentColor : MyApp.navy,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? accentColor : MyApp.navy,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isStrongPassword(String value) {
    // 8+ chars, at least one upper, lower, digit, symbol
    final RegExp pass = RegExp(
        r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#\$%^&*()_+\-=\[\]{};:"\\|,.<>\/?]).{8,}$');
    return pass.hasMatch(value);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24), // lower, centered
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}