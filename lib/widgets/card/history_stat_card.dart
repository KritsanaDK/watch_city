import 'package:flutter/material.dart';

class HistoryStatCard extends StatelessWidget {
  final String asset;
  final String count;
  final String label;
  final double width;
  final double height;

  const HistoryStatCard({
    super.key,
    required this.asset,
    required this.count,
    required this.label,
    this.width = 120,
    this.height = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(6)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A35385A), // 0x1A ~= 10% alpha
            blurRadius: 6.7,
            spreadRadius: 0,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(asset, width: 50),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 0),
            child: Text(
              count,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xff4B5563),
            ),
          ),
        ],
      ),
    );
  }
}
