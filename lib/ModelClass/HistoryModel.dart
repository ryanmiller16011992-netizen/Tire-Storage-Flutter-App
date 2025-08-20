import 'package:intl/intl.dart';

class HistoryModel {
  int? id;
  String? remarks;
  String? created_at;
  String? created_human_date;

  HistoryModel({
    this.id,
    this.remarks,
    this.created_at,
    this.created_human_date,
  });

  HistoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    remarks = json['remarks'] != null ? json['remarks'].toString() : "";
    created_at = json['created_at'] != null ? json['created_at'].toString() : "";
    created_human_date = json['created_human_date'] != null ? json['created_human_date'].toString() : "";
  /*  if (created_at!= "") {
      DateTime parseDate = new DateFormat('yyyy-MM-ddTHH:mm:ssZ','en-US')
          .parse(created_at.toString());
      var inputDate = DateTime.parse(parseDate.toString());
      var outputFormat = DateFormat('dd-MM-yyyy hh:mm:ss');
      created_at = outputFormat.format(inputDate);
    } else {
      created_at = "";
    }*/
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    return data;
  }
}