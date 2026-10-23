import 'dart:ui';

Color blackText = HexColor("000000");
Color whiteText = HexColor("FFFFFF");
Color navyBlueDarkText = HexColor("0F172A");

Color yellowContainer = HexColor("FFD900");
Color primaryYellowContainer = HexColor("FFC31F");
Color screenContainer = HexColor("F8F8F5");
Color iconColour = HexColor("D94B58");
Color textGrey = HexColor('7B8794');
Color borderGrey = HexColor('E1E1E2');
Color appNeutralGrey800TextColor = HexColor('323F4B');
Color appNeutralGrey400TextColor = HexColor('7B8794');
Color appBlackTextColor = HexColor('23334A');
Color appOrangeTextColor = HexColor('FF8D28');
Color redText = HexColor("FF5F57");
Color appGrey700TextColor = HexColor('777777');
Color appGreyDark700TextColor = HexColor('303030');
Color buttonColors = HexColor("1C274C");
Color buttonColorGrey = HexColor("001A2C");

Color appWhiteContainer = HexColor('FFFFFF');
Color appDarKPinkContainer = HexColor('490025');
Color appLightPinkContainer = HexColor('AA0561');
Color appLightGreyContainer = HexColor('F7F8F9');
Color appDarkGreenContainer = HexColor('095A54');
Color appLightGreenContainer = HexColor('EAFFED');
Color appExtraLightGreenContainer = HexColor('EBFFFE');
Color appLightEnglishPinkContainer = HexColor('ffb6c1');

Color greyText = HexColor("7B8794");

Color appPrimaryButtonColor = HexColor('EFB86F');

Color appGreyBorderColor = HexColor('E5E5E5');
Color appGreenBorderColor = HexColor('4F5756');

Color crimsonRed = HexColor("C40C3C");
Color softPinkBg = HexColor("FFF0F3");
Color lightPinkBorder = HexColor("FFD6DD");
Color softPinkContainer = HexColor("FFF5F7");
Color coralCaption = HexColor("D94B58");
Color homeGradientBg = HexColor("FFFAFB");
Color shimmerBaseColor = HexColor("FFE6EB");

final Color appRedColor = const Color(0xFFD94B58);

Color lightGreyBorderColor = HexColor("E2E8F0");

class HexColor extends Color {
  static int _getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    return int.parse(hexColor, radix: 16);
  }

  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));
}

