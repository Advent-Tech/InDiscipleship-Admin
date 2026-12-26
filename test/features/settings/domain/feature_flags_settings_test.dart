import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship_admin/features/settings/domain/settings_model.dart';

void main() {
  test('preserves default flags when loading an older settings document', () {
    final settings = FeatureFlagsSettings.fromMap({
      'mentors': false,
      'reports': true,
      'customFeature': true,
    });

    expect(settings.isEnabled('mentors'), isFalse);
    expect(settings.isEnabled('notes'), isTrue);
    expect(settings.isEnabled('loginRequired'), isTrue);
    expect(settings.isEnabled('reports'), isFalse);
    expect(settings.toMap().containsKey('reports'), isFalse);
    expect(settings.isEnabled('customFeature'), isTrue);
  });

  test('allows the login requirement flag to be turned off', () {
    final settings = FeatureFlagsSettings.fromMap({'loginRequired': false});

    expect(settings.isEnabled('loginRequired'), isFalse);
    expect(settings.toMap()['loginRequired'], isFalse);
  });
}
