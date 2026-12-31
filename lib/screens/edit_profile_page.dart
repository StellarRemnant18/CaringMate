import 'dart:io';
import '../widgets/firestore_profile_photo.dart';
import 'package:flutter/material.dart';
import '../services/user_profile_service.dart';
import '../core/app_state.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/profile_photo_service.dart';
import '../widgets/app_widgets.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
    required this.user,
    required this.authService,
  });

  final AuthUser user;
  final AuthService authService;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _medicalNoteController;
  bool _initialized = false;
  DateTime? _dateOfBirth;
  String? _bloodGroup;
  final _photoService = ProfilePhotoService();
  bool _saving = false;
  bool _pickingPhoto = false;
  File? _selectedPhoto;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final app = AppScope.of(context);
    _nameController = TextEditingController(
      text: widget.user.displayName ?? '',
    );
    _medicalNoteController = TextEditingController(text: app.medicalNote);
    _dateOfBirth = app.dateOfBirth;
    _bloodGroup = app.bloodGroup;
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _medicalNoteController.dispose();
    super.dispose();
  }

Future<void> _save() async {
  if (_saving || !_formKey.currentState!.validate()) return;

  // Dismiss the keyboard and remove focus before saving.
  FocusScope.of(context).unfocus();

  setState(() => _saving = true);

  var healthDetailsSaved = false;

  try {
    await AppScope.of(context).setPersonalHealthDetails(
      dateOfBirth: _dateOfBirth,
      bloodGroup: _bloodGroup,
      medicalNote: _medicalNoteController.text,
    );

    healthDetailsSaved = true;

    AuthUser updatedUser = widget.user;

if (_nameController.text.trim() != widget.user.displayName) {
  updatedUser = await widget.authService.updateDisplayName(
    _nameController.text.trim(),
  );
}

// Synchronize with Firestore only for users with a valid UID.
final uid = updatedUser.uid;

if (uid != null && uid.isNotEmpty) {
  await UserProfileService().ensureUserProfile(updatedUser);
}

    if (_selectedPhoto != null) {
      final userId = widget.user.uid;

      if (userId == null || userId.isEmpty) {
        throw const ProfilePhotoException(
          'Your account identifier is unavailable. Sign in again and retry.',
        );
      }

      await _photoService.upload(
  userId: userId,
  imageFile: _selectedPhoto!,
);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile changes saved.')),
    );

    Navigator.pop(context);
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          healthDetailsSaved
              ? 'Health details saved, but account changes failed: ${authErrorMessage(error)}'
              : 'Could not save profile: ${authErrorMessage(error)}',
        ),
      ),
    );
  } finally {
    if (mounted) {
      setState(() => _saving = false);
    }
  }
}
  Future<void> _pickPhoto() async {
    if (_saving || _pickingPhoto) return;
    setState(() => _pickingPhoto = true);
    try {
      final photo = await _photoService.pickFromGallery();
      if (!mounted || photo == null) return;
      setState(() => _selectedPhoto = photo);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not select photo: $error')));
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _selectDateOfBirth() async {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final defaultDate = DateTime(today.year - 18, today.month, today.day);
    final selectedDate = await showDatePicker(
      context: context,
      initialDate:
          _dateOfBirth ??
          (defaultDate.isAfter(todayDate) ? todayDate : defaultDate),
      firstDate: DateTime(1900),
      lastDate: todayDate,
      helpText: 'Select date of birth',
    );
    if (selectedDate != null && mounted) {
      setState(() => _dateOfBirth = selectedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit personal profile'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            const SectionHeading(
              title: 'Account details',
              subtitle: 'Information linked to your sign-in',
            ),
            SurfaceCard(
              child: Column(
                children: [
                  _ProfilePhotoPicker(
                    userId: widget.user.uid,
                    selectedPhoto: _selectedPhoto,
                    isBusy: _saving || _pickingPhoto,
                    onPick: _pickPhoto,
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter your name';
                      }
                      if (value.trim().length > 80) {
                        return 'Use 80 characters or fewer';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _ReadOnlyProfileField(
                    icon: Icons.phone_outlined,
                    label: 'Phone number',
                    value: widget.user.phoneNumber ?? 'Not provided',
                  ),
                  const SizedBox(height: 12),
                  _ReadOnlyProfileField(
                    icon: Icons.email_outlined,
                    label: 'Email address',
                    value: widget.user.email ?? 'Not provided',
                  ),
                  const SizedBox(height: 12),
                  _ReadOnlyProfileField(
                    icon: Icons.verified_user_outlined,
                    label: 'Sign-in method',
                    value: _providerLabel(widget.user),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionHeading(
              title: 'Personal and emergency details',
              subtitle: 'Details not linked to your sign-in account',
            ),
            SurfaceCard(
              child: Column(
                children: [
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of birth',
                      prefixIcon: Icon(Icons.cake_outlined),
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _dateOfBirth == null
                                ? 'Not set'
                                : MaterialLocalizations.of(context)
                                      .formatMediumDate(_dateOfBirth!),
                          ),
                        ),
                        TextButton(
                          onPressed: _saving ? null : _selectDateOfBirth,
                          child: Text(
                            _dateOfBirth == null ? 'Choose' : 'Change',
                          ),
                        ),
                        if (_dateOfBirth != null)
                          IconButton(
                            tooltip: 'Clear date of birth',
                            onPressed: _saving
                                ? null
                                : () => setState(() => _dateOfBirth = null),
                            icon: const Icon(Icons.clear_rounded),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    key: ValueKey<String?>(_bloodGroup),
                    initialValue: _bloodGroup,
                    decoration: const InputDecoration(
                      labelText: 'Blood group',
                      prefixIcon: Icon(Icons.bloodtype_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'A+', child: Text('A+')),
                      DropdownMenuItem(value: 'A-', child: Text('A-')),
                      DropdownMenuItem(value: 'B+', child: Text('B+')),
                      DropdownMenuItem(value: 'B-', child: Text('B-')),
                      DropdownMenuItem(value: 'AB+', child: Text('AB+')),
                      DropdownMenuItem(value: 'AB-', child: Text('AB-')),
                      DropdownMenuItem(value: 'O+', child: Text('O+')),
                      DropdownMenuItem(value: 'O-', child: Text('O-')),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _bloodGroup = value),
                  ),
                  if (_bloodGroup != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() => _bloodGroup = null),
                        child: const Text('Clear blood group'),
                      ),
                    ),
                  TextFormField(
                    controller: _medicalNoteController,
                    enabled: !_saving,
                    maxLength: 500,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Medical note',
                      hintText: 'Optional information for your own reference',
                      prefixIcon: Icon(Icons.medical_information_outlined),
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'These sensitive details are saved only on this device. '
                    'They are not sent to your sign-in provider or CaringMate servers.',
                    style: TextStyle(fontSize: 11, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_saving ? 'Saving profile…' : 'Save profile changes'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePhotoPicker extends StatelessWidget {
  const _ProfilePhotoPicker({
    required this.userId,
    required this.selectedPhoto,
    required this.isBusy,
    required this.onPick,
  });

  final String? userId;
  final File? selectedPhoto;
  final bool isBusy;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: selectedPhoto != null
                  ? Image.file(
                      selectedPhoto!,
                      width: 92,
                      height: 92,
                      fit: BoxFit.cover,
                    )
                  : FirestoreProfilePhoto(
                      userId: userId,
                      size: 92,
                      borderRadius: 24,
                      iconSize: 48,
                    ),
            ),
            Positioned(
              right: -5,
              bottom: -5,
              child: Material(
                color: theme.colorScheme.primary,
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: isBusy ? null : onPick,
                  tooltip: 'Choose profile photo',
                  icon: isBusy && selectedPhoto == null
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.photo_library_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: isBusy ? null : onPick,
          icon: const Icon(Icons.photo_library_outlined, size: 17),
          label: Text(
            selectedPhoto == null
                ? 'Choose profile photo'
                : 'Choose another photo',
          ),
        ),
        Text(
          'JPG or PNG, smaller than 1 MB',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _ReadOnlyProfileField extends StatelessWidget {
  const _ReadOnlyProfileField({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      child: SelectableText(value),
    );
  }
}

String _providerLabel(AuthUser user) {
  if (user.isAnonymous) return 'Guest';
  return switch (user.providerId) {
    'google.com' => 'Google',
    'github.com' => 'GitHub',
    'password' => 'Email and password',
    _ => user.providerId ?? 'Not available',
  };
}
