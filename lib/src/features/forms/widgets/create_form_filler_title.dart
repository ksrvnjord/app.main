import 'package:flutter/material.dart';

class CreateFormFillerTitle extends StatelessWidget {
  const CreateFormFillerTitle(
      {super.key, required this.controller, this.focusNode});

  final TextEditingController controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      focusNode: focusNode,
      validator: (value) => (value == null || value.isEmpty)
          ? 'Titelveld kan niet leeg zijn!'
          : null,
      controller: controller,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
      decoration: InputDecoration(
        labelText: 'Kies een titel voor info-blok.',
      ),
    );
  }
}
