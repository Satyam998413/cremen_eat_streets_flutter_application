import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_cubit.dart';
import 'profile_cubit.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _pincodeCtrl;
  double? _lat;
  double? _lon;

  @override
  void initState() {
    super.initState();
    final saved = context.read<ProfileCubit>().state.profile;
    final authState = context.read<AuthCubit>().state;
    final fallbackName = (authState is AuthAuthenticated && !authState.user.isGuest)
        ? authState.user.fullName
        : '';

    _nameCtrl = TextEditingController(
      text: saved.fullName.isNotEmpty ? saved.fullName : fallbackName,
    );
    _phoneCtrl = TextEditingController(text: saved.phone);
    _addressCtrl = TextEditingController(text: saved.addressLine1);
    _cityCtrl = TextEditingController(text: saved.city);
    _stateCtrl = TextEditingController(text: saved.stateName);
    _pincodeCtrl = TextEditingController(text: saved.pincode);
    _lat = saved.latitude;
    _lon = saved.longitude;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    final detected = await context.read<ProfileCubit>().detectCurrentLocation();
    if (!mounted || detected == null) return;
    setState(() {
      _addressCtrl.text = detected.addressLine1;
      _cityCtrl.text = detected.city;
      _stateCtrl.text = detected.stateName;
      _pincodeCtrl.text = detected.pincode;
      _lat = detected.latitude;
      _lon = detected.longitude;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Current location address filled!')),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final updated = UserProfileData(
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      addressLine1: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      stateName: _stateCtrl.text.trim(),
      pincode: _pincodeCtrl.text.trim(),
      latitude: _lat,
      longitude: _lon,
    );
    await context.read<ProfileCubit>().saveProfile(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile & Address')),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Mobile Number'),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: state.isLocating ? null : _useCurrentLocation,
                  icon: state.isLocating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: Text(
                    state.isLocating
                        ? 'Detecting Current Location...'
                        : 'Use Current GPS Location',
                  ),
                ),
                if (_lat != null && _lon != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'GPS pinned: ${_lat!.toStringAsFixed(4)}, ${_lon!.toStringAsFixed(4)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (state.errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 12.5,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Street / House No. *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Address is required'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityCtrl,
                        decoration: const InputDecoration(labelText: 'City *'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'City required'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _stateCtrl,
                        decoration: const InputDecoration(labelText: 'State *'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'State required'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pincodeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Pincode *'),
                  validator: (v) => (v == null || v.trim().length != 6)
                      ? 'Enter 6-digit pincode'
                      : null,
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: state.isSaving ? null : _save,
                  child: state.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Profile'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
