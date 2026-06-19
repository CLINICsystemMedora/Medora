import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import '../../../constant/app-color/app-color.dart';
import '../../../constant/widget/custombutton.dart';
import '../../main-screen/main-screen.dart';
import '../widget/text-field.dart';
import 'register-view-model.dart';

class _P {
  static const primary      = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent       = Color(0xFF00C2B2);
  static const surface      = Color(0xFFF7FAFA);
  static const textDark     = Color(0xFF0D1F22);
  static const textMid      = Color(0xFF4A6572);
  static const textLight    = Color(0xFF8FA9B2);
  static const error        = Color(0xFFE53935);
  static const divider      = Color(0xFFE3ECEE);
  static const shadow       = Color(0x14006060);
}

class FillProfileScreen extends StatefulWidget {
  static String routeName = "fillProfile";
  const FillProfileScreen({super.key});

  @override
  State<FillProfileScreen> createState() => _FillProfileScreenState();
}

class _FillProfileScreenState extends State<FillProfileScreen>
    with SingleTickerProviderStateMixin {
  AnimationController? _animCtrl;
  Animation<double> _fadeAnim = const AlwaysStoppedAnimation(1.0);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _animCtrl!, curve: Curves.easeOut);
    _animCtrl!.forward();
  }

  @override
  void dispose() {
    _animCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vm   = context.read<RegisterFillViewModel>();

    return Scaffold(
      backgroundColor: _P.surface,
      body: BlocConsumer<RegisterFillViewModel, RegisterState>(
        listener: (context, state) {
          if (state is FillProfileFailure) {
            _showSnack(context, state.message, isError: true);
          } else if (state is FillProfileSuccess) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              MainScreen.routeName,
                  (route) => false,
            );
          }
        },
        builder: (context, state) {
          return FadeTransition(
            opacity: _fadeAnim,
            child: CustomScrollView(
              slivers: [
                // ── Collapsible header ──────────────────────────────────
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  backgroundColor: _P.primary,
                  leading: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: _buildExpandedHeader(vm, context, l10n),
                    collapseMode: CollapseMode.parallax,
                  ),
                  title: Text(
                    l10n.fillYourProfile,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  centerTitle: true,
                ),

                // ── Form body ─────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildStepIndicator(activeStep: 2, l10n: l10n),
                        const SizedBox(height: 28),

                        _sectionLabel(l10n.personalInformation),
                        const SizedBox(height: 14),

                        _buildField(vm.fullNameController,
                            l10n.fullName, Icons.person_outline_rounded,
                            enabled: false),
                        _buildField(vm.nicknameController,
                            l10n.nickname, Icons.alternate_email_rounded),
                        _buildField(vm.emailController,
                            l10n.emailAddress, Icons.mail_outline_rounded,
                            enabled: false),
                        _buildField(vm.phoneController,
                            l10n.phoneNumber, Icons.phone_outlined,
                            keyboard: TextInputType.phone),

                        const SizedBox(height: 8),
                        _sectionLabel(l10n.additionalDetails),
                        const SizedBox(height: 14),

                        _buildDateField(vm, context, l10n),
                        const SizedBox(height: 16),

                        _buildGenderDropdown(vm, l10n),
                        const SizedBox(height: 36),

                        _buildSaveButton(context, state, vm, l10n),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildExpandedHeader(
      RegisterFillViewModel vm, BuildContext context, AppLocalizations l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: _P.primary,
        borderRadius: BorderRadius.only(
          bottomLeft:  Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Stack(
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withOpacity(0.4), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 16, offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: ClipOval(
                  child: BlocBuilder<RegisterFillViewModel, RegisterState>(
                    builder: (_, __) => vm.profileImage != null
                        ? Image.file(vm.profileImage!, fit: BoxFit.cover)
                        : Container(
                      color: _P.primaryLight,
                      child: const Icon(Icons.person_rounded,
                          size: 52, color: _P.primary),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0, right: 0,
                child: GestureDetector(
                  onTap: () => _showImagePickerDialog(context, vm, l10n),
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: _P.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt_rounded,
                        color: Colors.white, size: 17),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.tapToAddPhoto,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(
      {required int activeStep, required AppLocalizations l10n}) {
    final steps = [l10n.stepBasicInfo, l10n.stepProfile, l10n.stepDone];
    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          final filled = (i ~/ 2) < activeStep - 1;
          return Expanded(
            child: Container(height: 2,
                color: filled ? _P.accent : _P.divider),
          );
        }
        final step   = i ~/ 2 + 1;
        final active = step == activeStep;
        final done   = step < activeStep;
        return Column(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? _P.accent : active ? _P.primary : _P.divider,
              ),
              child: Center(
                child: done
                    ? const Icon(Icons.check_rounded,
                    color: Colors.white, size: 16)
                    : Text("$step",
                    style: TextStyle(
                      color: active ? Colors.white : _P.textLight,
                      fontWeight: FontWeight.w700, fontSize: 13,
                    )),
              ),
            ),
            const SizedBox(height: 4),
            Text(steps[step - 1],
                style: TextStyle(
                  fontSize: 10.5,
                  color:      active ? _P.primary : _P.textLight,
                  fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                )),
          ],
        );
      }),
    );
  }

  Widget _sectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 4, height: 18,
          decoration: BoxDecoration(
              color: _P.accent, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(label,
            style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700,
              color: _P.textDark, letterSpacing: 0.2,
            )),
      ],
    );
  }

  Widget _buildField(
      TextEditingController controller, String label, IconData icon, {
        bool enabled = true,
        TextInputType keyboard = TextInputType.text,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _ProfileField(
        controller: controller, label: label, icon: icon,
        enabled: enabled, keyboard: keyboard,
      ),
    );
  }

  Widget _buildDateField(RegisterFillViewModel vm,
      BuildContext context, AppLocalizations l10n) {
    return GestureDetector(
      onTap: () async {
        DateTime? date = await showDatePicker(
          context: context,
          firstDate: DateTime(1950),
          lastDate: DateTime.now(),
          initialDate: DateTime(2000),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.light(
                primary: _P.primary,
                onPrimary: Colors.white,
                surface: Colors.white,
              ),
            ),
            child: child!,
          ),
        );
        if (date != null) {
          vm.dobController.text =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        }
      },
      child: AbsorbPointer(
        child: _ProfileField(
          controller: vm.dobController,
          label: l10n.dateOfBirth,
          icon: Icons.calendar_today_outlined,
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: _P.textLight),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown(
      RegisterFillViewModel vm, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _P.divider),
        boxShadow: [
          BoxShadow(
              color: _P.shadow, blurRadius: 6, offset: const Offset(0, 2))
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: vm.gender,
        icon: const Icon(Icons.keyboard_arrow_down_rounded,
            color: _P.textLight),
        decoration: InputDecoration(
          labelText: l10n.gender,
          labelStyle: const TextStyle(color: _P.textLight, fontSize: 13.5),
          prefixIcon: const Icon(Icons.wc_outlined,
              color: _P.textLight, size: 20),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        items: [
          DropdownMenuItem(value: "Male",   child: Text(l10n.genderMale)),
          DropdownMenuItem(value: "Female", child: Text(l10n.genderFemale)),
          DropdownMenuItem(value: "Other",  child: Text(l10n.genderOther)),
        ],
        onChanged: (v) => vm.gender = v,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context, RegisterState state,
      RegisterFillViewModel vm, AppLocalizations l10n) {
    final loading = state is FillProfileLoading;
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: loading ? null : () => vm.registerUser(),
        style: ElevatedButton.styleFrom(
          backgroundColor:         _P.primary,
          disabledBackgroundColor: _P.primary.withOpacity(0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        child: loading
            ? const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2.5, color: Colors.white))
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(l10n.saveAndContinue,
                style: const TextStyle(
                  color: Colors.white, fontSize: 16,
                  fontWeight: FontWeight.w700, letterSpacing: 0.3,
                )),
          ],
        ),
      ),
    );
  }

  void _showImagePickerDialog(BuildContext context,
      RegisterFillViewModel vm, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: _P.divider,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            Text(l10n.choosePhoto,
                style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700,
                  color: _P.textDark,
                )),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _imageSourceTile(
                    icon: Icons.camera_alt_rounded,
                    label: l10n.camera,
                    color: _P.primaryLight,
                    iconColor: _P.primary,
                    onTap: () {
                      Navigator.pop(context);
                      vm.pickImage(ImageSource.camera);
                    },
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _imageSourceTile(
                    icon: Icons.photo_library_rounded,
                    label: l10n.gallery,
                    color: const Color(0xFFFFF3E4),
                    iconColor: Colors.orange,
                    onTap: () {
                      Navigator.pop(context);
                      vm.pickImage(ImageSource.gallery);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageSourceTile({
    required IconData icon,
    required String label,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 30),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                  color: iconColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                )),
          ],
        ),
      ),
    );
  }

  void _showSnack(BuildContext ctx, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? _P.error : _P.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }
}

