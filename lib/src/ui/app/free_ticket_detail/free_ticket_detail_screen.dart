import 'package:flutter/material.dart';
import 'package:srigunting_app/src/domain/free_visit.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/button/button.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/image/image_svg.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/line/line.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/qr_code/qr_code.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/qr_code/qr_code_fullscreen_dialog.dart';
import 'package:srigunting_app/src/infrastructure/components/molecules/layout/brand_background.dart';
import 'package:srigunting_app/src/infrastructure/decoration/button_style.dart';
import 'package:srigunting_app/src/infrastructure/decoration/text_style.dart';
import 'package:srigunting_app/src/infrastructure/state_management/ui.dart';
import 'package:srigunting_app/src/infrastructure/theme/colors.dart';
import 'package:srigunting_app/src/routing/routing_constant.dart';
import 'package:srigunting_app/src/ui/app/free_ticket_detail/bloc/free_ticket_detail_bloc.dart';
class FreeTicketDetailScreen extends StatefulWidget{
  final FreeVisit freeVisit;
  const FreeTicketDetailScreen({super.key,required this.freeVisit});
  @override
  State<FreeTicketDetailScreen> createState()=>_FreeTicketDetailScreenState();
}
class _FreeTicketDetailScreenState extends AUIManagement<FreeTicketDetailBloc,FreeTicketDetailState,FreeTicketDetailScreen>{
  String guideCode='';
  @override
  void onStart(){
    stateManagement.pushEvent(FreeTicketDetailInitialEvent());
    super.onStart();
  }
  void _closeToHome(){Navigator.pushNamedAndRemoveUntil(context,Routing.APP,(route)=>false);}
  @override
  Widget buildState(BuildContext context,FreeTicketDetailState state){
    switch(state){
      case FreeTicketDetailInitiaSuccess():
        guideCode=state.guideCode;
      case FreeTicketDetailInitialError():
        showToastError(context,message:state.error);
        break;
      default:
    }
    return PopScope(
      canPop:false,
      onPopInvokedWithResult:(didPop,result){
        if(didPop){return;}
        _closeToHome();
      },
      child:SBrandBgScaffold(
        body:Column(children:[
          Center(child:Text('Detail Tiket',textAlign:TextAlign.center,style:lightText.copyWith(fontSize:20,fontWeight:FontWeight.w400))),
          const SizedBox(height:32),
          Expanded(
            child:ListView(children:[
              Container(
                width:double.infinity,
                padding:const EdgeInsets.all(20),
                decoration:BoxDecoration(color:AppColors.bgBasePrimary,borderRadius:BorderRadius.circular(16)),
                child:Column(children:[
                  const SizedBox(height:8),
                  const SImageSvgAsset(fileName:'icon_ticket.svg',height:56),
                  const SizedBox(height:12),
                  Text(guideCode,style:darkText.copyWith(fontSize:24,fontWeight:FontWeight.w700)),
                  const SizedBox(height:8),
                  Center(child:Text('Mohon tunjukkan QR code di bawah di loket Bali Bird Park',style:darkText.copyWith(fontSize:14,fontWeight:FontWeight.w400,color:AppColors.textBaseSecondary),textAlign:TextAlign.center)),
                  const SizedBox(height:24),
                  GestureDetector(
                    onTap:guideCode.isEmpty?null:()=>showFullScreenQrDialog(context,qrCode:guideCode,title:'Detail Tiket Gratis',subtitle:'Tunjukkan QR Code ini di loket Bali Bird Park'),
                    child:SQRCode(data:guideCode,size:200.0)
                  ),
                  const SizedBox(height:24),
                  const SDashedLine(color:AppColors.borderBasePrimary),
                  const SizedBox(height:24),
                  Container(
                    width:double.infinity,
                    padding:const EdgeInsets.all(16),
                    decoration:BoxDecoration(color:AppColors.bgBaseSecondary,borderRadius:BorderRadius.circular(16),border:Border.all(color:AppColors.borderBasePrimary)),
                    child:Column(children:[
                      _buildInfoRow(icon:Icons.calendar_today_rounded,label:'Tanggal Kedatangan',value:widget.freeVisit.dateVisit??'-'),
                      const Divider(height:24,color:AppColors.borderBasePrimary),
                      _buildInfoRow(icon:Icons.people_outline_rounded,label:'Jumlah Pengunjung',value:'${widget.freeVisit.adult??'0'} Dewasa, ${widget.freeVisit.child??'0'} Anak')
                    ])
                  )
                ])
              )
            ])
          ),
          const SizedBox(height:16),
          SButton(label:'Tutup',buttonStyle:secondaryStyleButton,textStyle:darkText.copyWith(fontSize:14,fontWeight:FontWeight.w400),onPressed:_closeToHome)
        ])
      )
    );
  }
  Widget _buildInfoRow({required IconData icon,required String label,required String value}){
    return Row(children:[
      Container(
        padding:const EdgeInsets.all(10),
        decoration:const BoxDecoration(color:AppColors.bgDisabledPrimary,shape:BoxShape.circle),
        child:Icon(icon,size:20,color:AppColors.iconBrandPrimary)
      ),
      const SizedBox(width:12),
      Expanded(
        child:Column(
          crossAxisAlignment:CrossAxisAlignment.start,
          children:[
            Text(label,style:darkText.copyWith(color:AppColors.textBaseSecondary,fontSize:12,fontWeight:FontWeight.w400)),
            const SizedBox(height:2),
            Text(value,style:darkText.copyWith(color:AppColors.textBasePrimary,fontSize:16,fontWeight:FontWeight.w700))
          ]
        )
      )
    ]);
  }
  @override
  FreeTicketDetailState get initialData=>FreeTicketDetailInitial();
}
