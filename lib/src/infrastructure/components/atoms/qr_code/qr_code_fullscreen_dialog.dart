import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/button/button.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/qr_code/qr_code.dart';
import 'package:srigunting_app/src/infrastructure/decoration/button_style.dart';
import 'package:srigunting_app/src/infrastructure/decoration/text_style.dart';
import 'package:srigunting_app/src/infrastructure/theme/colors.dart';
Future<void> showFullScreenQrDialog(BuildContext context,{required String qrCode,String title='Member ID Semeton',String subtitle='Gunakan QR Code ini untuk klaim susuk',}){
  return showDialog<void>(
    context:context,
    useSafeArea:false,
    barrierDismissible:true,
    barrierColor:AppColors.bgBasePrimary,
    builder:(context)=>SQRCodeFullScreenDialog(qrCode:qrCode,title:title,subtitle:subtitle)
  );
}
class SQRCodeFullScreenDialog extends StatelessWidget{
  final String qrCode;
  final String title;
  final String subtitle;
  const SQRCodeFullScreenDialog({super.key,required this.qrCode,this.title='Member ID Semeton',this.subtitle='Gunakan QR Code ini untuk klaim susuk'});
  @override
  Widget build(BuildContext context){
    return Dialog.fullscreen(
      backgroundColor:AppColors.bgBasePrimary,
      child:SafeArea(
        child:Padding(
          padding:const EdgeInsets.symmetric(horizontal:24.0,vertical:20.0),
          child:Column(children:[
            Row(
              children:[
                const SizedBox(width:48),
                Expanded(child:Text(title,textAlign:TextAlign.center,style:darkText.copyWith(color:AppColors.textBasePrimary,fontSize:20,fontWeight:FontWeight.w600))),
                IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded,color:AppColors.iconBasePrimary),tooltip:'Close')
              ]
            ),
            Expanded(
              child:LayoutBuilder(
                builder:(context,constraints){
                  final maxQrWidth=constraints.maxWidth-32;
                  final maxQrHeight=constraints.maxHeight-130;
                  final availableSide=math.min(maxQrWidth,maxQrHeight);
                  final qrSize=availableSide<=0?160.0:availableSide.clamp(0.0,360.0).toDouble();
                  return Center(
                    child:SingleChildScrollView(
                      child:Column(
                        mainAxisSize:MainAxisSize.min,
                        children:[
                          Container(
                            padding:const EdgeInsets.all(16),
                            decoration:BoxDecoration(color:AppColors.bgBrandTeritaryInvert,borderRadius:BorderRadius.circular(20)),
                            child:Column(
                              mainAxisSize:MainAxisSize.min,
                              children:[
                                Container(
                                  clipBehavior:Clip.antiAlias,
                                  decoration:BoxDecoration(color:AppColors.bgBasePrimary,borderRadius:BorderRadius.circular(16)),
                                  child:SQRCode(data:qrCode,size:qrSize)
                                ),
                                const SizedBox(height:16),
                                Text(qrCode,style:lightText.copyWith(fontSize:18,fontWeight:FontWeight.w600,color:AppColors.textBrandOn,letterSpacing:1.0))
                              ]
                            )
                          ),
                          const SizedBox(height:20),
                          Text(subtitle,textAlign:TextAlign.center,style:darkText.copyWith(color:AppColors.textBaseSecondary,fontSize:14,fontWeight:FontWeight.w400))
                        ]
                      )
                    )
                  );
                }
              )
            ),
            const SizedBox(height:16),
            SButton(label:'Close',textStyle:darkText.copyWith(fontSize:14,fontWeight:FontWeight.w500),buttonStyle:secondaryStyleButton,onPressed:()=>Navigator.pop(context))
          ])
        )
      )
    );
  }
}
