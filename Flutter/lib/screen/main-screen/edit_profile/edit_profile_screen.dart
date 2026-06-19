import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../di.dart';
import '../tabs/profile-tab/profile_cubit.dart';
import '../tabs/profile-tab/profile_state.dart';
import 'edit_profile_cubit.dart';
import 'edit_profile_state.dart';

class _E {
  static const primary      = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent       = Color(0xFF00C2B2);
  static const surface      = Color(0xFFF7FAFA);
  static const textDark     = Color(0xFF0D1F22);
  static const textMid      = Color(0xFF4A6572);
  static const textLight    = Color(0xFF8FA9B2);
  static const divider      = Color(0xFFE3ECEE);
  static const shadow       = Color(0x14006060);
  static const error        = Color(0xFFE53935);
}

class EditProfileScreen extends StatefulWidget {
  static const routeName = "edit_profile";
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey           = GlobalKey<FormState>();
  final nameController     = TextEditingController();
  final usernameController = TextEditingController();
  final emailController    = TextEditingController();
  final nicknameController = TextEditingController();
  final phoneController    = TextEditingController();
  final dobController      = TextEditingController();

  File?   _selectedPhoto;
  String? _selectedGender;
  bool    _prefilled = false;

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    nicknameController.dispose();
    phoneController.dispose();
    dobController.dispose();
    super.dispose();
  }

  void _prefillFromProfile(BuildContext context) {
    if (_prefilled) return;
    try {
      final profileState = context.read<ProfileCubit>().state;
      if (profileState is ProfileSuccess) {
        final u = profileState.profile;
        nameController.text     = u.name        ?? "";
        usernameController.text = u.userName    ?? "";
        emailController.text    = u.email       ?? "";
        nicknameController.text = u.nickname    ?? "";
        phoneController.text    = u.phoneNumber ?? "";
        dobController.text      = u.dateOfBirth ?? "";
        _selectedGender         = u.gender;
        setState(() {});
        _prefilled = true;
      }
    } catch (_) {}
  }

  Future<void> _pickPhoto(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(
                  color: _E.divider,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text(l10n.editChangePhoto,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                  color: _E.textDark)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _photoTile(
              icon: Icons.camera_alt_rounded,
              label: l10n.camera,
              color: _E.primaryLight, iconColor: _E.primary,
              onTap: () async {
                Navigator.pop(context);
                final f = await ImagePicker().pickImage(
                    source: ImageSource.camera, imageQuality: 80);
                if (f != null) setState(() => _selectedPhoto = File(f.path));
              },
            )),
            const SizedBox(width: 14),
            Expanded(child: _photoTile(
              icon: Icons.photo_library_rounded,
              label: l10n.gallery,
              color: const Color(0xFFFFF3E4), iconColor: Colors.orange,
              onTap: () async {
                Navigator.pop(context);
                final f = await ImagePicker().pickImage(
                    source: ImageSource.gallery, imageQuality: 80);
                if (f != null) setState(() => _selectedPhoto = File(f.path));
              },
            )),
          ]),
        ]),
      ),
    );
  }

  Widget _photoTile({
    required IconData icon, required String label,
    required Color color, required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(18)),
        child: Column(children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: iconColor,
              fontWeight: FontWeight.w600, fontSize: 13.5)),
        ]),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<EditProfileCubit>().updateProfile(
      name:        nameController.text.trim(),
      username:    usernameController.text.trim(),
      email:       emailController.text.trim(),
      nickname:    nicknameController.text.trim(),
      phone:       phoneController.text.trim(),
      gender:      _selectedGender ?? "",
      dateOfBirth: dobController.text.trim(),
      photo:       _selectedPhoto,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    WidgetsBinding.instance.addPostFrameCallback(
            (_) { if (mounted) _prefillFromProfile(context); });

    return BlocProvider(
      create: (_) => getIt<EditProfileCubit>(),
      child: Scaffold(
        backgroundColor: _E.surface,
        body: BlocConsumer<EditProfileCubit, EditProfileState>(
          listener: (context, state) {
            if (state is EditProfileSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(l10n.editProfileSuccess),
                backgroundColor: _E.primary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              ));
              Navigator.pop(context);
            }
            if (state is EditProfileError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: _E.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              ));
            }
          },
          builder: (context, state) => Column(children: [
            _buildHeader(context, l10n),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [

                      _sectionLabel(l10n.editSectionPersonal),
                      const SizedBox(height: 14),
                      _field(nameController, l10n.editFullName,
                          Icons.person_outline_rounded, required: true),
                      _field(usernameController, l10n.editUsername,
                          Icons.alternate_email_rounded, required: true),
                      _field(nicknameController, l10n.editNickname,
                          Icons.badge_outlined),

                      const SizedBox(height: 8),

                      _sectionLabel(l10n.editSectionContact),
                      const SizedBox(height: 14),
                      _field(emailController, l10n.editEmail,
                          Icons.mail_outline_rounded,
                          keyboard: TextInputType.emailAddress,
                          required: true,
                          extraValidator: (v) =>
                          v != null && !v.contains("@")
                              ? l10n.invalidEmail
                              : null),
                      _field(phoneController, l10n.editPhone,
                          Icons.phone_outlined,
                          keyboard: TextInputType.phone,
                          required: true),

                      const SizedBox(height: 8),

                      _sectionLabel(l10n.editSectionOther),
                      const SizedBox(height: 14),
                      _buildGenderDropdown(context, l10n),
                      _buildDobField(context, l10n),

                      const SizedBox(height: 28),

                      state is EditProfileLoading
                          ? const Center(child: CircularProgressIndicator(
                          color: _E.primary))
                          : SizedBox(
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: () => _submit(context),
                          icon: const Icon(
                              Icons.check_circle_outline_rounded,
                              color: Colors.white, size: 20),
                          label: Text(l10n.editSaveChanges,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _E.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Container(
      color: _E.primary,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 12, 20, 28),
      child: Column(children: [
        Row(children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Text(l10n.editProfileTitle,
              style: const TextStyle(color: Colors.white, fontSize: 20,
                  fontWeight: FontWeight.w800, letterSpacing: -0.3)),
        ]),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: () => _pickPhoto(context),
          child: Stack(children: [
            Container(
              width: 96, height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withOpacity(0.4), width: 3),
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: ClipOval(
                child: _selectedPhoto != null
                    ? Image.file(_selectedPhoto!, fit: BoxFit.cover)
                    : Container(color: _E.primaryLight,
                    child: const Icon(Icons.person_rounded,
                        size: 52, color: _E.primary)),
              ),
            ),
            Positioned(bottom: 0, right: 0,
              child: Container(
                width: 30, height: 30,
                decoration: BoxDecoration(
                    color: _E.accent, shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2)),
                child: const Icon(Icons.camera_alt_rounded,
                    color: Colors.white, size: 14),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Text(l10n.editTapToChangePhoto,
            style: TextStyle(
                color: Colors.white.withOpacity(0.7), fontSize: 12.5)),
      ]),
    );
  }

  Widget _sectionLabel(String label) => Row(children: [
    Container(width: 4, height: 16,
        decoration: BoxDecoration(
            color: _E.accent, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 8),
    Text(label, style: const TextStyle(
        fontSize: 13.5, fontWeight: FontWeight.w700, color: _E.textDark)),
  ]);

  Widget _field(
      TextEditingController ctrl, String label, IconData icon, {
        TextInputType keyboard = TextInputType.text,
        bool required = false,
        String? Function(String?)? extraValidator,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _EditField(
        controller: ctrl, label: label, icon: icon,
        keyboard: keyboard, required: required,
        extraValidator: extraValidator,
      ),
    );
  }

  Widget _buildGenderDropdown(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _E.divider),
          boxShadow: const [BoxShadow(
              color: _E.shadow, blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: DropdownButtonFormField<String>(
          value: _selectedGender,
          hint: Text(l10n.editSelectGender,
              style: const TextStyle(color: _E.textLight, fontSize: 14)),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: _E.textLight),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.wc_outlined, color: _E.textLight, size: 20),
            border: InputBorder.none,
            contentPadding:
            EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          items: [
            DropdownMenuItem(value: "Male",   child: Text(l10n.genderMale)),
            DropdownMenuItem(value: "Female", child: Text(l10n.genderFemale)),
            DropdownMenuItem(value: "Other",  child: Text(l10n.genderOther)),
          ],
          onChanged: (v) => setState(() => _selectedGender = v),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildDobField(BuildContext context, AppLocalizations l10n) {
    return GestureDetector(
      onTap: () async {
        DateTime initial = DateTime(2000);
        try {
          if (dobController.text.isNotEmpty) {
            initial = DateTime.parse(dobController.text);
          }
        } catch (_) {}

        final date = await showDatePicker(
          context: context,
          firstDate: DateTime(1950),
          lastDate: DateTime.now(),
          initialDate: initial,
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.light(
                  primary: _E.primary, onPrimary: Colors.white),
            ),
            child: child!,
          ),
        );
        if (date != null) {
          dobController.text =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        }
      },
      child: AbsorbPointer(
        child: _EditField(
          controller: dobController,
          label: l10n.editDateOfBirth,
          icon: Icons.calendar_today_outlined,
          suffix: const Icon(Icons.keyboard_arrow_down_rounded,
              color: _E.textLight),
        ),
      ),
    );
  }
}

// ── Focus-aware text field ────────────────────────────────────────────────────
class _EditField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboard;
  final Widget? suffix;
  final bool required;
  final String? Function(String?)? extraValidator;

  const _EditField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboard = TextInputType.text,
    this.suffix,
    this.required = false,
    this.extraValidator,
  });

  @override
  State<_EditField> createState() => _EditFieldState();
}

class _EditFieldState extends State<_EditField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: _focused
                  ? const Color(0xFF0A6E6E)
                  : const Color(0xFFE3ECEE),
              width: _focused ? 1.5 : 1),
          boxShadow: _focused
              ? [BoxShadow(
              color: const Color(0xFF0A6E6E).withOpacity(0.12),
              blurRadius: 12, offset: const Offset(0, 4))]
              : [const BoxShadow(
              color: Color(0x14006060),
              blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboard,
          validator: (v) {
            if (widget.required && (v == null || v.trim().isEmpty)) {
              return l10n.fieldRequired(widget.label);
            }
            return widget.extraValidator?.call(v);
          },
          style: const TextStyle(
              fontSize: 14.5, color: Color(0xFF0D1F22),
              fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(
                color: _focused
                    ? const Color(0xFF0A6E6E)
                    : const Color(0xFF8FA9B2),
                fontSize: 13.5),
            prefixIcon: Icon(widget.icon,
                color: _focused
                    ? const Color(0xFF0A6E6E)
                    : const Color(0xFF8FA9B2),
                size: 20),
            suffixIcon: widget.suffix,
            filled: true, fillColor: Colors.transparent,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                    color: Color(0xFFE53935), width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }
}