import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/qr_code/qr_code.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/qr_code/qr_code_fullscreen_dialog.dart';
void main(){
  group('SQRCode',(){
    testWidgets('uses High error correction, white background, gapless, and quiet zone padding',(WidgetTester tester) async{
      await tester.pumpWidget(const MaterialApp(home:Scaffold(body:Center(child:SQRCode(data:'SG-GUIDE-00123',size:250.0)))));
      final qrImageView=tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qrImageView.errorCorrectionLevel,QrErrorCorrectLevel.H);
      expect(qrImageView.backgroundColor,Colors.white);
      expect(qrImageView.gapless,isTrue);
      expect(qrImageView.padding,const EdgeInsets.all(30.0));
      expect(qrImageView.size,250.0);
    });
    testWidgets('clamps quiet zone padding for smaller sizes',(WidgetTester tester) async{
      await tester.pumpWidget(const MaterialApp(home:Scaffold(body:Center(child:SQRCode(data:'G-01',size:100.0)))));
      final qrImageView=tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qrImageView.padding,const EdgeInsets.all(12.0));
    });
  });
  group('showFullScreenQrDialog',(){
    testWidgets('opens full-screen opaque dialog with large QR code and hides background QR',(WidgetTester tester) async{
      tester.view.physicalSize=const Size(412,915);
      tester.view.devicePixelRatio=1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(home:Scaffold(body:Builder(builder:(context)=>GestureDetector(onTap:()=>showFullScreenQrDialog(context,qrCode:'G1-028032'),child:const SQRCode(data:'G1-028032',size:100.0))))));
      await tester.tap(find.byType(SQRCode));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog),findsOneWidget);
      expect(find.byType(SQRCodeFullScreenDialog),findsOneWidget);
      expect(find.text('Member ID Semeton'),findsOneWidget);
      expect(find.text('G1-028032'),findsOneWidget);
      final dialogBox=tester.getSize(find.byType(SQRCodeFullScreenDialog));
      expect(dialogBox,const Size(412,915));
      final fullscreenQr=tester.widget<SQRCode>(find.descendant(of:find.byType(SQRCodeFullScreenDialog),matching:find.byType(SQRCode)));
      expect(fullscreenQr.size,greaterThan(300.0));
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(SQRCodeFullScreenDialog),findsNothing);
    });
  });
}
