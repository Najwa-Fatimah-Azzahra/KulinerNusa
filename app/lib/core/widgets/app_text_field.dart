import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final bool isFilled;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;

  const AppTextField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.isFilled = false,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.focusNode,
    this.autofillHints,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(14);
    final outline = widget.isFilled
        ? OutlineInputBorder(borderRadius: borderRadius, borderSide: BorderSide.none)
        : OutlineInputBorder(borderRadius: borderRadius, borderSide: const BorderSide(color: AppColors.border));

    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      autofillHints: widget.autofillHints,
      obscureText: widget.isPassword ? _obscure : false,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.validator,
      style: const TextStyle(color: AppColors.ink, fontSize: 14),
      decoration: InputDecoration(
        filled: true,
        fillColor: widget.isFilled ? AppColors.creamSoft : AppColors.surface,
        labelText: widget.labelText,
        hintText: widget.hintText,
        prefixIcon: widget.prefixIcon != null ? Icon(widget.prefixIcon, color: AppColors.muted, size: 20) : null,
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.muted, size: 20),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
        border: outline,
        enabledBorder: outline,
        focusedBorder: widget.isFilled
            ? OutlineInputBorder(borderRadius: borderRadius, borderSide: const BorderSide(color: AppColors.brown, width: 1.2))
            : OutlineInputBorder(borderRadius: borderRadius, borderSide: const BorderSide(color: AppColors.brown, width: 1.5)),
      ),
    );
  }
}
