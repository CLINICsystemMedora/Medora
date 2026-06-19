import 'package:flutter/material.dart';
import 'package:appointment2/constant/app-color/app-color.dart';

class CustomTextFormField extends StatefulWidget {
  final String hintText;
  final String labelText;
  final IconData iconData;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final TextInputType type;
  final bool isPassword;
  final bool enabled;

  const CustomTextFormField({
    super.key,
    required this.hintText,
    required this.labelText,
    required this.iconData,
    required this.controller,
    required this.validator,
    required this.type,
    this.isPassword = false,
    this.enabled = true,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled:      widget.enabled,
      controller:   widget.controller,
      validator:    widget.validator,
      keyboardType: widget.type,
      obscureText:  widget.isPassword ? _obscureText : false,
      decoration: InputDecoration(
        labelText:  widget.labelText,
        hintText:   widget.hintText,
        hintStyle:  TextStyle(color: Colors.grey.shade400, fontSize: 14),
        labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),

        // ── This is the key: white background on the floating label
        // cuts a clean hole in the border line ──────────────────────────
        floatingLabelStyle: TextStyle(
          color:           AppColor.gray,
          fontSize:        13,
          fontWeight:      FontWeight.w600,
          backgroundColor: Colors.white,
        ),

        prefixIcon: Icon(widget.iconData, color: Colors.grey.shade500),

        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(
            _obscureText ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: () =>
              setState(() => _obscureText = !_obscureText),
        )
            : null,

        filled:    true,
        fillColor: widget.enabled
            ? Colors.grey.shade50
            : Colors.grey.shade100,

        // OutlineInputBorder on every state = label floats into the border
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: AppColor.gray, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   BorderSide(color: Colors.grey.shade200),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 16),
      ),
    );
  }
}