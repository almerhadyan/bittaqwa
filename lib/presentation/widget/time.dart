import 'package:flutter/material.dart';
 
class Time extends StatelessWidget {
  final String pray;
  final String time;
  final String image;
 
  const Time({
    super.key,
    required this.pray,
    required this.time,
    required this.image,
  });
 
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          image,
          width: 28,
          height: 28,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.access_time,
              size: 28,
              color: Colors.orange,
            );
          },
        ),
 
        const SizedBox(width: 16),
 
        Expanded(
          child: Text(
            pray,
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'PoppinsMedium',
              color: Colors.black87,
            ),
          ),
        ),
 
        Text(
          time,
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'PoppinsSemiBold',
            color: Colors.orange,
          ),
        ),
      ],
    );
  }
}
