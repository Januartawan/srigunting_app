import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
class SQRCode extends StatelessWidget{
  final String data;
  final double size;
  final int errorCorrectionLevel;
  final EdgeInsets? padding;
  final Color backgroundColor;
  const SQRCode({super.key,required this.data,this.size=100.0,this.errorCorrectionLevel=QrErrorCorrectLevel.H,this.padding,this.backgroundColor=Colors.white});
  @override
  Widget build(BuildContext context){
    final quietZone=padding??EdgeInsets.all((size*0.12).clamp(10.0,32.0));
    return QrImageView(
      data:data,
      version:QrVersions.auto,
      errorCorrectionLevel:errorCorrectionLevel,
      size:size,
      padding:quietZone,
      backgroundColor:backgroundColor,
      gapless:true,
      eyeStyle:const QrEyeStyle(eyeShape:QrEyeShape.square,color:Colors.black),
      dataModuleStyle:const QrDataModuleStyle(dataModuleShape:QrDataModuleShape.square,color:Colors.black)
    );
  }
}
