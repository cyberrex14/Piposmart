import 'package:flutter_test/flutter_test.dart';
import 'package:piposmart/main.dart';

void main() {
  testWidgets('PipoSmart login page renders correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PipoSmartApp());

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('PipoSmart'), findsOneWidget);
    expect(find.text('Laundry Management System'), findsOneWidget);
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}