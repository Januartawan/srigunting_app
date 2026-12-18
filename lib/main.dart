import 'dart:io';
import 'package:srigunting_app/cmd/android.dart' as android;
import 'package:srigunting_app/cmd/ios.dart' as ios;
void main(){
  if(Platform.isIOS){ios.main();}
  else{android.main();}
}
