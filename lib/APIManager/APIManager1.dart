import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http1;
import 'package:http/http.dart';
import 'package:http/io_client.dart';
import 'package:http_parser/http_parser.dart';
import 'package:tirestorage/APIManager/ModelManager.dart';
import 'package:tirestorage/APIManager/SharedPrefrence.dart';
import 'package:tirestorage/Global/Constant.dart';

import '../Dialog/CustomeRetryDialog.dart';

class APIManager {
  static final APIManager _singleton = APIManager._internal();

  factory APIManager() => _singleton;

  APIManager._internal();

  String? domainURL;

  static APIManager get shared => _singleton;

  Future login(
    BuildContext context,
    String email,
    String password,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    domainURL =
        await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      Map<String, String>? header = {
        "Accept": "application/json",
      };

      Map<String, String>? body = {
        "email": email,
        "password": password,
      };

      // print("${ModelManager.domainURL}api/authentication/login");
      var res = await http
          .post(
            Uri.parse("${domainURL}api/authentication/login"),
            headers: header,
            body: body,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      print(res.statusCode);
      print('kkk');

      if (res.statusCode == 200) {
        Map<String, dynamic> body = jsonDecode(res.body);
        print(body);
        var key = body['key'];
        SharedPrefrenceModel.setData(
            ModelManager.shared.appUserKey, key.toString());
      }
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await login(
          context,
          email,
          password,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await login(
          context,
          email,
          password,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await login(
          context,
          email,
          password,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await login(
          context,
          email,
          password,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future addCustomer(
    BuildContext context,
    String first_name,
    last_name,
    contactno,
    email,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      Map<String, String>? body = {
        "first_name": first_name,
        "last_name": last_name,
        "contact_number": contactno,
        "email_address": email,
      };
      var res = await http
          .post(
            Uri.parse("${domainURL}api/v1/storage/customer"),
            headers: header,
            body: body,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await addCustomer(
          context,
          first_name,
          last_name,
          contactno,
          email,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await addCustomer(
          context,
          first_name,
          last_name,
          contactno,
          email,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await addCustomer(
          context,
          first_name,
          last_name,
          contactno,
          email,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await addCustomer(
          context,
          first_name,
          last_name,
          contactno,
          email,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future addLocation(
    BuildContext context,
    String location_name,
    location_code,
    location_des,
    int sto_isAvailable,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      Map<String, String>? body = {
        "sto_name": location_name,
        "sto_code": location_code,
        "sto_description": location_des,
        "sto_isAvailable": sto_isAvailable.toString(),
      };
      var res = await http
          .post(
            Uri.parse("${domainURL}api/v1/storage/location"),
            headers: header,
            body: body,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await addLocation(
          context,
          location_name,
          location_code,
          location_des,
          sto_isAvailable,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await addLocation(
          context,
          location_name,
          location_code,
          location_des,
          sto_isAvailable,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await addLocation(
          context,
          location_name,
          location_code,
          location_des,
          sto_isAvailable,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await addLocation(
          context,
          location_name,
          location_code,
          location_des,
          sto_isAvailable,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future getCustomer(
    BuildContext context,
    String search,
    int page,
    String view_type,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      print(
          "${domainURL}api/v1/storage/customer?search=$search&page=$page&viewType=$view_type");
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/customer?search=$search&page=$page&viewType=$view_type",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getCustomer(
          context,
          search,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getCustomer(
          context,
          search,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getCustomer(
          context,
          search,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getCustomer(
          context,
          search,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future deleteCustomer(
    BuildContext context,
    String customerId,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      var res;
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      print(userKey);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .delete(
            Uri.parse("${domainURL}api/v1/storage/customer/$customerId"),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await deleteCustomer(
          context,
          customerId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await deleteCustomer(
          context,
          customerId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await deleteCustomer(
          context,
          customerId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await deleteCustomer(
          context,
          customerId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
    //}
  }

  Future updateCustomer(
    BuildContext context,
    int customerId,
    String first_name,
    last_name,
    contactno,
    email,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      var res;
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      Map<String, String>? body = {
        "first_name": first_name,
        "last_name": last_name,
        "contact_number": contactno,
        "email_address": email,
      };
      print(body);
      print("${domainURL}api/v1/storage/customer/$customerId");
      res = await http
          .put(
            Uri.parse(
              "${domainURL}api/v1/storage/customer/$customerId",
            ),
            headers: header,
            body: body,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await updateCustomer(
          context,
          customerId,
          first_name,
          last_name,
          contactno,
          email,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await updateCustomer(
          context,
          customerId,
          first_name,
          last_name,
          contactno,
          email,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await updateCustomer(
          context,
          customerId,
          first_name,
          last_name,
          contactno,
          email,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await updateCustomer(
          context,
          customerId,
          first_name,
          last_name,
          contactno,
          email,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
    // }
  }

  Future getLocation(
    BuildContext context,
    String search_text,
    int page,
    String view_type,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      print(
          "${domainURL}api/v1/storage/location?search=$search_text&page=$page&viewType=$view_type");
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/location?search=$search_text&page=$page&viewType=$view_type",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getLocation(
          context,
          search_text,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getLocation(
          context,
          search_text,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getLocation(
          context,
          search_text,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getLocation(
          context,
          search_text,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future deleteLocation(
    BuildContext context,
    String locationId,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      var res;
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      print(userKey);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .delete(
            Uri.parse("${domainURL}api/v1/storage/location/$locationId"),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await deleteLocation(
          context,
          locationId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await deleteLocation(
          context,
          locationId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await deleteLocation(
          context,
          locationId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await deleteLocation(
          context,
          locationId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
    //}
  }

  Future updateLocation(
    BuildContext context,
    int location_id,
    String location_name,
    location_code,
    location_des,
    int sto_isAvailable,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      var res;
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      Map<String, String>? body = {
        "sto_name": location_name,
        "sto_code": location_code,
        "sto_description": location_des,
        "sto_isAvailable": sto_isAvailable.toString(),
      };
      print(body);
      print("${domainURL}api/v1/storage/location/$location_id");
      res = await http
          .put(
            Uri.parse(
              "${domainURL}api/v1/storage/location/$location_id",
            ),
            headers: header,
            body: body,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await updateLocation(
          context,
          location_id,
          location_name,
          location_code,
          location_des,
          sto_isAvailable,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await updateLocation(
          context,
          location_id,
          location_name,
          location_code,
          location_des,
          sto_isAvailable,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await updateLocation(
          context,
          location_id,
          location_name,
          location_code,
          location_des,
          sto_isAvailable,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await updateLocation(
          context,
          location_id,
          location_name,
          location_code,
          location_des,
          sto_isAvailable,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
    // }
  }

  Future TireSizeplit(BuildContext context, String size) async {
    domainURL =
        await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
    final ioc = HttpClient();
    ioc.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    final http = IOClient(ioc);

    var userKey =
        await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);

    Map<String, String>? header = {
      "Accept": "application/json",
      "Authorization": "Bearer $userKey",
    };
    Map<String, String>? body = {
      "size": size,
    };
    Uri uri =
        Uri.parse("${domainURL}api/v1/products/extract-tire-size?size=$size");
    print("${domainURL}api/v1/products/extract-tire-size?size=$size");
    var res = await http.get(uri, headers: header);

    return res;
  }

  Future addTire(
    BuildContext context,
    String brand,
    model,
    tire_width,
    tire_aspect_ratio,
    tire_diameter,
    tire_thread_depth,
    tin,
    vehicle,
    qty,
    customer_id,
    location_id,
    size,
    List<File>? img0,


      Function() onLoading,
      Function() onCompleted,
      Function(StreamedResponse?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      Map<String, String>? body = {
        "brand": brand,
        "model": model,
        "tire_width": tire_width,
        "tire_aspect_ratio": tire_aspect_ratio,
        "tire_diameter": tire_diameter,
        "tire_thread_depth": tire_thread_depth,
        "tin": tin,
        "vehicle": vehicle,
        "qty": qty,
        "customer_id": customer_id,
        "location_id": location_id,
        "tire_size": size,
      };
      var res = await http1.MultipartRequest(
        "POST",
        Uri.parse("${domainURL}api/v1/storage/tire"),
      );
      /*var res = await http.post(
            Uri.parse("${domainURL}api/v1/storage/tire"),
            headers: header,
            body: body,
          );
          if (res.statusCode == 200) {
            Map<String, dynamic> body = jsonDecode(res.body);
          }*/
      res.headers.addAll(header);
      res.fields.addAll(body);

      if (img0 != null) {
        for (var i = 0; i < img0.length; i++) {
          res.files.add(
            await http1.MultipartFile.fromPath(
              "image$i",
              img0[i].path,
              contentType: MediaType('image', 'jpeg'),
            ),
          );
        }
      }

      http1.StreamedResponse response = await res.send();
      onCompleted();
      onResponse(response);
      return response;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await addTire(
          context,
          brand,
          model,
          tire_width,
          tire_aspect_ratio,
          tire_diameter,
          tire_thread_depth,
          tin,
          vehicle,
          qty,
          customer_id,
          location_id,
          size,
          img0,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await addTire(
          context,
          brand,
          model,
          tire_width,
          tire_aspect_ratio,
          tire_diameter,
          tire_thread_depth,
          tin,
          vehicle,
          qty,
          customer_id,
          location_id,
          size,
          img0,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await addTire(
          context,
          brand,
          model,
          tire_width,
          tire_aspect_ratio,
          tire_diameter,
          tire_thread_depth,
          tin,
          vehicle,
          qty,
          customer_id,
          location_id,
          size,
          img0,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await addTire(
          context,
          brand,
          model,
          tire_width,
          tire_aspect_ratio,
          tire_diameter,
          tire_thread_depth,
          tin,
          vehicle,
          qty,
          customer_id,
          location_id,
          size,
          img0,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future updateTire(
    BuildContext context,
    int tireId,
    String brand,
    model,
    tire_width,
    tire_aspect_ratio,
    tire_diameter,
    tire_thread_depth,
    tin,
    vehicle,
    qty,
    customer_id,
    location_id,
    size,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      Map<String, String>? body = {
        "brand": brand,
        "model": model,
        "tire_width": tire_width,
        "tire_aspect_ratio": tire_aspect_ratio,
        "tire_diameter": tire_diameter,
        "tire_thread_depth": tire_thread_depth,
        "tin": tin,
        "vehicle": vehicle,
        "qty": qty,
        "customer_id": customer_id,
        "location_id": location_id,
        "tire_size": size,
      };
      var res = await http
          .put(
            Uri.parse("${domainURL}api/v1/storage/tire/$tireId"),
            headers: header,
            body: body,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await updateTire(
          context,
          tireId,
          brand,
          model,
          tire_width,
          tire_aspect_ratio,
          tire_diameter,
          tire_thread_depth,
          tin,
          vehicle,
          qty,
          customer_id,
          location_id,
          size,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await updateTire(
          context,
          tireId,
          brand,
          model,
          tire_width,
          tire_aspect_ratio,
          tire_diameter,
          tire_thread_depth,
          tin,
          vehicle,
          qty,
          customer_id,
          location_id,
          size,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await updateTire(
          context,
          tireId,
          brand,
          model,
          tire_width,
          tire_aspect_ratio,
          tire_diameter,
          tire_thread_depth,
          tin,
          vehicle,
          qty,
          customer_id,
          location_id,
          size,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await updateTire(
          context,
          tireId,
          brand,
          model,
          tire_width,
          tire_aspect_ratio,
          tire_diameter,
          tire_thread_depth,
          tin,
          vehicle,
          qty,
          customer_id,
          location_id,
          size,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future getTire(
    BuildContext context,
    String search_text,
    int page,
    String view_type,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;
      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      print(
          "${domainURL}api/v1/storage/tire?search=$search_text&page=$page&viewType=$view_type");
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/tire?search=$search_text&page=$page&viewType=$view_type",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res); // Pass the response to the callback

      print(res);
      // Null check for the response
      if (res == null) {
        print("res null");
        return;
      }

      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getTire(
          context,
          search_text,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getTire(
          context,
          search_text,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getTire(
          context,
          search_text,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getTire(
          context,
          search_text,
          page,
          view_type,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future getTireWithCustomer(
    BuildContext context,
    String search_text,
    int page,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/list/dashboard-tires?search=$search_text&page=$page",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res); // Pass the respons
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getTireWithCustomer(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getTireWithCustomer(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getTireWithCustomer(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getTireWithCustomer(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future getTireWithOutCustomer(
    BuildContext context,
    String search_text,
    int page,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/list/dashboard-tires?displayType=1&search=$search_text&page=$page",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getTireWithOutCustomer(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getTireWithOutCustomer(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getTireWithOutCustomer(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getTireWithOutCustomer(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future getTireWithlocation(
    BuildContext context,
    String search_text,
    int page,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/list/dashboard-location?search=$search_text&page=$page",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getTireWithlocation(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getTireWithlocation(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getTireWithlocation(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getTireWithlocation(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future getTireWithOutlocation(
    BuildContext context,
    String search_text,
    int page,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      print(
          "${domainURL}api/v1/storage/list/dashboard-location?displayType=1&search=$search_text&page=$page");
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/list/dashboard-location?displayType=1&search=$search_text&page=$page",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getTireWithOutlocation(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getTireWithOutlocation(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getTireWithOutlocation(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getTireWithOutlocation(
          context,
          search_text,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future getTireBymonth(
    BuildContext context,
    String search_text,
    int page,
    String month,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      print(
          "${domainURL}api/v1/dashboard/tire-storage-old-tires?months=$month&search=$search_text&page=$page");
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/dashboard/tire-storage-old-tires?months=$month&search=$search_text&page=$page",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getTireBymonth(
          context,
          search_text,
          page,
          month,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getTireBymonth(
          context,
          search_text,
          page,
          month,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getTireBymonth(
          context,
          search_text,
          page,
          month,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getTireBymonth(
          context,
          search_text,
          page,
          month,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future deleteTire(
    BuildContext context,
    String tireId,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      var res;
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      print(userKey);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      res = await http
          .delete(
            Uri.parse("${domainURL}api/v1/storage/tire/$tireId"),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await deleteTire(
          context,
          tireId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await deleteTire(
          context,
          tireId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await deleteTire(
          context,
          tireId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await deleteTire(
          context,
          tireId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
    //}
  }


  Future addImageForScan(
      BuildContext context,
      File img,
      String mode,
      Function() onLoading,
      Function() onCompleted,
      Function(String?) onResponse,
      ) async {
    onLoading();
    try {
      domainURL =
      await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      var userKey =
      await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);

      print(userKey);
      Map<String, String>? header = {
        "Accept": "application/json",
        "Content-Type": "multipart/form-data",
        "Authorization": "Bearer $userKey",
      };
      /* print(
          "https://ocr.tire-scanner.com/text_segmentation_object_detection_to_json?mode=$mode");
     */ print(
          "${domainURL}api/v1/tire-scanner/text-segmentation/$mode");
      var res = await http1.MultipartRequest(
        "POST",
        //Uri.parse("http://api.tire-scanner.com/img_object_detection_to_json"),
        Uri.parse(
            "${domainURL}api/v1/tire-scanner/text-segmentation/$mode"),
      );
      res.headers.addAll(header);
      res.files.add(
        await http1.MultipartFile.fromPath(
          "file",
          img.path,
        ),
      );

      http1.StreamedResponse response =
      await res.send().timeout(Duration(seconds: 15));
      final respStr = await response.stream.bytesToString();
      print(response.statusCode);

      if (response.statusCode == 200) {
        onCompleted();
        onResponse(respStr);
        return respStr;
      } else {
        onCompleted();
        onResponse(null);
        topMsg(context, "Something went wrong please try again!", 4, true);
      }
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await addImageForScan(
          context,
          img,
          mode,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await addImageForScan(
          context,
          img,
          mode,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await addImageForScan(
          context,
          img,
          mode,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await addImageForScan(
          context,
          img,
          mode,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
    //}
  }

  Future DepthScan(
      BuildContext context,
      File img,
      String mode,
      Function() onLoading,
      Function() onCompleted,
      Function(String?) onResponse,
      ) async {
    onLoading();
    try {
      domainURL =
      await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      var userKey =
      await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);

      print(userKey);
      Map<String, String>? header = {
        "Accept": "application/json",
        "Content-Type": "multipart/form-data",
        "Authorization": "Bearer $userKey",
      };
      print("${domainURL}api/v1/tire-scanner/get-depth");
      var res = await http1.MultipartRequest(
        "POST",
        //Uri.parse("http://api.tire-scanner.com/img_object_detection_to_json"),
        Uri.parse("${domainURL}api/v1/tire-scanner/get-depth"),
      );
      res.headers.addAll(header);
      res.files.add(
        await http1.MultipartFile.fromPath(
          "file",
          img.path,
        ),
      );
      http1.StreamedResponse response =
      await res.send().timeout(Duration(seconds: 15));
      final respStr = await response.stream.bytesToString();
      print(response.statusCode);

      if (response.statusCode == 200) {
        onCompleted();
        onResponse(respStr);
        return respStr;
      } else {
        onCompleted();
        onResponse(null);
        topMsg(context, "Something went wrong please try again!", 4, true);
      }
    } catch (e) {
      print(e);
    }
    //}
  }

  Future getDashboardcount(
    BuildContext context,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/dashboard/tire-storage",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getDashboardcount(
          context,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getDashboardcount(
          context,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getDashboardcount(
          context,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getDashboardcount(
          context,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future TireMoveToCustomer(
    BuildContext context,
    String tire_id,
    customer_id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/tire-action/move/customer?tireId=$tire_id&moveId=$customer_id",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await TireMoveToCustomer(
          context,
          tire_id,
          customer_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await TireMoveToCustomer(
          context,
          tire_id,
          customer_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await TireMoveToCustomer(
          context,
          tire_id,
          customer_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await TireMoveToCustomer(
          context,
          tire_id,
          customer_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future TireMoveToLocation(
    BuildContext context,
    String tire_id,
    location_id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/tire-action/move/location?tireId=$tire_id&moveId=$location_id",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      print(res);
      onCompleted();
      onResponse(res);

      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await TireMoveToLocation(
          context,
          tire_id,
          location_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await TireMoveToLocation(
          context,
          tire_id,
          location_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await TireMoveToLocation(
          context,
          tire_id,
          location_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await TireMoveToLocation(
          context,
          tire_id,
          location_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future TireRemoveFromLocation(
    BuildContext context,
    String tire_id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/tire-action/remove/location?tireId=$tire_id",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await TireRemoveFromLocation(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await TireRemoveFromLocation(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await TireRemoveFromLocation(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await TireRemoveFromLocation(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future TireRemoveFromCustomer(
    BuildContext context,
    String tire_id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };

      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/tire-action/remove/customer?tireId=$tire_id",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await TireRemoveFromCustomer(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await TireRemoveFromCustomer(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await TireRemoveFromCustomer(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await TireRemoveFromCustomer(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future TireDetailById(
    BuildContext context,
    String tire_id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      print("${domainURL}api/v1/storage/tire-action/individual?id=$tire_id");
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/tire-action/individual?id=$tire_id",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await TireDetailById(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await TireDetailById(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await TireDetailById(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await TireDetailById(
          context,
          tire_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future LocationDetailById(
    BuildContext context,
    String location_id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      print(
          "${domainURL}api/v1/storage/location-action/individual-location?locationId=$location_id");
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/location-action/individual-location?locationId=$location_id",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await LocationDetailById(
          context,
          location_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await LocationDetailById(
          context,
          location_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await LocationDetailById(
          context,
          location_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await LocationDetailById(
          context,
          location_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future removeImage(
    BuildContext context,
    String imgId,
    String tire_id,
  ) async {
    domainURL =
        await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
    /*var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.mobile ||
        connectivityResult == ConnectivityResult.wifi) {*/
    final ioc = HttpClient();
    ioc.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    final http = IOClient(ioc);

    var res;
    var userKey =
        await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);

    Map<String, String>? header = {
      "Accept": "application/json",
      "Authorization": "Bearer $userKey",
    };

    Map<String, String>? body = {
      "imageId": imgId,
      "tireId": tire_id,
    };

    res = await http.get(
      Uri.parse(
          "${domainURL}api/v1/storage/tire-action/remove-image?imageId=$imgId&tireId=$tire_id"),
      headers: header,
      //body: body,
    );

    print(res);

    return res;
    //}
  }

  Future setPrimaryImg(
    BuildContext context,
    String imgId,
    String productId,
  ) async {
    domainURL =
        await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
    /*var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.mobile ||
        connectivityResult == ConnectivityResult.wifi) {*/
    final ioc = HttpClient();
    ioc.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    final http = IOClient(ioc);

    var res;
    var userKey =
        await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
    print(userKey);

    Map<String, String>? header = {
      "Accept": "application/json",
      "Authorization": "Bearer $userKey",
    };

    Map<String, String>? body = {
      "imageId": imgId,
      "tireId": productId,
    };
    print(
        "${domainURL}api/v1/storage/tire-action/set-default-image?imageId=$imgId&tireId=$productId");
    res = await http.get(
      Uri.parse(
          "${domainURL}api/v1/storage/tire-action/set-default-image?imageId=$imgId&tireId=$productId"),
      headers: header,
      // body: body,
    );

    print(res);
    return res;
    //}
  }

  Future addImage(
    BuildContext context,
    String productId,
    String productType,
    File img,
  ) async {
    domainURL =
        await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
    /*var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.mobile ||
        connectivityResult == ConnectivityResult.wifi) {*/
    // final ioc = HttpClient();
    // ioc.badCertificateCallback =
    //     (X509Certificate cert, String host, int port) => true;
    //final http = IOClient(ioc);

    var userKey =
        await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
    print(userKey);

    Map<String, String>? header = {
      "Accept": "application/json",
      "Authorization": "Bearer $userKey",
    };

    Map<String, String>? body = {
      "owner_id": productId,
      "product_type": productType,
    };

    var res = await http1.MultipartRequest(
      "POST",
      Uri.parse(
          "${domainURL}api/v1/storage/tire-action/add-new-tire-image?tireId=$productId"),
    );

    res.headers.addAll(header);
    res.fields.addAll(body);

    res.files.add(
      await http1.MultipartFile.fromPath(
        "image",
        img.path,
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    http1.StreamedResponse response = await res.send();

    final respStr = await response.stream.bytesToString();
    print(respStr);

    if (response.statusCode == 200) {
      return respStr;
    }
    //}
  }

  Future CustomerDetailById(
    BuildContext context,
    String customer_id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      print("${domainURL}api/v1/storage/customer-details?userId=$customer_id");
      res = await http
          .get(
            Uri.parse(
              "${domainURL}api/v1/storage/customer-details?userId=$customer_id",
            ),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await CustomerDetailById(
          context,
          customer_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await CustomerDetailById(
          context,
          customer_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await CustomerDetailById(
          context,
          customer_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await CustomerDetailById(
          context,
          customer_id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future restoreCustomer(
    BuildContext context,
    String customerId,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
          await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      var res;
      var userKey =
          await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      print(userKey);

      Map<String, String>? header = {
        "Accept": "application/json",
        "Authorization": "Bearer $userKey",
      };
      print("${domainURL}api/v1/storage/customer-action/restore/$customerId");
      res = await http
          .put(
            Uri.parse(
                "${domainURL}api/v1/storage/customer-action/restore/$customerId"),
            headers: header,
          )
          .timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await restoreCustomer(
          context,
          customerId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await restoreCustomer(
          context,
          customerId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await restoreCustomer(
          context,
          customerId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await restoreCustomer(
          context,
          customerId,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
    //}
  }

  Future restoreLocation(
    BuildContext context,
    String id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
              await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      var res;
      var userKey =
              await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      print(userKey);

      Map<String, String>? header = {
            "Accept": "application/json",
            "Authorization": "Bearer $userKey",
          };
      print("${domainURL}api/v1/storage/location-action/restore/$id");
      res = await http.put(
            Uri.parse("${domainURL}api/v1/storage/location-action/restore/$id"),
            headers: header,
          ).timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await restoreLocation(
          context,
          id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await restoreLocation(
          context,
          id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await restoreLocation(
          context,
          id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await restoreLocation(
          context,
          id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future restoreTire(
    BuildContext context,
    String id,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      domainURL =
              await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);
      final ioc = HttpClient();
      ioc.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);

      var res;
      var userKey =
              await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      print(userKey);

      Map<String, String>? header = {
            "Accept": "application/json",
            "Authorization": "Bearer $userKey",
          };
      print("${domainURL}api/v1/storage/tire-action/restore/$id");
      res = await http.put(
            Uri.parse("${domainURL}api/v1/storage/tire-action/restore/$id"),
            headers: header,
          ).timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await restoreTire(
          context,
          id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await restoreTire(
          context,
          id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await restoreTire(
          context,
          id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await restoreTire(
          context,
          id,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }

  Future getHistory(
    BuildContext context,
    String search,
    int page,
    Function() onLoading,
    Function() onCompleted,
    Function(Response?) onResponse,
  ) async {
    onLoading();
    try {
      final ioc = HttpClient();
      ioc.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
      final http = IOClient(ioc);
      var userKey =
              await SharedPrefrenceModel.getData(ModelManager.shared.appUserKey);
      domainURL =
              await SharedPrefrenceModel.getData(ModelManager.shared.domainURL);

      var res;

      Map<String, String>? header = {
            "Accept": "application/json",
            "Authorization": "Bearer $userKey",
          };

      print(
              "${domainURL}api/v1/storage/user-action-history?pageLimit=50&remarks=$search&page=$page");
      res = await http.get(
            Uri.parse(
              "${domainURL}api/v1/storage/user-action-history?pageLimit=50&remarks=$search&page=$page",
            ),
            headers: header,
          ).timeout(Duration(seconds: 15));
      onCompleted();
      onResponse(res);
      return res;
    } on SocketException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Network Issue',
        message: 'No internet connection. Would you like to retry?',
      );
      if (retry) {
        await getHistory(
          context,
          search,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on TimeoutException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Timeout',
        message: 'Timeout. Would you like to retry?',
      );

      if (retry) {
        await getHistory(
          context,
          search,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } on http1.ClientException catch (_) {
      onCompleted();
      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );
      if (retry) {
        await getHistory(
          context,
          search,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    } catch (e) {
      onCompleted();
      print('bk Unknown error: $e');
      print('bk ClientException');

      bool retry = await showCustomRetryDialog(
        context: context,
        title: 'Error',
        message: 'Something went wrong. Would you like to retry?',
      );

      if (retry) {
        await getHistory(
          context,
          search,
          page,
          onLoading,
          onCompleted,
          onResponse,
        );
      } else {
        onResponse(null); // Pass null if the user does not retry
      }
    }
  }
}
