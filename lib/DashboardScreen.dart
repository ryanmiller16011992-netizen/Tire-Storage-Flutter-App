import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:new_version_plus/new_version_plus.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/APIManager/ModelManager.dart';
import 'package:tirestorage/APIManager/SharedPrefrence.dart';
import 'package:tirestorage/AddData/CustomerAddScreen.dart';
import 'package:tirestorage/AddData/TireAddScreen.dart';
import 'package:tirestorage/CustomerListScreen.dart';
import 'package:tirestorage/DashboradStatusScreen.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/LocationDetailScreen.dart';
import 'package:tirestorage/LocationManagerListScreen.dart';
import 'package:tirestorage/LoginScreen.dart';
import 'package:tirestorage/TireDetailScreen.dart';
import 'package:tirestorage/TireInventoryScreen.dart';

import 'Dialog/UpdateDialog.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final newVersion = NewVersionPlus();

  checkAppUpdate() async {
    final status = await newVersion.getVersionStatus();
    if (status != null) {
      if (status.canUpdate) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => UpdateDialog(newVersion: newVersion),
        );
      }
    }}
  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  _screenviewevent(String screenClass, String screenName) async {
    await analytics.logScreenView(
        screenClass: screenClass,
        screenName:screenName
    );
  }
  _sendAnalyticsEvent(String eventName, String eventValue) async {
    await analytics.logEvent(
      name: eventName,
      parameters: <String, Object>{
        'event_name': eventName,
        'event_value': eventValue,
      },
    );
  }

  @override
  void initState() {
    _screenviewevent("DashboardScreen", "DashboardScreen");
    //_callGetUser();
    checkAppUpdate();
    // TODO: implement initState
    super.initState();

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          centerTitle: true,
          elevation: 0,
          title: Text(
            "Dashboard",
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black),
          ),
          backgroundColor: Colors.transparent),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        _sendAnalyticsEvent("StorageOverview_clicked", "StorageOverview_clicked");
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => DashboardStatusScreen()));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2 - 20,
                          //  height: 70,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.dashboard_sharp,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Storage Overview",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        _sendAnalyticsEvent("ScanBarcode_clicked", "ScanBarcode_clicked");

                        var res = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SimpleBarcodeScannerPage(

                              ),
                            ));

                        setState(() {
                          print("bracccc");
                          print(res);
                          if (res is String && res != "-1") {
                            var result = res;
                            var parts = result.split('/');
                            var type = parts[0].trim();

                            print(result);
                            if(type=="location") {
                              var locationid = parts[1].trim();
                              print("locatio id" + locationid.toString());
                              //topMsg(context, result.toString()+" Location code", 4, false);
                              _sendAnalyticsEvent("LocationBarcodeScanned", "LocationBarcodeScanned");
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          LocationDetailScreen(
                                            id: locationid,
                                          )));
                            }else if(type=="tire"){
                              var tire_id = parts[1].trim();
                              print("tire_id " + tire_id.toString());
                              _sendAnalyticsEvent("TireBarcodeScanned", "TireBarcodeScanned");

                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          TireDetailScreen(
                                            id: tire_id,
                                          )));
                            }else{
                              topMsg(context, "Something went wrong", 2, true);
                            }
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2 - 20,

                          //  height: 70,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.document_scanner_outlined,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Scan Barcode",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  // crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        _sendAnalyticsEvent("TiresInStorage_clicked", "TiresInStorage_clicked");

                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => TireInventoryScreen(type: "0",)));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2 - 20,

                          //  height: 70,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inventory_outlined,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Tires In Storage",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        _sendAnalyticsEvent("CustomerList_clicked", "CustomerList_clicked");

                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => CustomerListScreen()));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2 - 20,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(
                                10)), /* border: Border.all(width: 2)*/
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.list_alt_outlined,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Customer List",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    /*InkWell(
                      onTap: () {
                        */
                    /*Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => DepthDetail(
                                  screen_from: "direct",
                                )));*/
                    /*
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(
                                10)), */
                    /* border: Border.all(width: 2)*/
                    /*
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.tire_repair_sharp,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Tire Condition",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),*/
                  ],
                ),
                Row(
                  //crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        _sendAnalyticsEvent("AddTire_clicked", "AddTire_clicked");

                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TireAddScreen(
                                isEdit: false,
                              ),
                            ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2 - 20,

                          //  height: 70,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Add Tire",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        _sendAnalyticsEvent("AddCustomer_clicked", "AddCustomer_clicked");

                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CustomerAddScreen(
                                isEdit: false,
                              ),
                            ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2 - 20,

                          //  height: 70,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_add,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Add Customer",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  //crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        _sendAnalyticsEvent("LocationManager_clicked", "LocationManager_clicked");

                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const LocationManagerListScreen(),
                            ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2 - 20,

                          //  height: 70,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Location Manager",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => CupertinoAlertDialog(
                            title: const Text("Log out?"),
                            content:
                                const Text("Are you sure you want to log out?"),
                            actions: <Widget>[
                              CupertinoDialogAction(
                                isDefaultAction: true,
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text("Cancel"),
                              ),
                              CupertinoDialogAction(
                                textStyle: const TextStyle(color: Colors.red),
                                isDefaultAction: true,
                                onPressed: () async {
                                  Navigator.pop(context);
                                  _sendAnalyticsEvent("Logout_clicked", "Logout_clicked");
                                  SharedPrefrenceModel.removeAllPrefrence();
                                  Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                          builder: (context) => LoginScreen()),
                                      (Route<dynamic> route) =>
                                          false);
                                  /* Navigator.of(context)
                                      .popUntil((route) => route.isFirst);
                                  ModelManager.shared
                                      .setRootView(const LoginScreen());*/
                                  //_callLgout();
                                },
                                child: const Text("Log out"),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width / 2 - 20,
                          height: MediaQuery.of(context).size.width / 2 - 20,

                          //  height: 70,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.logout,
                                size: 70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Logout",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Platform.isIOS
                    ? SizedBox(
                        height: 10,
                      )
                    : Container(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
