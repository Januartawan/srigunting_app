class FreeVisit{
  final String? status;
  final String? description;
  final String? note;
  final String? dateVisit;
  final String? dateBook;
  final String? adult;
  final String? child;
  final String? updatedAt;
  FreeVisit({this.status,this.description,this.note,this.dateVisit,this.dateBook,this.adult,this.child,this.updatedAt});
  FreeVisit copyWith({String? status,String? description,String? note,String? dateVisit,String? dateBook,String? adult,String? child,String? updatedAt})=>FreeVisit(
    status:status??this.status,
    description:description??this.description,
    note:note??this.note,
    dateVisit:dateVisit??this.dateVisit,
    dateBook:dateBook??this.dateBook,
    adult:adult??this.adult,
    child:child??this.child,
    updatedAt:updatedAt??this.updatedAt
  );
  static String? _stringOrNull(dynamic value){
    if(value==null){return null;}
    final str=value.toString().trim();
    if(str.isEmpty || str=='null'){return null;}
    return str;
  }
  factory FreeVisit.fromMap(Map<String,dynamic> json)=>FreeVisit(
    status:_stringOrNull(json["status"]),
    description:_stringOrNull(json["description"]),
    note:_stringOrNull(json["note"]),
    dateVisit:_stringOrNull(json["date_visit"]??json["visit_date"]??json["tanggal_kedatangan"]??json["date"]),
    dateBook:_stringOrNull(json["date_book"]??json["booking_date"]??json["date_visit"]??json["visit_date"]??json["tanggal_kedatangan"]??json["date"]),
    adult:_stringOrNull(json["adult"]),
    child:_stringOrNull(json["child"]),
    updatedAt:_stringOrNull(json["updated_at"])
  );
  Map<String,dynamic> toMap()=>{"status":status,"description":description,"note":note,"date_visit":dateVisit,"date_book":dateBook,"adult":adult,"child":child,"updated_at":updatedAt};
}
