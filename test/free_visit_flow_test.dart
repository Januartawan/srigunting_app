import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiwi/kiwi.dart';
import 'package:srigunting_app/src/domain/free_visit.dart';
import 'package:srigunting_app/src/domain/guide.dart';
import 'package:srigunting_app/src/domain/notification.dart';
import 'package:srigunting_app/src/domain/pagination.dart';
import 'package:srigunting_app/src/domain/transaction.dart';
import 'package:srigunting_app/src/infrastructure/components/atoms/qr_code/qr_code.dart';
import 'package:srigunting_app/src/infrastructure/constant/notification_text.dart';
import 'package:srigunting_app/src/infrastructure/services/local_storage/local_storage_repository.dart';
import 'package:srigunting_app/src/repository/free_visit_detail_repository.dart';
import 'package:srigunting_app/src/repository/guide_repository.dart';
import 'package:srigunting_app/src/repository/notification_repository.dart';
import 'package:srigunting_app/src/repository/pagination.dart';
import 'package:srigunting_app/src/repository/request/free_ticket_request.dart';
import 'package:srigunting_app/src/repository/request/register_request.dart';
import 'package:srigunting_app/src/repository/rest/tool/result.dart';
import 'package:srigunting_app/src/repository/reward_repository.dart';
import 'package:srigunting_app/src/domain/balance.dart';
import 'package:srigunting_app/src/domain/reward.dart';
import 'package:srigunting_app/src/routing/routing_constant.dart';
import 'package:srigunting_app/src/ui/app/free_ticket_detail/bloc/free_ticket_detail_bloc.dart';
import 'package:srigunting_app/src/ui/app/free_ticket_detail/free_ticket_detail_screen.dart';
import 'package:srigunting_app/src/ui/app/free_ticket_use/bloc/free_ticket_use_bloc.dart';
import 'package:srigunting_app/src/ui/app/free_ticket_use/free_ticket_use_screen.dart';
import 'package:srigunting_app/src/ui/app/free_visit_detail/bloc/free_visit_detail_bloc.dart';
import 'package:srigunting_app/src/ui/app/free_visit_detail/free_visit_detail_screen.dart';
import 'package:srigunting_app/src/ui/app/notification/bloc/notification_bloc.dart';
import 'package:srigunting_app/src/ui/app/notification/notification_screen.dart';
class _FakeLocalStorage implements LocalStorageRepository{
  final Map<String,String> data;
  _FakeLocalStorage([Map<String,String>? initial]):data=initial??{};
  @override
  Future<void> delete(String key)async=>data.remove(key);
  @override
  Future<void> deleteAll()async=>data.clear();
  @override
  Future<String?> read(String key)async=>data[key];
  @override
  Future<void> write(String key,String value)async=>data[key]=value;
}
class _FakeGuideRepo implements GuideRepository{
  @override
  Future<Result<Guide>> detailAccountSrigunting()async=>Result.success(Guide(guideCode:'G1-028032',name:'Ketut'));
  @override
  Future<Result<Guide>> showGuide()async=>Result.success(Guide(guideCode:'G1-028032'));
  @override
  Future<Result> updateGuide(RegisterRequest payload)async=>Result.success(null);
}
class _FakeFreeVisitDetailRepo implements FreeVisitDetailRepository{
  Result<FreeVisit> result=Result.success(FreeVisit(dateVisit:'2026-12-20',adult:'2',child:'1',note:'Datang sebelum jam 15.00 WITA'));
  @override
  Future<Result<FreeVisit>> showFreeVisitDetail()async=>result;
}
class _FakeNotificationRepo implements NotificationRepository{
  @override
  Future<Result<Pagination<NotificationApp>>> fetchNotification(PaginationRequest request)async{return Result.success(Pagination<NotificationApp>([NotificationApp(slug:'free-visit-1',description:'You successfully claimed free visit',date:'2026-12-10 10:00',read:0)],page:1,limit:10,totalRows:1));}
  @override
  Future<Result<NotificationApp>> showNotification(String slug)async=>Result.success(NotificationApp());
  @override
  Future<Result<FreeVisit>> showNotificationFreeVisit(String slug)async=>Result.success(FreeVisit(dateVisit:'2026-12-20',adult:'2',child:'1'));
  @override
  Future<Result<Transaction>> showNotificationTransaction(String slug)async=>Result.success(Transaction());
}
class _FakeRewardRepo implements RewardRepository{
  @override
  Future<Result<List<Transaction>>> fetchPointHistory()async=>Result.success([]);
  @override
  Future<Result<Pagination<Transaction>>> fetchPointHistoryPaginated(PaginationRequest request)async=>Result.success(Pagination<Transaction>([]));
  @override
  Future<Result<List<Reward>>> fetchReward()async=>Result.success([]);
  @override
  Future<Result<FreeVisit>> showFreeVisit()async=>Result.success(FreeVisit());
  @override
  Future<Result<Balance>> showPointDetail()async=>Result.success(Balance());
  @override
  Future<Result<Balance>> showPointReward()async=>Result.success(Balance());
  @override
  Future<Result<Balance>> showPointUndian()async=>Result.success(Balance());
  @override
  Future<Result<Reward>> showReward()async=>Result.success(Reward());
  @override
  Future<Result<FreeVisit>> useFreeTicket(FreeTicketRequest request)async=>Result.success(FreeVisit());
}
void main(){
  setUp((){KiwiContainer().clear();});
  tearDown((){KiwiContainer().clear();});
  test('localizeNotificationText translates free visit claim message',(){
    expect(localizeNotificationText('You successfully claimed free visit'),'Anda berhasil mengklaim tiket kunjungan gratis');
    expect(localizeNotificationText('Komisi berhasil diklaim'),'Komisi berhasil diklaim');
  });
  test('FreeVisit.fromMap supports date_book, date_visit fallback and null pax',(){
    final visit=FreeVisit.fromMap({'date_book':'2026-12-25','visit_date':'2026-12-20','adult':null,'child':2});
    expect(visit.dateBook,'2026-12-25');
    expect(visit.dateVisit,'2026-12-20');
    expect(visit.adult,isNull);
    expect(visit.child,'2');
  });
  test('FreeVisitDetailBloc still provides guideCode when API fails',()async{
    final detailRepo=_FakeFreeVisitDetailRepo() ..result=Result.error(DioExceptionType.badResponse,404,'Not found');
    final storage=_FakeLocalStorage({LocalStorageKey.GUIDE_CODE:'G1-028032'});
    final bloc=FreeVisitDetailBloc(detailRepo,storage,_FakeGuideRepo());
    final states=<FreeVisitDetailState>[];
    final sub=bloc.stream.listen(states.add);
    bloc.pushEvent(FreeVisitDetailInitialEvent());
    await Future<void>.delayed(const Duration(milliseconds:50));
    final loaded=states.whereType<FreeVisitDetailLoaded>().last;
    expect(loaded.guideCode,'G1-028032');
    await sub.cancel();
    await bloc.close();
  });
  testWidgets('FreeTicketUseScreen uses Tanggal Kedatangan label and hint',(WidgetTester tester)async{
    KiwiContainer().registerFactory((_)=>FreeTicketUseBloc(_FakeRewardRepo()));
    await tester.pumpWidget(const MaterialApp(home:FreeTicketUseScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Tanggal Kedatangan'),findsWidgets);
    expect(find.text('Tanggal Booking'),findsNothing);
    final field=tester.widget<TextField>(find.byType(TextField).last);
    expect(field.decoration?.hintText,'Tanggal Kedatangan');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets('FreeTicketDetailScreen displays structured arrival info',(WidgetTester tester)async{
    final storage=_FakeLocalStorage({LocalStorageKey.GUIDE_CODE:'G1-028032'});
    KiwiContainer().registerFactory((_)=>FreeTicketDetailBloc(storage));
    await tester.pumpWidget(MaterialApp(home:FreeTicketDetailScreen(freeVisit:FreeVisit(dateVisit:'2026-12-20',adult:'2',child:'1'))));
    await tester.pumpAndSettle();
    expect(find.text('Tanggal Kedatangan'),findsOneWidget);
    expect(find.text('2026-12-20'),findsOneWidget);
    expect(find.text('Jumlah Pengunjung'),findsOneWidget);
    expect(find.text('2 Dewasa, 1 Anak'),findsOneWidget);
    expect(find.byType(SQRCode),findsOneWidget);
  });
  testWidgets('NotificationScreen localizes free visit text, opens FreeVisitDetailScreen with QR and Indonesian text, and pops back cleanly',(WidgetTester tester)async{
    final storage=_FakeLocalStorage({LocalStorageKey.GUIDE_CODE:'G1-028032'});
    final detailRepo=_FakeFreeVisitDetailRepo();
    final notifRepo=_FakeNotificationRepo();
    KiwiContainer() ..registerFactory((_)=>NotificationBloc(notifRepo)) ..registerFactory((_)=>FreeVisitDetailBloc(detailRepo,storage,_FakeGuideRepo()));
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute:(settings){
          if(settings.name==Routing.FREE_VISIT_DETAIL){
            final args=settings.arguments as Map?;
            return MaterialPageRoute(builder:(_)=>FreeVisitDetailScreen(dataFreevisit:(args?['free_visit'] as FreeVisit?)??FreeVisit()));
          }
          return MaterialPageRoute(builder:(_)=>const NotificationScreen());
        },
        home:const NotificationScreen()
      )
    );
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi'),findsOneWidget);
    expect(find.text('Anda berhasil mengklaim tiket kunjungan gratis'),findsOneWidget);
    expect(find.text('You successfully claimed free visit'),findsNothing);
    await tester.tap(find.text('Anda berhasil mengklaim tiket kunjungan gratis'));
    await tester.pumpAndSettle();
    expect(find.byType(FreeVisitDetailScreen),findsOneWidget);
    expect(find.text('Detail Kunjungan Gratis'),findsOneWidget);
    expect(find.text('Tiket Kunjungan Gratis'),findsOneWidget);
    expect(find.byType(SQRCode),findsOneWidget);
    expect(find.text('G1-028032'),findsOneWidget);
    expect(find.text('Dewasa'),findsOneWidget);
    expect(find.text('Anak'),findsOneWidget);
    expect(find.text('Tanggal Kedatangan'),findsOneWidget);
    expect(find.text('Minggu, 20 Desember 2026'),findsOneWidget);
    expect(find.text('Informasi Tambahan'),findsOneWidget);
    expect(find.text('Kembali'),findsOneWidget);
    expect(find.text('Free Visit Detail'),findsNothing);
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(FreeVisitDetailScreen),findsNothing);
    expect(find.byType(NotificationScreen),findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  testWidgets('NotificationScreen auto-opens slug from arguments and allows popping back',(WidgetTester tester)async{
    final storage=_FakeLocalStorage({LocalStorageKey.GUIDE_CODE:'G1-028032'});
    final detailRepo=_FakeFreeVisitDetailRepo();
    final notifRepo=_FakeNotificationRepo();
    KiwiContainer()..registerFactory((_)=>NotificationBloc(notifRepo))..registerFactory((_)=>FreeVisitDetailBloc(detailRepo,storage,_FakeGuideRepo()));
    await tester.pumpWidget(
      MaterialApp(
        onGenerateInitialRoutes:(initialRoute)=>[
          MaterialPageRoute(
            settings:const RouteSettings(name:Routing.NOTIFICATION,arguments:{'slug':'free-visit-1'}),
            builder:(_)=>const NotificationScreen(),
          ),
        ],
        onGenerateRoute:(settings){
          if(settings.name==Routing.FREE_VISIT_DETAIL){
            final args=settings.arguments as Map?;
            return MaterialPageRoute(builder:(_)=>FreeVisitDetailScreen(dataFreevisit:(args?['free_visit'] as FreeVisit?)??FreeVisit()));
          }
          return null;
        }
      )
    );
    await tester.pumpAndSettle();
    expect(find.byType(FreeVisitDetailScreen),findsOneWidget);
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(FreeVisitDetailScreen),findsNothing);
    expect(find.byType(NotificationScreen),findsOneWidget);
  });
}
