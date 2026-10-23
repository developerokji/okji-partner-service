import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';

class HomeDesign extends StatefulWidget {
  const HomeDesign({super.key});

  @override
  State<HomeDesign> createState() => _HomeDesignState();
}

class _HomeDesignState extends State<HomeDesign> {
  int selectedIndex = 0;
  bool isEnglish = true;

  List<Map<String, String>> leadsList = [
    {"name": "Rahul Sharma", "service": "Astrology", "time": "10 mins"},
    {"name": "Anjali Mehta", "service": "Tarot", "time": "15 mins"},
  ];

  List<Map<String, String>> acceptedList = [
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
    {"name": "Rohit Verma", "service": "Palm Reading", "time": "20 mins"},
  ];

  List<Map<String, String>> rejectedList = [
    {"name": "Priya Singh", "service": "Vastu", "time": "5 mins"},
    {"name": "Priya Singh", "service": "Vastu", "time": "5 mins"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteText,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: whiteText,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: AppBar(
            surfaceTintColor: whiteText,
            backgroundColor: whiteText,
            automaticallyImplyLeading: false,
            elevation: 0,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.asset('Images/profilePhoto.png', scale: 4),
                    SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manthan Sawant',
                          style: TextStyle(
                            color: blackText,
                            fontSize: 16 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Welcome',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 13 / Constant.getTextScale(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    color: borderGrey,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Image.asset('Images/Bell.png', scale: 4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            selectedLanguage(),
            const SizedBox(height: 20),
            toggleButton(),
            const SizedBox(height: 20),

            Expanded(
              child: selectedIndex == 0
                  ? pendingList()
                  : selectedIndex == 1
                  ? approvedList()
                  : acceptList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget selectedLanguage() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Selected Language : ${isEnglish ? "English" : "Hindi"}",
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),

          GestureDetector(
            onTap: () {
              setState(() {
                isEnglish = !isEnglish;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 52,
              height: 28,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: isEnglish ? Colors.red : Colors.grey.shade300,
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 300),
                alignment: isEnglish
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget toggleButton() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = 0;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        bottomLeft: Radius.circular(8),
                      ),
                      border: Border(
                        top: BorderSide(color: greyText),
                        left: BorderSide(color: greyText),
                        bottom: BorderSide(color: greyText),
                      ),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selectedIndex == 0
                            ? buttonColorGrey
                            : Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Pending",
                        style: GoogleFonts.inter(
                          color: selectedIndex == 0 ? Colors.white : greyText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = 1;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: greyText),
                        bottom: BorderSide(color: greyText),
                        // left: BorderSide(color: greyText),
                        // right: BorderSide(color: greyText),
                      ),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selectedIndex == 1
                            ? buttonColorGrey
                            : Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Accepted",
                        style: GoogleFonts.inter(
                          color: selectedIndex == 1 ? Colors.white : greyText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = 2;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                      border: Border(
                        top: BorderSide(color: greyText),
                        right: BorderSide(color: greyText),
                        bottom: BorderSide(color: greyText),
                      ),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selectedIndex == 2
                            ? buttonColorGrey
                            : Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Completed",
                        style: GoogleFonts.inter(
                          color: selectedIndex == 2 ? Colors.white : greyText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget pendingList() {
    return ListView.builder(
      itemCount: leadsList.length,
      itemBuilder: (context, index) {
        final lead = leadsList[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: whiteText,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: borderGrey,
                    child: Icon(Icons.person, color: Colors.grey),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        // data["name"]!,
                        'Manthan Sawant',
                        style: TextStyle(
                          fontSize: 15 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: blackText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        // "${data["service"]} • ${data["time"]}",
                        'Astrology • 10 mins',
                        style: TextStyle(
                          fontSize: 12 / Constant.getTextScale(context),
                          color: textGrey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text("Accept", style: TextStyle(color: whiteText)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text("Reject", style: TextStyle(color: blackText)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget approvedList() {
    return ListView.builder(
      itemCount: acceptedList.length,
      padding: const EdgeInsets.only(bottom: 20),
      itemBuilder: (context, index) {
        final lead = acceptedList[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          child: InkWell(
            onTap: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(builder: (context) => AcceptedOrder()),
              // );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: whiteText,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔹 Title Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        lead["title"] ?? "OKJI_ORDER_2",
                        style: TextStyle(
                          fontSize: 16 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: blackText,
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 🔹 Date + Time + Amount Row
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(width: 6),

                      Text(
                        lead["date"] ?? "02 Oct 2025",
                        style: TextStyle(
                          fontSize: 12 / Constant.getTextScale(context),
                          color: textGrey,
                        ),
                      ),

                      const SizedBox(width: 16),

                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(width: 6),

                      Text(
                        lead["time"] ?? "03:00 PM",
                        style: TextStyle(
                          fontSize: 12 / Constant.getTextScale(context),
                          color: textGrey,
                        ),
                      ),

                      const Spacer(),

                      Text(
                        "₹ ${lead["amount"] ?? "188.9"}",
                        style: TextStyle(
                          fontSize: 14 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: Colors.red.shade400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget acceptList() {
    return ListView.builder(
      itemCount: rejectedList.length,
      itemBuilder: (context, index) {
        final lead = rejectedList[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: InkWell(
            // onTap: () {
            //   Navigator.push(
            //     context,
            //     MaterialPageRoute(builder: (context) => CompletedOrder()),
            //   );
            // },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: whiteText,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔹 Title Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        lead["title"] ?? "OKJI_ORDER_23333",
                        style: TextStyle(
                          fontSize: 16 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: blackText,
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 🔹 Date + Time + Amount Row
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(width: 6),

                      Text(
                        lead["date"] ?? "02 Oct 2025",
                        style: TextStyle(
                          fontSize: 12 / Constant.getTextScale(context),
                          color: textGrey,
                        ),
                      ),

                      const SizedBox(width: 16),

                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(width: 6),

                      Text(
                        lead["time"] ?? "03:00 PM",
                        style: TextStyle(
                          fontSize: 12 / Constant.getTextScale(context),
                          color: textGrey,
                        ),
                      ),

                      const Spacer(),

                      Text(
                        "₹ ${lead["amount"] ?? "188.9"}",
                        style: TextStyle(
                          fontSize: 14 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: Colors.red.shade400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

