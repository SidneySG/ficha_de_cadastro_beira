import 'package:flutter/material.dart';


class ErrorDisplayWidget extends StatelessWidget {
  final String? message;
  final VoidCallback? onDismiss; 
  final Color backgroundColor;

  const ErrorDisplayWidget({
    super.key,
    required this.message,
    this.onDismiss,
    this.backgroundColor = const Color(0xFFC62828),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      child: message != null && message!.isNotEmpty
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              margin: const EdgeInsets.only(bottom: 16.0),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10.0),
                boxShadow: [
                  BoxShadow(
                    color: backgroundColor.withOpacity(0.5),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      message!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 14.0,
                      ),
                    ),
                  ),
                  if (onDismiss != null)
                    InkWell(
                      onTap: onDismiss,
                      child: const Padding(
                        padding: EdgeInsets.only(left: 10.0),
                        child: Icon(Icons.close, color: Colors.white, size: 20),
                      ),
                    ),
                ],
              ),
            )
          : const SizedBox.shrink(), 
    );
  }
}
