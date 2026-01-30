import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../main.dart' show MyApp;

class QrInformationScreen extends StatefulWidget {
  final String amount;

  const QrInformationScreen({
    super.key,
    required this.amount,
  });

  @override
  State<QrInformationScreen> createState() => _QrInformationScreenState();
}

class _QrInformationScreenState extends State<QrInformationScreen> {
  @override
  void initState() {
    super.initState();
    // Hide status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    // Restore status bar when leaving screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Share Icon
                  IconButton(
                    icon: const Icon(Icons.share_outlined),
                    color: MyApp.azureBlue,
                    iconSize: 24,
                    onPressed: () {
                      // Share functionality
                    },
                  ),
                  // Close Icon
                  IconButton(
                    icon: const Icon(Icons.close),
                    color: MyApp.azureBlue,
                    iconSize: 24,
                    onPressed: () {
                      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
            // Main Content
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // QR Code Container
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: _buildQRCode(),
                        ),
                        const SizedBox(height: 40),
                        // Title Text
                        const Text(
                          'Scan and pay',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        // Subtitle Text
                        const Text(
                          'Simply scan QR code with your phone to open the payment link',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        // Go Home Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
                              Navigator.of(context).popUntil((route) => route.isFirst);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MyApp.azureBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: const Text(
                              'Go home',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _generateQRData() {
    // Generate QR code data with wallet ID and amount
    // Format: "impiy://request?walletId=LWA1234&amount=12.50"
    final walletId = 'LWA1234'; // This could be dynamic in the future
    final amount = widget.amount.replaceAll('ZMW ', '').trim();
    return 'impiy://request?walletId=$walletId&amount=$amount';
  }

  Widget _buildQRCode() {
    final qrData = _generateQRData();
    
    return Container(
      width: 250,
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: QrImageView(
        data: qrData,
        version: QrVersions.auto,
        size: 218,
        backgroundColor: Colors.white,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
      ),
    );
  }
}
