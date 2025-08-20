import 'dart:io';

class ScanProductModel {
  int? id;
  String? brand;
  String? model;
  String? size;
  String? tin;
  String? manufacture_date;
  String? measureTreadDepth;
  String? service_rating;
  File? file;

  ScanProductModel(
      {this.id,
        this.brand,
        this.model,
        this.size,
        this.tin,
        this.manufacture_date,
        this.measureTreadDepth,
        this.service_rating,
        this.file
      });

  ScanProductModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    brand = json['brand'];
    model = json['model'];
    size = json['size'];
    tin = json['tin'];
    measureTreadDepth = json['measureTreadDepth'];
    manufacture_date = json['manufacture_date'];
    service_rating = json['service_rating'];
    file = json['file'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['brand'] = brand;
    data['model'] = model;
    data['size'] = size;
    data['measureTreadDepth'] = measureTreadDepth;
    data['manufacture_date'] = manufacture_date;
    data['service_rating'] = service_rating;
    data['file'] = file;
    return data;
  }
}
