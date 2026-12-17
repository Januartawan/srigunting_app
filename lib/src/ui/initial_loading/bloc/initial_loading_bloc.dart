import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:meta/meta.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:srigunting_app/src/infrastructure/services/local_storage/local_storage_repository.dart';
import 'package:srigunting_app/src/infrastructure/state_management/bloc/bloc_state.dart';
import 'package:srigunting_app/src/infrastructure/state_management/event.dart';
import 'package:srigunting_app/src/infrastructure/state_management/state.dart';
import 'package:srigunting_app/src/repository/auth_repository.dart';
import 'package:srigunting_app/src/repository/rest/tool/network_func.dart';
part 'initial_loading_event.dart';
part 'initial_loading_state.dart';
class InitialLoadingBloc extends ABlocManagement<InitialLoadingEvent,InitialLoadingState>{
  final LocalStorageRepository _localStorageRepository;
  final AuthRepository _authRepository;
  InitialLoadingBloc(this._localStorageRepository,this._authRepository):super(InitialLoadingInitial()){
    on<InitialLoadingExecuteEvent>((event,emit) async{
      try{
        String platform=Platform.isIOS?'ios':'android';
        var checkRes=await _authRepository.checkUpdate(platform:platform);
        bool updateRequired=false;
        await responseHandler<Map<String,dynamic>>(checkRes,onSuccess:(data) async{
          if(data!=null && data['min_build_number']!=null){
            int minBuild=int.tryParse(data['min_build_number'].toString())??0;
            PackageInfo packageInfo=await PackageInfo.fromPlatform();
            int currentBuild=int.tryParse(packageInfo.buildNumber)??0;
            if(currentBuild<minBuild){
              String storeUrl=data['store_url']??(Platform.isIOS?'https://apps.apple.com/id/app/srigunting/id6764468471?l=id':'https://play.google.com/store/apps/details?id=com.srigunting.app');
              updateRequired=true;
              emit(InitialForceUpdateRequired(updateUrl:storeUrl));
            }
          }
        },onError:(_,__,___){});
        if(updateRequired){return;}
        var token=await _localStorageRepository.read(LocalStorageKey.AUTH_TOKEN);
        if(token?.isNotEmpty??false){emit(InitialHasToken());}
        else{emit(InitialLogin());}
      }catch(e){emit(InitialLogin());}
    });
  }
}
