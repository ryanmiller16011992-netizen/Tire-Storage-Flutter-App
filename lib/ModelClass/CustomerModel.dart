import 'package:tirestorage/ModelClass/TireModel.dart';

class CustomerModel {
  int? id;
  String? first_name;
  String? last_name;
  String? contact_number;
  String? email_address;
  List<TireModel>? customer_tires;

  CustomerModel({
    this.id,
    this.first_name,
    this.last_name,
    this.contact_number,
    this.email_address,
    this.customer_tires,
  });

  CustomerModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    first_name =
        json['first_name'] != null ? json['first_name'].toString() : "";
    last_name = json['last_name'] != null ? json['last_name'].toString() : "";
    contact_number =
        json['contact_number'] != null ? json['contact_number'].toString() : "";
    email_address =
        json['email_address'] != null ? json['email_address'].toString() : "";
    customer_tires = json.containsKey("customer_tires")? (json['customer_tires'] as List)
        .map((d) => TireModel.fromJson(d))
        .toList():null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['first_name'] = first_name;
    return data;
  }
}
