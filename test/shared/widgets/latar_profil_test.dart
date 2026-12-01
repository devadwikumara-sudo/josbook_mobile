import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:josbook_mobile/features/profil/profil_provider.dart';
import 'package:josbook_mobile/shared/widgets/latar_profil.dart';
import 'package:provider/provider.dart';

void main() {
  Widget app(ProfilProvider profil) {
    return ChangeNotifierProvider.value(
      value: profil,
      child: const MaterialApp(
        home: LatarProfil(judul: 'Profil', kembaliKe: '/', isi: []),
      ),
    );
  }

  testWidgets('camera control offers only gallery and camera', (tester) async {
    await tester.pumpWidget(app(ProfilProvider()));

    await tester.tap(find.byIcon(Icons.camera_alt_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Kamera'), findsOneWidget);
    expect(find.text('Hapus foto'), findsNothing);
  });

  testWidgets('avatar opens the photo preview', (tester) async {
    await tester.pumpWidget(app(ProfilProvider()));

    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Foto profil'), findsOneWidget);
    expect(find.text('Belum ada foto profil'), findsOneWidget);
  });
}
