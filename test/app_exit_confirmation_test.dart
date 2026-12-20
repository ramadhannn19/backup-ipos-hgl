import 'package:backup_ipos_hgl/app/backup_app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Back on dashboard asks before exiting', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const BackupIposHglApp());

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Keluar Aplikasi?'), findsOneWidget);
    expect(
      find.text('Apakah Anda yakin ingin keluar dari Backup IPOS HGL?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar Aplikasi?'), findsNothing);
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Keluar Aplikasi?'), findsNothing);
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);
  });

  testWidgets('Keluar closes the app and other tabs have no exit dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var exitCalls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemNavigator.pop') exitCalls++;
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(const BackupIposHglApp());

    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Keluar Aplikasi?'), findsNothing);
    expect(exitCalls, 1);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(exitCalls, 2);
  });
}
