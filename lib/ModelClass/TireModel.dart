import 'package:intl/intl.dart';
import 'package:tirestorage/ModelClass/CustomerModel.dart';
import 'package:tirestorage/ModelClass/LocationModel.dart';

class TireModel {
  int? id;
  String? brand;
  String? model;
  String? width;
  String? aspect_ratio;
  String? thread_depth;
  String? diameter;
  String? tin;
  String? vehicle;
  String? qty;
  String? locationId;
  String? location_name;
  String? customerId;
  String? customer_name;
  CustomerModel? customer;
  List<TireHistory>? history=<TireHistory>[];
  LocationModel? location;
  List<ImageList> imageList=<ImageList>[];
  String? image;
  String? location_date;
  String? customer_date;

  TireModel({
    this.id,
    this.brand,
    this.model,
    this.width,
    this.aspect_ratio,
    this.thread_depth,
    this.diameter,
    this.tin,
    this.vehicle,
    this.qty,
    this.locationId,
    this.location_name,
    this.customerId,
    this.customer_name,
    this.customer,
    this.history,
    this.image,
    this.location_date,
    this.customer_date,
  });

  TireModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    brand = json['brand'] != null ? json['brand'].toString() : "";
    model = json['model'] != null ? json['model'].toString() : "";
    width = json['width'] != null ? json['width'].toString() : "";
    aspect_ratio =
        json['aspect_ratio'] != null ? json['aspect_ratio'].toString() : "";
    thread_depth =
        json['thread_depth'] != null ? json['thread_depth'].toString() : "";
    diameter = json['diameter'] != null ? json['diameter'].toString() : "";
    tin = json['tin'] != null ? json['tin'].toString() : "";
    vehicle = json['vehicle'] != null ? json['vehicle'].toString() : "";
    qty = json['qty'] != null ? json['qty'].toString() : "";
    locationId =
        json['location'] != null ? json['location']['id'].toString() : "";
    location_name =
        json['location'] != null ? json['location']['sto_name'].toString() : "";
    location_date = json['location_date'] != null ? json['location_date'].toString() : "";
    if (location_date!= "") {
      DateTime parseDate = new DateFormat("yyyy-MM-dd HH:mm:ss")
          .parse(location_date.toString());
      var inputDate = DateTime.parse(parseDate.toString());
      var outputFormat = DateFormat('dd-MM-yyyy hh:mm:ss');
      location_date = outputFormat.format(inputDate);
    } else {
      location_date = "";
    }
    customer_date = json['customer_date'] != null ? json['customer_date'].toString() : "";
    if (customer_date!= "") {
      DateTime parseDate = new DateFormat("yyyy-MM-dd HH:mm:ss")
          .parse(customer_date.toString());
      var inputDate = DateTime.parse(parseDate.toString());
      var outputFormat = DateFormat('dd-MM-yyyy hh:mm:ss');
      customer_date = outputFormat.format(inputDate);
    } else {
      customer_date = "";
    }
    customerId =json['customer'] != null ? json['customer']['id'].toString() : "";
    customer_name = json['customer'] != null
        ? json['customer']['first_name'].toString() +
            " " +
            json['customer']['last_name']
        : "";
    customer = json['customer'] != null
        ? new CustomerModel.fromJson(json['customer'])
        : null;
    history = json['histories'] != null
        ?  (json['histories'] as List).map((d) => TireHistory.fromJson(d)).toList()
        : null;
    location = json['location'] != null
        ? new LocationModel.fromJson(json['location'])
        : null;
    try {
      if (json.containsKey('images')) {
        List<dynamic> images = json['images'];
        if (images.isNotEmpty) {
          // Always check the length before accessing an index

          //  if (json['images'] != null && json['images'].isNotEmpty) {
          imageList = <ImageList>[];
          json['images'].forEach((v) {
            imageList!.add(ImageList.fromJson(v));
          });
          // }

          if (imageList != null) {
            for (var i = 0; i <= imageList!.length; i++) {
              if (imageList![i].defaultPhoto == 1) {
                image = imageList![i].image;
                break;
              } else {
                image = imageList![0].image;
              }
            }
          } else {
            image = "";
          } // This will only print if there are at least 2 elements
        } else {
          image = "";
          // print("The images list is empty.");
        }
      } else {  image = "";
      imageList = <ImageList>[];}
    } catch (e) {
      print("");
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;

    return data;
  }
}

class ImageList {
  int? id;
  String? image;
  int? ownerId;
  int? defaultPhoto;

  ImageList({this.id, this.image, this.ownerId, this.defaultPhoto});

  ImageList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image_url'];
    ownerId = json['owner_id'];
    defaultPhoto = json['default_photo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['image_url'] = image;
    data['owner_id'] = ownerId;
    data['default_photo'] = defaultPhoto;
    return data;
  }
}

class TireHistory {
  int? id;
  String? storage_tire_id;
  String? history_remarks;
  String? created_at;
  String? created_human_date;

  TireHistory({
    this.id,
    this.storage_tire_id,
    this.history_remarks,
    this.created_at,
    this.created_human_date,
  });

  TireHistory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    storage_tire_id =
    json['storage_tire_id'] != null ? json['storage_tire_id'].toString() : "";
    history_remarks = json['history_remarks'] != null ? json['history_remarks'].toString() : "";
    created_at = json['created_at'] != null ? json['created_at'].toString() : "";
    created_human_date = json['created_human_date'] != null ? json['created_human_date'].toString() : "";

   /* if (created_at!= "") {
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
