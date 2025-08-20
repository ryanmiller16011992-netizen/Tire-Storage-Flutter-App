class LocationModel {
  int? id;
  String? location_name;
  String? location_code;
  String? location_des;
  String? location_isAvailable;
  String? totalItems;

  LocationModel({
    this.id,
    this.location_name,
    this.location_code,
    this.location_des,
    this.location_isAvailable,
    this.totalItems,
  });

  LocationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    location_name = json['sto_name'] != null ? json['sto_name'].toString() : "";
    location_code =json['sto_code'] != null ? json['sto_code'].toString() : "";
    location_des =json['sto_description'] != null ? json['sto_description'].toString() : "";
    location_isAvailable =json['sto_isAvailable'] != null ? json['sto_isAvailable'].toString() : "";
    totalItems =json['totalItems'] != null ? json['totalItems'].toString() : "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;

    return data;
  }
}
