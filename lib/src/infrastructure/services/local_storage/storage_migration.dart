import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
const int currentStorageSchemaVersion=2;
Future<void> migrateLocalStorageIfNeeded() async{
  try{
    final prefs=await SharedPreferences.getInstance();
    final savedVersion=prefs.getInt('storage_schema_version')??0;
    if(savedVersion<currentStorageSchemaVersion){
      await prefs.clear();
      const secureStorage=FlutterSecureStorage();
      await secureStorage.deleteAll();
      await prefs.setInt('storage_schema_version',currentStorageSchemaVersion);
      if(kDebugMode){print('Local storage successfully migrated to schema version $currentStorageSchemaVersion');}
    }
  }catch(e){debugPrint('Storage migration warning: $e');}
}
