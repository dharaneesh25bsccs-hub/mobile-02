import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_minutes/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('registers, logs in, and remembers a local user', () async {
    final service = AuthService();
    final error = await service.register(
      name: 'Test User',
      email: 'TEST@example.com',
      password: 'secure123',
    );
    expect(error, isNull);

    final user = await service.login(
      email: 'test@example.com',
      password: 'secure123',
      rememberMe: true,
    );
    expect(user?.name, 'Test User');
    expect(await service.rememberedEmail(), 'test@example.com');
  });

  test('rejects invalid credentials and duplicate registration', () async {
    final service = AuthService();
    await service.register(
      name: 'Test User',
      email: 'test@example.com',
      password: 'secure123',
    );

    expect(
      await service.login(
        email: 'test@example.com',
        password: 'wrong-password',
        rememberMe: false,
      ),
      isNull,
    );
    expect(
      await service.register(
        name: 'Another User',
        email: 'test@example.com',
        password: 'another123',
      ),
      'An account already exists for this email.',
    );
  });

  test('logout removes remembered login', () async {
    final service = AuthService();
    await service.register(
      name: 'Test User',
      email: 'test@example.com',
      password: 'secure123',
    );
    await service.login(
      email: 'test@example.com',
      password: 'secure123',
      rememberMe: true,
    );
    await service.logout();
    expect(await service.rememberedEmail(), isNull);
  });
}
