import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../main.dart' show MyApp;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 2; // Home is in the middle (index 2)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreetingRow(),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Wallet ID: LWA2345',
                    style: TextStyle(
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
              _buildQuickActions(),
              const SizedBox(height: 16),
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
        const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFFEEEEEE),
          child: Icon(
            Icons.person,
            color: MyApp.navy,
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, Ava',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: MyApp.navy,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'welcome back.',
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
          const Text(
            'K12,854.00',
            style: TextStyle(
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
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      _QuickActionData(
        label: 'Chain Pay',
        iconPath:
            'assets/images/chain-links-symbol-with-plus-signs-in-a-circle-svgrepo-com.svg',
        onTap: () {},
      ),
      _QuickActionData(
        label: 'Split Bill',
        iconPath: 'assets/images/friends-circle-svgrepo-com.svg',
        onTap: () {},
      ),
      _QuickActionData(
        label: 'Saving',
        iconPath: 'assets/images/savings-svgrepo-com.svg',
        onTap: () {},
      ),
      _QuickActionData(
        label: 'Escrow',
        iconPath: 'assets/images/safe-box-svgrepo-com.svg',
        onTap: () {},
      ),
      _QuickActionData(
        label: 'Event Pool',
        iconPath: 'assets/images/event-svgrepo-com.svg',
        onTap: () {},
      ),
      _QuickActionData(
        label: 'Merchantss',
        iconPath: 'assets/images/point-of-sale-pay-svgrepo-com.svg',
        onTap: () {},
      ),
      _QuickActionData(
        label: 'Pulse mode',
        iconPath: 'assets/images/wallet-money-coi-svgrepo-com.svg',
        onTap: () {},
      ),
      _QuickActionData(
        label: 'More',
        iconPath: 'assets/images/menu-2-svgrepo-com.svg',
        onTap: _showMoreQuickActions,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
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
          childAspectRatio: 0.75,
          children: actions
              .map(
                (action) => _QuickAction(
                  label: action.label,
                  iconPath: action.iconPath,
                  onTap: action.onTap,
                ),
              )
              .toList(),
        ),
      ],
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
        setState(() {
          _selectedIndex = index;
        });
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
            placeholderBuilder: (context) => const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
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

  void _showMoreQuickActions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final moreActions = [
          _QuickActionData(
            label: 'Clear Pay',
            iconPath:
                'assets/images/chain-links-symbol-with-plus-signs-in-a-circle-svgrepo-com.svg',
            onTap: () {},
          ),
          _QuickActionData(
            label: 'Online Pay',
            iconPath: 'assets/images/online-payment-svgrepo-com.svg',
            onTap: () {},
          ),
          _QuickActionData(
            label: 'Reward & Gift Pay',
            iconPath: 'assets/images/gift-alt-svgrepo-com.svg',
            onTap: () {},
          ),
        ];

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
              const SizedBox(height: 20),
              ...moreActions.map(
                (action) => ListTile(
                  leading: SvgPicture.asset(
                    action.iconPath,
                    width: 28,
                    height: 28,
                    colorFilter: const ColorFilter.mode(
                      MyApp.azureBlue,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: Text(
                    action.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: MyApp.navy,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    action.onTap();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.iconPath,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: SvgPicture.asset(
                iconPath,
                width: 22,
                height: 22,
                colorFilter: const ColorFilter.mode(
                  MyApp.navy,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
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
  final String iconPath;
  final VoidCallback onTap;

  _QuickActionData({
    required this.label,
    required this.iconPath,
    required this.onTap,
  });
}

