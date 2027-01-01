import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/app_config.dart';

class UserProfileData extends Equatable {
  const UserProfileData({
    this.fullName = '',
    this.phone = '',
    this.addressLine1 = '',
    this.city = 'Surat',
    this.stateName = 'Gujarat',
    this.pincode = '',
    this.latitude,
    this.longitude,
  });

  final String fullName;
  final String phone;
  final String addressLine1;
  final String city;
  final String stateName;
  final String pincode;
  final double? latitude;
  final double? longitude;

  bool get hasAddress =>
      addressLine1.trim().isNotEmpty && pincode.trim().isNotEmpty;

  UserProfileData copyWith({
    String? fullName,
    String? phone,
    String? addressLine1,
    String? city,
    String? stateName,
    String? pincode,
    double? Function()? latitude,
    double? Function()? longitude,
  }) {
    return UserProfileData(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      addressLine1: addressLine1 ?? this.addressLine1,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      pincode: pincode ?? this.pincode,
      latitude: latitude != null ? latitude() : this.latitude,
      longitude: longitude != null ? longitude() : this.longitude,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'phone': phone,
        'addressLine1': addressLine1,
        'city': city,
        'stateName': stateName,
        'pincode': pincode,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      fullName: (json['fullName'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      addressLine1: (json['addressLine1'] as String?) ?? '',
      city: (json['city'] as String?) ?? 'Surat',
      stateName: (json['stateName'] as String?) ?? 'Gujarat',
      pincode: (json['pincode'] as String?) ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [
        fullName,
        phone,
        addressLine1,
        city,
        stateName,
        pincode,
        latitude,
        longitude,
      ];
}

class ProfileState extends Equatable {
  const ProfileState({
    this.profile = const UserProfileData(),
    this.isSaving = false,
    this.isLocating = false,
    this.errorMessage,
  });

  final UserProfileData profile;
  final bool isSaving;
  final bool isLocating;
  final String? errorMessage;

  ProfileState copyWith({
    UserProfileData? profile,
    bool? isSaving,
    bool? isLocating,
    String? Function()? errorMessage,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isSaving: isSaving ?? this.isSaving,
      isLocating: isLocating ?? this.isLocating,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [profile, isSaving, isLocating, errorMessage];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(const ProfileState());

  static const _storageKey = 'cremen_profile_v1';

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      emit(state.copyWith(profile: UserProfileData.fromJson(decoded)));
    } catch (_) {}
  }

  Future<void> saveProfile(UserProfileData updated) async {
    emit(state.copyWith(isSaving: true, errorMessage: () => null));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(updated.toJson()));
      emit(state.copyWith(profile: updated, isSaving: false));
    } catch (e) {
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: () => 'Could not save profile: $e',
        ),
      );
    }
  }

  Future<UserProfileData?> detectCurrentLocation() async {
    emit(state.copyWith(isLocating: true, errorMessage: () => null));
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(
          state.copyWith(
            isLocating: false,
            errorMessage: () => 'Please enable GPS / Location Services.',
          ),
        );
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        emit(
          state.copyWith(
            isLocating: false,
            errorMessage: () => 'Location permission is required to detect address.',
          ),
        );
        return null;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      final res = await Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl))
          .get<Map<String, dynamic>>(
        '/api/geocode/reverse/',
        queryParameters: {'lat': pos.latitude, 'lon': pos.longitude},
      );
      final data = res.data ?? const <String, dynamic>{};

      final next = state.profile.copyWith(
        addressLine1: (data['line1'] as String?)?.isNotEmpty == true
            ? data['line1'] as String
            : state.profile.addressLine1,
        city: (data['city'] as String?)?.isNotEmpty == true
            ? data['city'] as String
            : state.profile.city,
        stateName: (data['state'] as String?)?.isNotEmpty == true
            ? data['state'] as String
            : state.profile.stateName,
        pincode: (data['pincode'] as String?)?.isNotEmpty == true
            ? data['pincode'] as String
            : state.profile.pincode,
        latitude: () => pos.latitude,
        longitude: () => pos.longitude,
      );

      emit(state.copyWith(profile: next, isLocating: false));
      return next;
    } catch (e) {
      emit(
        state.copyWith(
          isLocating: false,
          errorMessage: () => 'Could not fetch current location: $e',
        ),
      );
      return null;
    }
  }
}
