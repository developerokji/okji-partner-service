import 'package:flutter/material.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:okji_partner_service/Design/HomeDesign/homeDesign.dart';
import 'package:okji_partner_service/Design/ProfileDesign/profileDesign.dart';
import 'package:okji_partner_service/Design/TransactionDesign/transactionDesign.dart';
import 'package:okji_partner_service/Constant/api.dart';
import 'package:okji_partner_service/Screens/Home/home.dart';
import 'package:okji_partner_service/Screens/Profile/profile.dart';
import 'package:upgrader/upgrader.dart';

class BottomNavBar extends StatefulWidget {
  int selectedIndex = 0;

  BottomNavBar({super.key, required this.selectedIndex});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0;
  bool _isOnline = false;
  bool _isLoading = true;

  void _toggleAvailability() async {
    print("--- _toggleAvailability TAP REGISTERED ---");
    if (_isLoading) {
      print("Button is currently loading. Ignoring tap.");
      return;
    }
    setState(() {
      _isLoading = true;
    });

    bool targetStatus = !_isOnline;
    print("Attempting to change status to: $targetStatus");
    var response = await PartnerApi().updateAvailability(
      isAvailable: targetStatus,
    );

    if (response != null && response['success'] == true) {
      setState(() {
        if (response['data'] != null &&
            response['data']['isAvailable'] != null) {
          var isAvailable = response['data']['isAvailable'];
          if (isAvailable is bool) {
            _isOnline = isAvailable;
          } else if (isAvailable is int) {
            _isOnline = isAvailable == 1;
          } else {
            _isOnline = targetStatus;
          }
        } else {
          _isOnline = targetStatus;
        }
      });
    } else {
      print("Failed to update availability: ${response?['message']}");
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Widget> get _widgetOptions => <Widget>[
    Home(isOnline: _isOnline),
    TransactionDesign(),
    Profile(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
    _fetchAvailability();
  }

  void _fetchAvailability() async {
    var response = await PartnerApi().getAvailability();
    if (response != null &&
        response['success'] == true &&
        response['data'] != null) {
      if (mounted) {
        setState(() {
          var isAvailable = response['data']['isAvailable'];
          if (isAvailable is bool) {
            _isOnline = isAvailable;
          } else if (isAvailable is int) {
            _isOnline = isAvailable == 1;
          } else {
            _isOnline = false;
          }
        });
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Responsive values
    final iconSize = screenWidth * 0.07; // Adjust as needed
    final fontSize = screenHeight * 0.016;
    return UpgradeAlert(
      upgrader: Upgrader(durationUntilAlertAgain: const Duration(seconds: 0)),
      dialogStyle: UpgradeDialogStyle.material,
      showIgnore: false,
      showLater: false,
      showReleaseNotes: true,
      child: Scaffold(
        extendBodyBehindAppBar: false,
        extendBody: false,
        backgroundColor: Colors.white,
        body: Center(child: _widgetOptions.elementAt(_selectedIndex)),
        bottomNavigationBar: SafeArea(
          child: Container(
            height: 90,
            color: Colors.transparent,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                // White Background Bar
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 0,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left Button
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _onItemTapped(0),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              margin: const EdgeInsets.only(
                                left: 10,
                                top: 10,
                                bottom: 10,
                                right: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedIndex == 0
                                    ? iconColour.withOpacity(0.08)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.home_filled,
                                    color: _selectedIndex == 0
                                        ? iconColour
                                        : Colors.grey,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Home',
                                    style: TextStyle(
                                      color: _selectedIndex == 0
                                          ? iconColour
                                          : Colors.grey,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Center Spacer
                        const SizedBox(width: 80),

                        // Right Button
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _onItemTapped(2),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              margin: const EdgeInsets.only(
                                left: 10,
                                top: 10,
                                bottom: 10,
                                right: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedIndex == 2
                                    ? iconColour.withOpacity(0.08)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.account_circle,
                                    color: _selectedIndex == 2
                                        ? iconColour
                                        : Colors.grey,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Profile',
                                    style: TextStyle(
                                      color: _selectedIndex == 2
                                          ? iconColour
                                          : Colors.grey,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Center Floating Button
                Positioned(
                  top: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggleAvailability,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isOnline
                                ? iconColour
                                : Colors.grey.shade400,
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(
                                color: (_isOnline ? iconColour : Colors.grey)
                                    .withOpacity(0.3),
                                blurRadius: 10,
                                spreadRadius: 2,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: _isLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : const Icon(
                                  Icons.power_settings_new,
                                  color: Colors.white,
                                  size: 32,
                                ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isOnline ? 'ONLINE' : 'OFFLINE',
                          style: TextStyle(
                            color: _isOnline
                                ? iconColour
                                : Colors.grey.shade500,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
