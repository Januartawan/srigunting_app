import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:srigunting_app/src/infrastructure/decoration/text_style.dart';
import 'package:srigunting_app/src/infrastructure/theme/colors.dart';
class ForceUpdateDialog extends StatelessWidget{
  final String updateUrl;
  final String message;
  const ForceUpdateDialog({super.key,required this.updateUrl,this.message="Versi baru aplikasi telah tersedia. Anda harus memperbarui aplikasi untuk melanjutkan."});
  @override
  Widget build(BuildContext context){
    return PopScope(
      canPop:false,
      child:AlertDialog(
        backgroundColor:AppColors.bgBasePrimary,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
        title:Text('Pembaruan Wajib',style:darkText.copyWith(fontWeight:FontWeight.bold,fontSize:18),textAlign:TextAlign.center),
        content:Text(message,style:darkText.copyWith(fontSize:14,color:AppColors.textBaseSecondary),textAlign:TextAlign.center),
        actionsAlignment:MainAxisAlignment.center,
        actions:[
          SizedBox(
            width:double.infinity,
            child:ElevatedButton(
              style:ElevatedButton.styleFrom(backgroundColor:AppColors.bgBrandPrimary,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10)),padding:const EdgeInsets.symmetric(vertical:14)),
              onPressed:() async{
                final uri=Uri.parse(updateUrl);
                if(await canLaunchUrl(uri)){await launchUrl(uri,mode:LaunchMode.externalApplication);}
              },
              child:Text('Update Sekarang',style:lightText.copyWith(fontWeight:FontWeight.w600,fontSize:14))
            )
          )
        ]
      )
    );
  }
}
