String localizeNotificationText(String? text){
  if(text==null){return '';}
  final trimmed=text.trim();
  final normalized=trimmed.toLowerCase();
  if(normalized.contains('successfully claimed free visit')){return 'Anda berhasil mengklaim tiket kunjungan gratis';}
  return trimmed;
}
