import 'package:flutter/material.dart';
import '../main.dart' show MyApp;

class WalletIdTransferScreen extends StatefulWidget {
  const WalletIdTransferScreen({super.key});

  @override
  State<WalletIdTransferScreen> createState() => _WalletIdTransferScreenState();
}

class _WalletIdTransferScreenState extends State<WalletIdTransferScreen> {
  String _walletId = '';
  String _amount = '0';
  String? _selectedPreset;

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
          'Send Money',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: MyApp.navy,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16),
            // Wallet ID Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter the recipient\'s Wallet ID to send money',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: MyApp.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _walletId = value.toUpperCase();
                        });
                      },
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Courier New',
                        letterSpacing: 1.2,
                        color: MyApp.navy,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Enter Wallet ID',
                        hintStyle: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Courier New',
                          letterSpacing: 1.2,
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      textCapitalization: TextCapitalization.characters,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Amount Display
            Text(
              'ZMW $_amount',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: MyApp.navy,
              ),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 20),
            // Numeric Keypad
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 10),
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
            // Send Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
                  onPressed: () {
                    // Send logic will be added here
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    'Send',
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

