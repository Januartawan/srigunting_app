import 'package:meta/meta.dart';
import 'package:srigunting_app/src/domain/free_visit.dart';
import 'package:srigunting_app/src/domain/guide.dart';
import 'package:srigunting_app/src/infrastructure/services/local_storage/local_storage_repository.dart';
import 'package:srigunting_app/src/infrastructure/state_management/bloc/bloc_state.dart';
import 'package:srigunting_app/src/infrastructure/state_management/event.dart';
import 'package:srigunting_app/src/infrastructure/state_management/state.dart';
import 'package:srigunting_app/src/repository/free_visit_detail_repository.dart';
import 'package:srigunting_app/src/repository/guide_repository.dart';
import 'package:srigunting_app/src/repository/rest/tool/network_func.dart';
part 'free_visit_detail_event.dart';
part 'free_visit_detail_state.dart';
class FreeVisitDetailBloc extends ABlocManagement<FreeVisitDetailEvent,FreeVisitDetailState>{
  final FreeVisitDetailRepository _freeVisitDetailRepository;
  final LocalStorageRepository _localStorageRepository;
  final GuideRepository _guideRepository;
  FreeVisitDetailBloc(this._freeVisitDetailRepository,this._localStorageRepository,this._guideRepository):super(FreeVisitDetailInitial()){
    on<FreeVisitDetailInitialEvent>((event,emit) async{
      try{
        emit(FreeVisitDetailLoading());
        var guideCode=await _localStorageRepository.read(LocalStorageKey.GUIDE_CODE)??'';
        if(guideCode.isEmpty){
          final guideRes=await _guideRepository.detailAccountSrigunting();
          await responseHandler<Guide>(guideRes,onSuccess:(response){
            guideCode=response?.guideCode??'';
            if(guideCode.isNotEmpty){_localStorageRepository.write(LocalStorageKey.GUIDE_CODE,guideCode);}
          },onError:(_,__,___){});
        }
        emit(FreeVisitDetailLoaded(dataVisit:FreeVisit(),guideCode:guideCode));
        final res=await _freeVisitDetailRepository.showFreeVisitDetail();
        await responseHandler<FreeVisit>(res,onSuccess:(response){emit(FreeVisitDetailLoaded(dataVisit:response??FreeVisit(),guideCode:guideCode));},onError: (_,__,___){});
      }catch(e){emit(FreeVisitDetailError(error:e.toString()));}
    });
  }
}
