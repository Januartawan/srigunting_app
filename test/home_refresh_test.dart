import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:srigunting_app/src/domain/balance.dart';
import 'package:srigunting_app/src/domain/free_visit.dart';
import 'package:srigunting_app/src/domain/guide.dart';
import 'package:srigunting_app/src/domain/information.dart';
import 'package:srigunting_app/src/domain/login_response.dart';
import 'package:srigunting_app/src/domain/notification.dart';
import 'package:srigunting_app/src/domain/pagination.dart';
import 'package:srigunting_app/src/domain/pricelist_program.dart';
import 'package:srigunting_app/src/domain/reward.dart';
import 'package:srigunting_app/src/domain/transaction.dart';
import 'package:srigunting_app/src/domain/transaction_detail.dart';
import 'package:srigunting_app/src/infrastructure/services/firebase_messaging_service.dart';
import 'package:srigunting_app/src/infrastructure/services/local_storage/local_storage_repository.dart';
import 'package:srigunting_app/src/repository/auth_repository.dart';
import 'package:srigunting_app/src/repository/balance_repopsitory.dart';
import 'package:srigunting_app/src/repository/guide_repository.dart';
import 'package:srigunting_app/src/repository/information_repository.dart';
import 'package:srigunting_app/src/repository/notification_repository.dart';
import 'package:srigunting_app/src/repository/pagination.dart';
import 'package:srigunting_app/src/repository/request/free_ticket_request.dart';
import 'package:srigunting_app/src/repository/request/register_request.dart';
import 'package:srigunting_app/src/repository/rest/tool/result.dart';
import 'package:srigunting_app/src/repository/reward_repository.dart';
import 'package:srigunting_app/src/ui/app/commision_history/bloc/commision_history_bloc.dart';
import 'package:srigunting_app/src/ui/app/home/bloc/home_bloc.dart';
class _FakeGuideRepository implements GuideRepository{
  @override
  Future<Result<Guide>> detailAccountSrigunting()async=>Result.success(Guide(guideCode:'G1-028032',name:'I Ketut Januartawan'));
  @override
  Future<Result<Guide>> showGuide()async=>Result.success(Guide(guideCode:'G1-028032',name:'I Ketut Januartawan'));
  @override
  Future<Result> updateGuide(RegisterRequest payload)async=>Result.success(null);
}
class _FakeBalanceRepository implements BalanceRepopsitory{
  Result<Balance> balanceResult=Result.success(Balance(balance:0));
  Result<Pagination<Transaction>> historyResult=Result.success(Pagination<Transaction>([],page:1,totalRows:0));
  @override
  Future<Result<Balance>> showBalance()async=>balanceResult;
  @override
  Future<Result<Pagination<Transaction>>> fetchHistoryTransaction(PaginationRequest request)async=>historyResult;
  @override
  Future<Result> showDetail()async=>Result.success(null);
  @override
  Future<Result<TransactionDetail>> showTransactionDetail(String trxCode)async=>Result.success(TransactionDetail());
}
class _FakeRewardRepository implements RewardRepository{
  Result<Balance> pointResult=Result.success(Balance(totalPoint:'10'));
  @override
  Future<Result<Balance>> showPointReward()async=>pointResult;
  @override
  Future<Result<Pagination<Transaction>>> fetchPointHistoryPaginated(PaginationRequest request)async=>Result.success(Pagination<Transaction>([]));
  @override
  Future<Result<List<Transaction>>> fetchPointHistory()async=>Result.success([]);
  @override
  Future<Result<List<Reward>>> fetchReward()async=>Result.success([]);
  @override
  Future<Result<FreeVisit>> showFreeVisit()async=>Result.success(FreeVisit());
  @override
  Future<Result<Balance>> showPointDetail()async=>Result.success(Balance());
  @override
  Future<Result<Balance>> showPointUndian()async=>Result.success(Balance());
  @override
  Future<Result<Reward>> showReward()async=>Result.success(Reward());
  @override
  Future<Result<FreeVisit>> useFreeTicket(FreeTicketRequest request)async=>Result.success(FreeVisit());
}
class _FakeInformationRepository implements InformationRepository{
  @override
  Future<Result<Pagination<Information>>> fetchInformation(PaginationRequest request)async=>Result.success(Pagination<Information>([]));
  @override
  Future<Result<List<PricelistProgram>>> fetchPricelistProgram()async=>Result.success([]);
  @override
  Future<Result<List<String>>> fetchFlowSusukImages()async=>Result.success([]);
  @override
  Future<Result<List<String>>> fetchPricelistProgramDetail(String media)async=>Result.success([]);
  @override
  Future<Result<List<String>>> fetchSkemaSusukImages()async=>Result.success([]);
  @override
  Future<Result<Information>> showInformation(String slug)async=>Result.success(Information());
}
class _FakeNotificationRepository implements NotificationRepository{
  Result<Pagination<NotificationApp>> notificationResult=Result.success(Pagination<NotificationApp>([]));
  @override
  Future<Result<Pagination<NotificationApp>>> fetchNotification(PaginationRequest request)async=>notificationResult;
  @override
  Future<Result<NotificationApp>> showNotification(String slug)async=>Result.success(NotificationApp());
  @override
  Future<Result<FreeVisit>> showNotificationFreeVisit(String slug)async=>Result.success(FreeVisit());
  @override
  Future<Result<Transaction>> showNotificationTransaction(String slug)async=>Result.success(Transaction());
}
class _FakeLocalStorageRepository implements LocalStorageRepository{
  final Map<String,String> store={};
  @override
  Future<void> delete(String key)async=>store.remove(key);
  @override
  Future<void> deleteAll()async=>store.clear();
  @override
  Future<String?> read(String key)async=>store[key];
  @override
  Future<void> write(String key,String value) async=>store[key]=value;
}
class _FakeAuthRepository implements AuthRepository{
  @override
  Future<Result<LoginResponse>> login({required String username,required String password})async=>Result.success(LoginResponse());
  @override
  Future<void> loginSuccess()async{}
  @override
  Future<Result> logout()async=>Result.success(null);
  @override
  Future<void> logoutSuccess()async{}
  @override
  Future<Result> register(RegisterRequest payload)async=>Result.success(null);
  @override
  Future<Result> updateDeviceToken({required String deviceToken,required String platform})async=>Result.success(null);
  @override
  Future<Result<Map<String,dynamic>>> checkUpdate({required String platform}) async=>Result.success({'min_build_number':1,'store_url':''});
  @override
  Future<Result> updateEmail({required String email,required String password})async=>Result.success(null);
  @override
  Future<Result> updatePassword({required String newPassword,required String oldPassword})async=>Result.success(null);
  @override
  Future<Result> updateUsername({required String username,required String password})async=>Result.success(null);
}
void main(){
  group('HomeBloc silent refresh',(){
    late _FakeBalanceRepository balanceRepo;
    late _FakeRewardRepository rewardRepo;
    late _FakeNotificationRepository notificationRepo;
    late HomeBloc bloc;
    setUp((){
      balanceRepo=_FakeBalanceRepository();
      rewardRepo=_FakeRewardRepository();
      notificationRepo=_FakeNotificationRepository();
      bloc=HomeBloc(_FakeGuideRepository(),balanceRepo,rewardRepo,_FakeInformationRepository(),_FakeLocalStorageRepository(),notificationRepo,_FakeAuthRepository());
    });
    tearDown(()async{await bloc.close();});
    test('updates balance, point, and unread notification without loading state',()async{
      final emitted=<HomeState>[];
      final sub=bloc.stream.listen(emitted.add);
      bloc.pushEvent(HomeInitialExecute());
      await Future<void>.delayed(const Duration(milliseconds:50));
      expect(emitted.length,2);
      expect(emitted[0],isA<HomeInitialLoading>());
      final initialLoaded=emitted[1] as HomeInitialLoaded;
      expect(initialLoaded.databalance?.balance,0);
      expect(initialLoaded.dataPointReward?.totalPoint,'10');
      expect(initialLoaded.hasUnreadNotification,isFalse);
      emitted.clear();
      balanceRepo.balanceResult=Result.success(Balance(balance:150000));
      rewardRepo.pointResult=Result.success(Balance(totalPoint:'25'));
      notificationRepo.notificationResult=Result.success(Pagination<NotificationApp>([NotificationApp(slug:'n1',read:0)]));
      bloc.pushEvent(HomeSilentRefreshExecute());
      await Future<void>.delayed(const Duration(milliseconds:50));
      expect(emitted.length,1);
      expect(emitted.single,isA<HomeInitialLoaded>());
      final refreshed=emitted.single as HomeInitialLoaded;
      expect(refreshed.dataGuide?.guideCode,'G1-028032');
      expect(refreshed.databalance?.balance,150000);
      expect(refreshed.dataPointReward?.totalPoint,'25');
      expect(refreshed.hasUnreadNotification,isTrue);
      await sub.cancel();
    });
    test('ignores errors silently during HomeSilentRefreshExecute',()async{
      final emitted=<HomeState>[];
      final sub=bloc.stream.listen(emitted.add);
      bloc.pushEvent(HomeInitialExecute());
      await Future<void>.delayed(const Duration(milliseconds:50));
      emitted.clear();
      balanceRepo.balanceResult=Result.error(DioExceptionType.connectionTimeout,500,{'message':'timeout'});
      rewardRepo.pointResult=Result.success(Balance(totalPoint:'30'));
      bloc.pushEvent(HomeSilentRefreshExecute());
      await Future<void>.delayed(const Duration(milliseconds:50));
      expect(emitted.length,1);
      expect(emitted.single,isA<HomeInitialLoaded>());
      final refreshed=emitted.single as HomeInitialLoaded;
      expect(refreshed.databalance?.balance,0);
      expect(refreshed.dataPointReward?.totalPoint,'30');
      await sub.cancel();
    });
    test('does nothing if silent refresh runs before initial load succeeds',()async{
      final emitted=<HomeState>[];
      final sub=bloc.stream.listen(emitted.add);
      bloc.pushEvent(HomeSilentRefreshExecute());
      await Future<void>.delayed(const Duration(milliseconds:50));
      expect(emitted,isEmpty);
      await sub.cancel();
    });
  });
  group('CommisionHistoryBloc silent refresh',(){
    test('updates balance and point without loading shimmer',()async{
      final balanceRepo=_FakeBalanceRepository();
      final rewardRepo=_FakeRewardRepository();
      final bloc=CommisionHistoryBloc(balanceRepo,_FakeGuideRepository(),rewardRepo);
      final emitted=<CommisionHistoryState>[];
      final sub=bloc.stream.listen(emitted.add);
      bloc.pushEvent(CommisionHistoryInitialEvent());
      await Future<void>.delayed(const Duration(milliseconds:50));
      expect(emitted.length,2);
      expect(emitted[1],isA<CommisionInitialLoaded>());
      emitted.clear();
      balanceRepo.balanceResult=Result.success(Balance(balance:75000));
      rewardRepo.pointResult=Result.success(Balance(totalPoint:'18'));
      balanceRepo.historyResult=Result.success(Pagination<Transaction>([Transaction(trxCode:'TRX-001',susuk:75000)],page:1,totalRows:1));
      bloc.pushEvent(CommisionHistorySilentRefreshEvent());
      await Future<void>.delayed(const Duration(milliseconds:50));
      expect(emitted.length,1);
      expect(emitted.single,isA<CommisionBalanceSilentLoaded>());
      final refreshed=emitted.single as CommisionBalanceSilentLoaded;
      expect(refreshed.dataBalance.balance,75000);
      expect(refreshed.dataPointReward.totalPoint,'18');
      expect(refreshed.dataCommissionHistory?.length,1);
      await sub.cancel();
      await bloc.close();
    });
  });
  group('FirebaseMessagingService foreground stream',(){
    test('broadcasts foreground messages to listeners',()async{
      final service=FirebaseMessagingService();
      final received=<RemoteMessage>[];
      final sub=service.onForegroundMessage.listen(received.add);
      service.emitForegroundMessage(const RemoteMessage(messageId:'msg-1'));
      await Future<void>.delayed(Duration.zero);
      expect(received.length,1);
      expect(received.single.messageId,'msg-1');
      await sub.cancel();
    });
  });
}
