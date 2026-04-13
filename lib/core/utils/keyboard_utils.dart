import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dismisses the soft keyboard when the user taps outside a text field.
class DismissKeyboard extends StatelessWidget {
  final Widget child;

  const DismissKeyboard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        SystemChannels.textInput.invokeMethod('TextInput.hide');
      },
      behavior: HitTestBehavior.translucent,
      child: child,
    );
  }
}
