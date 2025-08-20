import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ModelManager {
  static final ModelManager _singleton = ModelManager._internal();
  factory ModelManager() => _singleton;
  //static  String domainURL ="https://api.tirecloud.dev/";//""https://api.tirecloud.dev/";
    //  "https://dev.api.tirecloud.com/"; //"https://www.api.tirecloud.com/";

  String? serverURL;
  String appUserKey = "appUserKey";
  String loginSetting = "loginSetting";
  String domainURL="domainURL" ;
  String privacy_policy="https://www.tirecloud.com/privacy-policy" ;
  String terms_of_service="https://www.tirecloud.com/terms-of-service" ;
  String feedback="https://tirecloud.feedbear.com" ;

  ModelManager._internal() {
    //print(domainURL);
    //serverURL = '${domainURL}api/v1/';
  }

  static ModelManager get shared => _singleton;


}
