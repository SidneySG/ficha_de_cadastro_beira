import 'package:flutter/material.dart';

class CustomSelectScrollbar extends StatelessWidget {
  final String selectedText;
  final bool isExpanded;
  final VoidCallback onTap;
  final double maxHeight;
  final Widget child;

  const CustomSelectScrollbar({
    Key? key,
    required this.selectedText,
    required this.isExpanded,
    required this.onTap,
    required this.maxHeight,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListTile(
            title: Text(
              selectedText.isEmpty ? 'Selecione uma opção' : selectedText,
              style: TextStyle(
                color: selectedText.isEmpty ? Colors.grey : Colors.black,
              ),
            ),
            trailing: Icon(
              isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
              color: Colors.grey,
            ),
            onTap: onTap,
          ),
        ),
        if (isExpanded)
          Container(
            constraints: BoxConstraints(maxHeight: maxHeight),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: child,
          ),
      ],
    );
  }
}

class CustomInput {
  Widget defaultFormInputLabal(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      ),
    );
  }
}