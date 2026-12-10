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
import 'package:srigunting_app/src/ui/app/free_visit_detail/bloc/free_visit_detail_bloc.dart';
class FreeVisitDetailScreen extends StatefulWidget{
  final FreeVisit dataFreevisit;
  const FreeVisitDetailScreen({super.key,required this.dataFreevisit});
  @override
  State<FreeVisitDetailScreen> createState()=>_FreeVisitDetailScreenState();
}
class _FreeVisitDetailScreenState extends AUIManagement<FreeVisitDetailBloc,FreeVisitDetailState,FreeVisitDetailScreen>{
  FreeVisit? freeVisit;
  String guideCode='';
  @override
  void onStart(){
    stateManagement.pushEvent(FreeVisitDetailInitialEvent());
    super.onStart();
  }
  @override
  void dispose(){
    stateManagement.dispose();
    super.dispose();
  }
  String? _firstNonEmpty(List<String?> candidates){
    for(final value in candidates){if(value!=null && value.trim().isNotEmpty && value.trim()!='null'){return value.trim();}}
    return null;
  }
  String _formatDateBook(String? rawDate){
    if(rawDate==null || rawDate.trim().isEmpty){return '-';}
    final trimmed=rawDate.trim();
    DateTime? parsed=DateTime.tryParse(trimmed);
    if(parsed==null){
      try{
        if(trimmed.contains('-')){
          final parts=trimmed.split(' ')[0].split('-');
          if(parts.length==3){
            if(parts[0].length==4){parsed=DateTime(int.parse(parts[0]),int.parse(parts[1]),int.parse(parts[2]));}
            else if(parts[2].length==4){parsed=DateTime(int.parse(parts[2]),int.parse(parts[1]),int.parse(parts[0]));}
          }
        }
      }catch(_){}
    }
    if(parsed!=null){
      final local=parsed.toLocal();
      const days=['','Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu'];
      const months=['','Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
      final dayName=days[local.weekday];
      final monthName=months[local.month];
      return '$dayName, ${local.day} $monthName ${local.year}';
    }
    return trimmed;
  }
  @override
  Widget buildState(BuildContext context,FreeVisitDetailState state){
    switch(state){
      case FreeVisitDetailLoaded():
        freeVisit=state.dataVisit;
        if(state.guideCode.isNotEmpty){guideCode=state.guideCode;}
        break;
      case FreeVisitDetailError():
        WidgetsBinding.instance.addPostFrameCallback((_){if(mounted){showToastError(context,message:state.error);}});
        break;
      default:
    }
    final effectiveAdult=_firstNonEmpty([widget.dataFreevisit.adult,freeVisit?.adult])??'0';
    final effectiveChild=_firstNonEmpty([widget.dataFreevisit.child,freeVisit?.child])??'0';
    final effectiveDateBook=_formatDateBook(_firstNonEmpty([widget.dataFreevisit.dateBook,freeVisit?.dateBook,widget.dataFreevisit.dateVisit,freeVisit?.dateVisit]));
    final effectiveNote=_firstNonEmpty([freeVisit?.note,widget.dataFreevisit.note]);
    return SBrandBgScaffold(
      body:Column(children:[
        Center(child:Text('Detail Kunjungan Gratis',textAlign:TextAlign.center,style:lightText.copyWith(fontSize:20,fontWeight:FontWeight.w400))),
        const SizedBox(height:24),
        Expanded(
          child:SingleChildScrollView(
            child:Container(
              width:double.infinity,
              padding:const EdgeInsets.all(20),
              decoration:BoxDecoration(color:AppColors.bgBasePrimary,borderRadius:BorderRadius.circular(16)),
              child:Column(children:[
                const SizedBox(height:8),
                const SImageSvgAsset(fileName:'icon_check.svg',height:52),
                const SizedBox(height:12),
                Text('Tiket Kunjungan Gratis',textAlign:TextAlign.center,style:darkText.copyWith(fontSize:22,fontWeight:FontWeight.w600)),
                const SizedBox(height:8),
                Center(child:Text('Tunjukkan QR Code di bawah ini di loket Bali Bird Park',style:darkText.copyWith(fontSize:14,fontWeight:FontWeight.w400,color:AppColors.textBaseSecondary),textAlign:TextAlign.center)),
                if(guideCode.isNotEmpty) ...[
                  const SizedBox(height:20),
                  GestureDetector(
                    onTap:()=>showFullScreenQrDialog(context,qrCode:guideCode,title:'Detail Kunjungan Gratis',subtitle:'Tunjukkan QR Code ini di loket Bali Bird Park'),
                    child:Column(children:[
                      SQRCode(data:guideCode,size:180.0),
                      const SizedBox(height:8),
                      Container(
                        padding:const EdgeInsets.symmetric(horizontal:12,vertical:4),
                        decoration:BoxDecoration(borderRadius:BorderRadius.circular(50),border:Border.all(width:1,color:AppColors.borderBaseTeritary)),
                        child:Text(guideCode,style:darkText.copyWith(fontSize:14,fontWeight:FontWeight.w600))
                      )
                    ])
                  )
                ],
                const SizedBox(height:24),
                Row(
                  mainAxisAlignment:MainAxisAlignment.spaceAround,
                  children:[
                    Column(children:[
                      Text('Dewasa',style:darkText.copyWith(fontSize:14,fontWeight:FontWeight.w600,color:AppColors.textBaseSecondary)),
                      const SizedBox(height:4),
                      Text(effectiveAdult,style:darkText.copyWith(fontSize:32,fontWeight:FontWeight.w600,color:AppColors.bgBrandPrimary))
                    ]),
                    Column(children:[
                      Text('Anak',style:darkText.copyWith(fontSize:14,fontWeight:FontWeight.w600,color:AppColors.textBaseSecondary)),
                      const SizedBox(height:4),
                      Text(effectiveChild,style:darkText.copyWith(fontSize:32,fontWeight:FontWeight.w600,color:AppColors.bgBrandPrimary))
                    ])
                  ]
                ),
                const SizedBox(height:20),
                Container(
                  width:double.infinity,
                  padding:const EdgeInsets.symmetric(horizontal:16,vertical:12),
                  decoration:BoxDecoration(color:AppColors.bgBaseSecondary,borderRadius:BorderRadius.circular(12),border:Border.all(color:AppColors.borderBasePrimary)),
                  child:Row(children:[
                    Container(
                      padding:const EdgeInsets.all(8),
                      decoration:const BoxDecoration(color:AppColors.bgDisabledPrimary,shape:BoxShape.circle),
                      child:const Icon(Icons.calendar_today_rounded,size:18,color:AppColors.iconBrandPrimary)
                    ),
                    const SizedBox(width:12),
                    Expanded(
                      child:Column(
                        crossAxisAlignment:CrossAxisAlignment.start,
                        children:[
                          Text('Tanggal Kedatangan',style:darkText.copyWith(fontSize:12,fontWeight:FontWeight.w400,color:AppColors.textBaseSecondary)),
                          const SizedBox(height:2),
                          Text(effectiveDateBook,style:darkText.copyWith(fontSize:16,fontWeight:FontWeight.w700,color:AppColors.textBasePrimary))
                        ]
                      )
                    )
                  ])
                ),
                if(effectiveNote!=null) ...[
                  const SizedBox(height:24),
                  const SDashedLine(color:AppColors.borderBasePrimary),
                  const SizedBox(height:20),
                  Row(mainAxisAlignment:MainAxisAlignment.start,children:[Text('Informasi Tambahan',style: darkText.copyWith(fontSize:14,fontWeight:FontWeight.w600))]),
                  const SizedBox(height:8),
                  Container(
                    padding:const EdgeInsets.all(8),
                    decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),border:Border.all(color:AppColors.borderBasePrimary)),
                    child:Row(children:[
                      const Padding(padding:EdgeInsets.all(12),child:Icon(Icons.info_outline)),
                      const SizedBox(width:12),
                      Expanded(child:Text(effectiveNote,style:darkText.copyWith(color:AppColors.textBasePrimary,fontSize:14,fontWeight:FontWeight.w400)))
                    ])
                  )
                ]
              ])
            )
          )
        ),
        const SizedBox(height:16),
        SButton(
          label:'Kembali',
          buttonStyle:secondaryStyleButton,
          textStyle:darkText.copyWith(fontSize:14,fontWeight:FontWeight.w400),
          prefixIcon:const Icon(Icons.arrow_back_rounded,size:14,color:AppColors.iconBasePrimary),
          onPressed:(){Navigator.pop(context,true);}
        )
      ])
    );
  }
  @override
  FreeVisitDetailState get initialData=>FreeVisitDetailInitial();
}
