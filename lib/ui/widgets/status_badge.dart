import 'package:flutter/material.dart';

/// CUSTOM COMPONENT: small coloured label for the order status.
class StatusBadge extends StatelessWidget {
  final String status;
  final bool waitingToSync;

  const StatusBadge(
      {super.key, required this.status, this.waitingToSync = false});

  @override
  Widget build(BuildContext context) {
    final String text = waitingToSync ? 'Waiting to sync' : status;
    final Color color;
    if (waitingToSync) {
      color = Colors.grey;
    } else if (status == 'Pending') {
      color = Colors.orange;
    } else if (status == 'Preparing') {
      color = Colors.blue;
    } else if (status == 'Ready') {
      color = Colors.green;
    } else {
      color = Colors.blueGrey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (waitingToSync)
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: Icon(Icons.cloud_off, size: 14, color: Colors.white),
            ),
          Text(text,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
