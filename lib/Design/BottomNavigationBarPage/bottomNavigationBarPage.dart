import 'package:flutter/material.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';
import 'package:okji_partner_service/Design/HomeDesign/homeDesign.dart';
import 'package:okji_partner_service/Design/ProfileDesign/profileDesign.dart';
import 'package:okji_partner_service/Design/TransactionDesign/transactionDesign.dart';
import 'package:upgrader/upgrader.dart';

class BottomNavigationBarPage extends StatefulWidget {
  int selectedIndex = 0;

  BottomNavigationBarPage({super.key, required this.selectedIndex});

  @override
  State<BottomNavigationBarPage> createState() =>
      _BottomNavigationBarPageState();
}

class _BottomNavigationBarPageState extends State<BottomNavigationBarPage> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    HomeDesign(),
    TransactionDesign(),
    ProfileDesign(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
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
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: lightGreyBorderColor,
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.1),
                // Adjust opacity as needed
                blurRadius: 2,
                offset: const Offset(0, -3), // Shadow from top
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(),
            clipBehavior: Clip.hardEdge,
            child: Theme(
              data: Theme.of(context).copyWith(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              child: BottomNavigationBar(
                backgroundColor: whiteText,
                items: <BottomNavigationBarItem>[
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 6,
                      ),
                      child: Image.asset(
                        _selectedIndex == 0
                            ? 'Images/selectedHome.png'
                            : 'Images/home.png',
                        height: iconSize,
                        width: iconSize,
                        color: _selectedIndex == 0 ? iconColour : Colors.grey,
                      ),
                    ),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 6,
                      ),
                      child: Image.asset(
                        _selectedIndex == 1
                            ? 'Images/transaction.png'
                            : 'Images/transaction.png',
                        height: iconSize,
                        width: iconSize,
                        color: _selectedIndex == 1 ? iconColour : Colors.grey,
                      ),
                    ),
                    label: 'Transaction',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 6,
                      ),
                      child: Image.asset(
                        _selectedIndex == 2
                            ? 'Images/selectedProfile.png'
                            : 'Images/profile.png',
                        height: iconSize,
                        width: iconSize,
                        color: _selectedIndex == 2 ? iconColour : Colors.grey,
                      ),
                    ),
                    label: 'Profile',
                  ),
                ],
                type: BottomNavigationBarType.fixed,
                currentIndex: _selectedIndex,
                selectedItemColor: iconColour,
                unselectedItemColor: Colors.grey,
                selectedLabelStyle: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13 / Constant.getTextScale(context),
                  color: iconColour,
                ),
                unselectedLabelStyle: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13 / Constant.getTextScale(context),
                  color: Colors.grey,
                ),
                onTap: _onItemTapped,
                elevation: 5,
                showSelectedLabels: true,
                showUnselectedLabels: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
