import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../main.dart' show MyApp;
import 'deposit.dart';
import 'withdrawal.dart';
import 'send.dart';
import 'request.dart';
import 'chain_pay_intro.dart';
import 'splitbill_intro.dart';
import 'event_pool_intro.dart';
import 'my_qr.dart';
import 'link.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  
  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _walletId = '';
  String _username = '';
  String _balance = '0.00';
  String? _profileAvatarPath;
  bool _isLoading = true;
  int _selectedIndex = 2; // Home is in the middle (index 2)

  @override
  void initState() {
    super.initState();
    _username = widget.username;
    _fetchWalletData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh balance when returning to this screen
    _fetchWalletData();
  }

  Future<void> _fetchWalletData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final url = Uri.parse('http://127.0.0.1:8000/api/wallet/by-username/?username=${widget.username}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _walletId = data['wallet_id'] ?? '';
          _username = data['username'] ?? data['first_name'] ?? widget.username;
          _balance = data['balance']?.toString() ?? '0.00';
          _profileAvatarPath = data['profile_avatar_path'];
          _isLoading = false;
        });
      } else {
        // If wallet not found, show error but keep loading state false
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to load wallet data'),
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
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: MyApp.azureBlue,
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGreetingRow(),
                    const SizedBox(height: 24),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEEEEE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Wallet ID: $_walletId',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: MyApp.navy,
                            fontFamily: 'Courier New',
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildBalanceCard(context),
                    const SizedBox(height: 32),
                    _buildQuickActions(),
                    const SizedBox(height: 16),
                    _buildMyQrButton(context),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildGreetingRow() {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFFEEEEEE),
          child: _profileAvatarPath != null && _profileAvatarPath!.isNotEmpty
              ? ClipOval(
                  child: Image.asset(
                    _profileAvatarPath!,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.person,
                        color: MyApp.navy,
                      );
                    },
                  ),
                )
              : const Icon(
                  Icons.person,
                  color: MyApp.navy,
                ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $_username',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: MyApp.navy,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Welcome aboard',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.grey,
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.menu,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Available Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'ZMW ${_formatBalance(_balance)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'You saved money K955.00',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _WalletAction(
                    iconPath: 'assets/images/send-symbol-svgrepo-com.svg',
                    label: 'Send',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SendScreen(),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _WalletAction(
                    iconPath: 'assets/images/deposit-svgrepo-com.svg',
                    label: 'Deposit',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => DepositScreen(username: widget.username),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _WalletAction(
                    iconPath: 'assets/images/money-withdrawal-svgrepo-com.svg',
                    label: 'Withdrawal',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => WithdrawalScreen(username: widget.username),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _WalletAction(
                    iconPath: 'assets/images/money-recive-svgrepo-com.svg',
                    label: 'Request',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const RequestScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final quickActions = [
      _QuickActionData(
        label: 'Chain Pay',
        assetPath:
            'assets/images/chain-links-symbol-with-plus-signs-in-a-circle-svgrepo-com.svg',
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const ChainPayIntroScreen(),
            ),
          );
        },
      ),
      _QuickActionData(
        label: 'Split Bill',
        assetPath: 'assets/images/friends-circle-svgrepo-com.svg',
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const SplitBillIntroScreen(),
            ),
          );
        },
      ),
      _QuickActionData(
        label: 'Saving',
        assetPath: 'assets/images/savings-svgrepo-com.svg',
        onTap: () => _showQuickActionMenu('Saving'),
      ),
      _QuickActionData(
        label: 'Escrow',
        assetPath: 'assets/images/safe-box-svgrepo-com.svg',
        onTap: () => _showQuickActionMenu('Escrow'),
      ),
      _QuickActionData(
        label: 'Event Pool',
        assetPath: 'assets/images/event-svgrepo-com.svg',
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const EventPoolIntroScreen(),
            ),
          );
        },
      ),
      _QuickActionData(
        label: 'Merchant',
        iconData: Icons.storefront_outlined,
        onTap: () => _showQuickActionMenu('Merchantss'),
      ),
      _QuickActionData(
        label: 'Pulse mode',
        iconData: Icons.monitor_heart_outlined,
        onTap: () => _showQuickActionMenu('Pulse mode'),
      ),
      _QuickActionData(
        label: 'More',
        iconData: Icons.more_horiz,
        onTap: () => _showQuickActionMenu('More'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick actions',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: MyApp.navy,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.78,
          children: quickActions
              .map(
                (action) => _QuickAction(
                  data: action,
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildMyQrButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MyQrScreen(walletId: _walletId),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: MyApp.azureBlue,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.qr_code_rounded,
              color: Colors.white,
              size: 22,
            ),
            SizedBox(width: 10),
            Text(
              'My QR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                iconPath: 'assets/images/link-alt-1-svgrepo-com.svg',
                index: 0,
                label: 'Link',
              ),
              _buildNavItem(
                iconPath: 'assets/images/list-svgrepo-com.svg',
                index: 1,
                label: 'Friends',
              ),
              _buildNavItem(
                iconPath: 'assets/images/home-smile-svgrepo-com.svg',
                index: 2,
                label: 'Home',
              ),
              _buildNavItem(
                iconPath: 'assets/images/history-svgrepo-com.svg',
                index: 3,
                label: 'History',
              ),
              _buildNavItem(
                iconPath: 'assets/images/profile-round-1342-svgrepo-com.svg',
                index: 4,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String iconPath,
    required int index,
    required String label,
  }) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 0) {
          // Link button - navigate to link screen
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => LinkScreen(username: _username),
            ),
          );
        } else {
          setState(() {
            _selectedIndex = index;
          });
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            iconPath,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(
              isSelected ? MyApp.azureBlue : Colors.grey,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? MyApp.azureBlue : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
  void _showQuickActionMenu(String label) {
    final menuItems = [
      _MenuAction(
        label: 'Online Payment',
        icon: Icons.tap_and_play_outlined,
      ),
      _MenuAction(
        label: 'Reward & Gift',
        icon: Icons.card_giftcard_outlined,
      ),
      _MenuAction(
        label: 'Round Robin',
        icon: Icons.groups_2_outlined,
      ),
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '$label actions',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: MyApp.navy,
                ),
              ),
              const SizedBox(height: 8),
              ...menuItems.map(
                (item) => ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.icon,
                      color: MyApp.navy,
                    ),
                  ),
                  title: Text(
                    item.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: MyApp.navy,
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatBalance(String balance) {
    try {
      final amount = double.parse(balance);
      final formatted = amount.toStringAsFixed(2);
      final parts = formatted.split('.');
      final integerPart = parts[0];
      final decimalPart = parts.length > 1 ? parts[1] : '00';
      
      // Add commas to integer part
      final regex = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
      final formattedInteger = integerPart.replaceAllMapped(
        regex,
        (Match m) => '${m[1]},',
      );
      
      return '$formattedInteger.$decimalPart';
    } catch (e) {
      return '0.00';
    }
  }
}

class _QuickAction extends StatelessWidget {
  final _QuickActionData data;

  const _QuickAction({required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: data.assetPath != null
                  ? SvgPicture.asset(
                      data.assetPath!,
                      width: 24,
                      height: 24,
                      colorFilter: const ColorFilter.mode(
                        MyApp.navy,
                        BlendMode.srcIn,
                      ),
                    )
                  : Icon(
                      data.iconData,
                      color: MyApp.navy,
                    ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: MyApp.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionData {
  final String label;
  final String? assetPath;
  final IconData? iconData;
  final VoidCallback onTap;

  const _QuickActionData({
    required this.label,
    required this.onTap,
    this.assetPath,
    this.iconData,
  });
}

class _MenuAction {
  final String label;
  final IconData icon;

  const _MenuAction({
    required this.label,
    required this.icon,
  });
}

class _WalletAction extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback? onTap;

  const _WalletAction({
    required this.iconPath,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F5F5),
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset(
            iconPath,
            width: 14,
            height: 14,
            colorFilter: const ColorFilter.mode(
              Colors.grey,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Center(child: content),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Center(child: content),
    );
  }
}

