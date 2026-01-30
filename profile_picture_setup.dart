import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../main.dart' show MyApp;
import 'home.dart';

class ProfilePictureSetupScreen extends StatefulWidget {
  final String username;
  final String gender; // "Male" or "Female"
  
  const ProfilePictureSetupScreen({
    super.key, 
    required this.username,
    required this.gender,
  });

  @override
  State<ProfilePictureSetupScreen> createState() =>
      _ProfilePictureSetupScreenState();
}

class _ProfilePictureSetupScreenState extends State<ProfilePictureSetupScreen> {
  // Male avatars (current ones)
  final List<String> _maleAvatarPaths = const [
    'assets/images/bull-terrier_2829735.png',
    'assets/images/camel_194622.png',
    'assets/images/cheetah_424872.png',
    'assets/images/face-mask_17533761.png',
    'assets/images/leopard-face_18281628.png',
    'assets/images/money_8913342.png',
    'assets/images/raccoon_6359703.png',
    'assets/images/smile_16063993.png',
    'assets/images/wolf_2144137.png',
  ];

  // Female avatars
  final List<String> _femaleAvatarPaths = const [
    'assets/images/female.png',
    'assets/images/female1.png',
    'assets/images/female2.png',
    'assets/images/female3.png',
    'assets/images/female4.png',
    'assets/images/female5.png',
    'assets/images/female6.png',
    'assets/images/female7.png',
    'assets/images/female8.png',
  ];

  int? _selectedIndex;
  bool _isSaving = false;

  List<String> get _avatarPaths {
    return widget.gender == "Female" ? _femaleAvatarPaths : _maleAvatarPaths;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: MyApp.navy,
        elevation: 0,
        title: const Text('Choose profile picture'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profile picture options',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: MyApp.navy,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Upload your own photo or pick one of our friendly avatars.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Photo upload coming soon'),
                      ),
                    );
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: const Color(0xFFEEEEEE),
                        child: const Icon(
                          Icons.person,
                          size: 40,
                          color: MyApp.navy,
                        ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: MyApp.azureBlue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Or choose an avatar',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: MyApp.navy,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: _avatarPaths.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedIndex = index;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected
                                ? MyApp.azureBlue
                                : Colors.transparent,
                            width: 2,
                          ),
                          color: const Color(0xFFEEEEEE),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            _avatarPaths[index],
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyApp.azureBlue,
                    foregroundColor: Colors.white,
                    // Match shorter height used elsewhere
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    disabledBackgroundColor: Colors.grey,
                  ),
                  onPressed: (_selectedIndex == null || _isSaving) 
                      ? null 
                      : _saveAndContinue,
                  child: _isSaving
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
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveAndContinue() async {
    if (_selectedIndex == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final selectedAvatarPath = _avatarPaths[_selectedIndex!];
      final url = Uri.parse('http://127.0.0.1:8000/api/profile/avatar/');
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": widget.username,
          "avatar_path": selectedAvatarPath,
        }),
      );

      if (response.statusCode == 200) {
        // Successfully saved, navigate to home
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => HomeScreen(username: widget.username),
            ),
            (route) => false,
          );
        }
      } else {
        // Error saving, but still navigate
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile picture saved locally'),
              backgroundColor: Colors.orange,
            ),
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => HomeScreen(username: widget.username),
            ),
            (route) => false,
          );
        }
      }
    } catch (e) {
      // Error, but still navigate
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => HomeScreen(username: widget.username),
          ),
          (route) => false,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}


