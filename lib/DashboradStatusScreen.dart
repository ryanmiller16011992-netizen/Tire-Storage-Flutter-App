import 'dart:convert';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/ActionHistory.dart';
import 'package:tirestorage/CustomerListScreen.dart';
import 'package:tirestorage/TireInventoryScreen.dart';

import 'LocationManagerListScreen.dart';

class DashboardStatusScreen extends StatefulWidget {
  const DashboardStatusScreen({super.key});

  @override
  State<DashboardStatusScreen> createState() => _DashboardStatusScreenState();
}

class _DashboardStatusScreenState extends State<DashboardStatusScreen> {
  String available_location = "",
      unavailable_location = "",
      total_customer = "",
      customer_with_tire = "",
      customer_without_tire = "",
      location_with_tire = "",
      location_without_tire = "",
      month = "12",
      month_count = "0";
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
    _screenviewevent("StorageOverViewScreen","StorageOverViewScreen");
    // TODO: implement initState
    super.initState();
    callAPImonth(month);
    callAPI();
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: isLoading,
      progressIndicator: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(
            Colors.black), // Set the loader color to black
      ),
      child: Scaffold(
        appBar: AppBar(
            centerTitle: true,
            elevation: 0,
            title: Text(
              "Storage Overview",
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black),
            ),
            backgroundColor: Colors.transparent),
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                /*Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: InkWell(
                    onTap: (){
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const LocationManagerListScreen(),
                          ));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 10,
                          ),
                          Row(
                            // crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      available_location,
                                      style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.green),
                                    ),
                                    Text(
                                      "Available\nLocation",
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.green),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text(
                                      unavailable_location,
                                      style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.red),
                                    ),
                                    Text(
                                      "Unavailable\nLocation",
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.red),
                                    ),
                                  ],
                                )
                              ]),
                          SizedBox(
                            height: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),*/
                InkWell(
                  onTap: () {
                    _sendAnalyticsEvent("TotalCustomer_clicked", "TotalCustomer_clicked");
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CustomerListScreen(),
                        ));
                  },
                  child: Column(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        // height: 90.0,
                        decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            // color: Colors.blue,
                            border: Border.all(color: Colors.black),
                            borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Total Customers",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.black),
                                ),
                                Text(
                                  total_customer,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                InkWell(
                  onTap: () {
                    _sendAnalyticsEvent("Tireslinkedtocustomer_clicked", "Tireslinkedtocustomer_clicked");

                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TireInventoryScreen(
                            type: "1",
                            title: "Tires Linked to Customers",
                          ),
                        ));
                  },
                  child: Column(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            //color: Colors.green,
                            border: Border.all(color: Colors.black),
                            borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Tires Linked to Customers",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.black),
                                ),
                                Text(
                                  customer_with_tire,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                InkWell(
                  onTap: () {
                    _sendAnalyticsEvent("UnassignedTires_clicked", "UnassignedTires_clicked");

                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TireInventoryScreen(
                            type: "2",
                            title: "Unassigned Tires",
                          ),
                        ));
                  },
                  child: Column(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            //   color: Colors.red,
                            border: Border.all(color: Colors.black),
                            borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Unassigned Tires",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.black),
                                ),
                                Text(
                                  customer_without_tire,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                InkWell(
                  onTap: () {
                    _sendAnalyticsEvent("Tires_with_Recorded_Location_clicked", "Tires_with_Recorded_Location_clicked");

                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TireInventoryScreen(
                            type: "3",
                            title: "Tires with Recorded Location",
                          ),
                        ));
                  },
                  child: Column(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          // color: Colors.green,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          border: Border.all(color: Colors.black, width: 1),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Tires with Recorded Location",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.black),
                                ),
                                Text(
                                  location_with_tire,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                InkWell(
                  onTap: () {
                    _sendAnalyticsEvent("Tires_without_Recorded_Location_clicked", "Tires_without_Recorded_Location_clicked");

                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TireInventoryScreen(
                            type: "4",
                            title: "Tires Without Recorded Location",
                          ),
                        ));
                  },
                  child: Column(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          // color: Colors.red,
                          borderRadius: BorderRadius.all(Radius.circular(10)),

                          border: Border.all(color: Colors.black, width: 1),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Tires Without Recorded Location",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.black),
                                ),
                                Text(
                                  location_without_tire,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                InkWell(
                  onTap: () {
                    _sendAnalyticsEvent("TiresStoredforOver" + month + "Months_clicked", "TiresStoredforOver" + month + "Months_clicked");

                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TireInventoryScreen(
                            type: "5",
                            month: "12",
                            title: "Tires Stored for Over " + month + " Months",
                          ),
                        ));
                  },
                  child: Column(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          // color: Colors.red,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          border: Border.all(color: Colors.black, width: 1),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        left: 10.0, top: 10, bottom: 10),
                                    child: Text(
                                      "Tires Stored for Over " +
                                          month +
                                          " Months",
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.black),
                                    ),
                                  ),
                                  Material(
                                    color: Colors.transparent,
                                    // Ensure the material is transparent
                                    child: InkWell(
                                      onTap: () {
                                        if (month == "12") {
                                          month = "3";
                                        } else if (month == "3") {
                                          month = "6";
                                        } else if (month == "6") {
                                          month = "9";
                                        } else if (month == "9") {
                                          month = "12";
                                        } else {
                                          month = "12";
                                        }
                                        callAPImonth(month);
                                      },
                                      child: Container(
                                        width: 50,
                                        // Larger container size for easier clicking
                                        height: 50,
                                        alignment: Alignment.center,
                                        // Center the image within the container
                                        child: Image.asset(
                                          "assets/refresh.png",
                                          width: 25,
                                          height: 25,
                                          fit: BoxFit.fill,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Text(
                                  month_count,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                InkWell(
                  onTap: () {
                    _sendAnalyticsEvent("ActionHistory_clicked", "ActionHistory_clicked");
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ActionHistory(),
                        ));
                  },
                  child: Column(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          shape: BoxShape.rectangle,
                          // color: Colors.red,
                          borderRadius: BorderRadius.all(Radius.circular(10)),

                          border: Border.all(color: Colors.black, width: 1),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Action History",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.black),
                                ),
                                Text(
                                  "",
                                  style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }

  callAPI() async {
    _updateStatus(true);
    Response res = await APIManager.shared.getDashboardcount(context, () {
      //onLoading
      setState(() {
        _updateStatus(true); // Show loader
      });
    }, () {
      //on completed
      setState(() {
        _updateStatus(false); // Stop loader
      });
    }, (Response? res) {
      if (res!.statusCode == 200) {
        //productarr.addAll(data);
        print(res.statusCode);
        print(res.body);
        Map<String, dynamic> body = jsonDecode(res.body);
        var data = body['data'];
        //  available_location = data['available_location'].toString();
        //  unavailable_location = data['unavailable_location'].toString();
        total_customer = data['total_customers'].toString();
        customer_with_tire = data['with_customer_tires'].toString();
        customer_without_tire = data['without_customer_tires'].toString();
        location_with_tire = data['with_location_tires'].toString();
        location_without_tire = data['without_location_tires'].toString();
      } else {
        Map<String, dynamic> body = jsonDecode(res.body);
        //var data = body['data'];
        print(body['message']);
      }
    });
  }

  callAPImonth(String month) async {
    _updateStatus(true);

    Response res =
        await APIManager.shared.getTireBymonth(context, "", 0, month, () {
      setState(() {
        _updateStatus(true); // Show loader
      });
    }, () {
      //on completed
      setState(() {
        _updateStatus(false); // Stop loader
      });
    }, (Response? res) {
      if (res!.statusCode == 200) {
        print(res.statusCode);
        print(res.body);
        Map<String, dynamic> body = jsonDecode(res.body);
        month_count = body['meta']['total'].toString();
        setState(() {});
      } else {
        Map<String, dynamic> body = jsonDecode(res.body);
        //var data = body['data'];
        print(body['message']);
      }
    });
  }
}
