import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/settings_model.dart';
import '../domain/settings_repository.dart';
import 'settings_providers.dart';

class SettingsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  SettingsRepository get _repository => ref.read(settingsRepositoryProvider);

  Future<bool> updateGeneral(GeneralSettings settings, String userId) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.updateGeneral(settings, userId);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> updateLanguages(LanguagesSettings settings) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.updateLanguages(settings);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> savePrivacy(String draftContent, String userId) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.savePrivacy(draftContent, userId);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> publishPrivacy(String content, String userId) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.publishPrivacy(content, userId);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> saveTerms(String draftContent, String userId) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.saveTerms(draftContent, userId);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> publishTerms(String content, String userId) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.publishTerms(content, userId);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> updateMaintenance(
    MaintenanceSettings settings,
    String userId,
  ) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.updateMaintenance(settings, userId);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> updateFeatureFlags(FeatureFlagsSettings settings) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.updateFeatureFlags(settings);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> updateAppVersion(
    AppVersionSettings settings,
    String userId,
  ) async {
    state = const AsyncLoading();

    try {
      final repository = _repository;

      await repository.updateAppVersion(settings, userId);

      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (!ref.mounted) return false;

      state = AsyncError(e, st);
      return false;
    }
  }
}
