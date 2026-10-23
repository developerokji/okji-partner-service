import 'package:flutter/material.dart';
import 'package:okji_partner_service/Constant/colors.dart';
import 'package:okji_partner_service/Constant/constants.dart';

class TransactionDesign extends StatefulWidget {
  const TransactionDesign({super.key});

  @override
  State<TransactionDesign> createState() => _TransactionDesignState();
}

class _TransactionDesignState extends State<TransactionDesign> {
  final List<Map<String, dynamic>> transactions = [
    {
      "title": "Transaction_2026_07_10_575535",
      "date": "07 Apr 2026",
      "amount": "₹ 250",
    },
    {
      "title": "Transaction_2026_06_10_849159",
      "date": "06 Apr 2026",
      "amount": "₹ 250",
    },
    {
      "title": "Transaction_2026_06_06_626917",
      "date": "06 Apr 2026",
      "amount": "₹ 250",
    },
    {
      "title": "Transaction_2026_06_06_838398",
      "date": "06 Apr 2026",
      "amount": "₹ 250",
    },
    {
      "title": "Transaction_2026_06_06_968639",
      "date": "06 Apr 2026",
      "amount": "₹ 10",
    },
    {
      "title": "Transaction_2026_06_06_190008",
      "date": "06 Apr 2026",
      "amount": "₹ 10",
    },
    {
      "title": "Transaction_2026_05_10_874354",
      "date": "05 Apr 2026",
      "amount": "₹ 250",
    },
    {
      "title": "Transaction_2026_05_10_967930",
      "date": "05 Apr 2026",
      "amount": "₹ 250",
    },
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
                Text(
                  'Transactions',
                  style: TextStyle(
                    color: blackText,
                    fontFamily: "BasisGrotesqueArabicPro",
                    fontSize: 16 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [form(context)],
          ),
        ),
      ),
    );
  }

  Widget form(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...List.generate(
          transactions.length,
          (index) => Column(
            children: [
              transactionCard(context, transactions[index]),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget transactionCard(BuildContext context, Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
      child: InkWell(
        onTap: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => const PaymentReceipt()),
          // );
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: whiteText,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.4), blurRadius: 1),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.receipt, color: Colors.red.shade400),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      data["title"],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14 / Constant.getTextScale(context),
                        fontFamily: "BasisGrotesqueArabicPro",
                        fontWeight: FontWeight.w600,
                        color: blackText,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        color: Colors.grey.shade400,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        data["date"],
                        style: TextStyle(
                          fontSize: 13 / Constant.getTextScale(context),
                          fontFamily: "BasisGrotesqueArabicPro",
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      data["amount"],
                      style: TextStyle(
                        fontSize: 13 / Constant.getTextScale(context),
                        fontFamily: "BasisGrotesqueArabicPro",
                        fontWeight: FontWeight.w700,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