// ── Reusable profile field — no strings inside ────────────────────────────────
class _ProfileField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool enabled;
  final TextInputType keyboard;
  final Widget? suffixIcon;

  const _ProfileField({
    required this.controller,
    required this.label,
    required this.icon,
    this.enabled = true,
    this.keyboard = TextInputType.text,
    this.suffixIcon,
  });

  @override
  State<_ProfileField> createState() => _ProfileFieldState();
}

class _ProfileFieldState extends State<_ProfileField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: widget.enabled ? Colors.white : const Color(0xFFF7FAFA),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _focused ? _P.primary : _P.divider,
            width: _focused ? 1.5 : 1,
          ),
          boxShadow: _focused
              ? [BoxShadow(
              color: _P.primary.withOpacity(0.12),
              blurRadius: 12, offset: const Offset(0, 4))]
              : [BoxShadow(
              color: _P.shadow,
              blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboard,
          enabled: widget.enabled,
          validator: (_) => null,
          style: TextStyle(
            fontSize: 14.5,
            color: widget.enabled ? _P.textDark : _P.textMid,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(
              color: _focused ? _P.primary : _P.textLight,
              fontSize: 13.5,
            ),
            prefixIcon: Icon(widget.icon,
                color: _focused ? _P.primary : _P.textLight, size: 20),
            suffixIcon: widget.suffixIcon,
            filled: true,
            fillColor: Colors.transparent,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }
}