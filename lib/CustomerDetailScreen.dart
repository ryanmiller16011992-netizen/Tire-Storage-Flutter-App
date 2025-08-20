import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/AddData/TireAddScreen.dart';
import 'package:tirestorage/ModelClass/CustomerModel.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';
import 'package:tirestorage/TireDetailScreen.dart';

import 'APIManager/APIManager1.dart';
import 'AddData/CustomerAddScreen.dart';
import 'Global/Constant.dart';

class CustomerDetailScreen extends StatefulWidget {
  CustomerModel? data;

  CustomerDetailScreen({Key? key, required this.data}) : super(key: key);

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  List<TireModel> tirearr = [];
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
    _screenviewevent("CustomerDetailScreen", "CustomerDetailScreen");
    // TODO: implement initState
    super.initState();
    _callGetCustomerDetail(widget.data!.id.toString());
    /*  if (widget.data!.customer_tires != null) {
      tirearr.addAll(widget.data!.customer_tires!);
    }*/
  }

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }

  _callDeleteAPI(String tire_id) async {
    _updateStatus(true);
    Response res = await APIManager.shared.deleteTire(context, tire_id, () {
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
      print(res!.statusCode);

      if (res.statusCode == 200) {
        setState(() {
          tirearr.removeWhere((element) => element.id == int.parse(tire_id));
        });
        Map<String, dynamic> body = jsonDecode(res.body);
        if (!mounted) return;

        topMsg(context, body['message'], 4, false);
      } else {
        Map<String, dynamic> body = jsonDecode(res.body);
        if (!mounted) return;
        topMsg(context, body['message'], 4, true);
      }
    });
  }

  CustomerModel? customerData;

  // List<TireModel> tirearr = [];
  _callGetCustomerDetail(String id) async {
    _updateStatus(true);
    Response? res = await APIManager.shared.CustomerDetailById(context, id, () {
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
      print(res?.statusCode);

      if (res?.statusCode == 200) {
        print(res?.statusCode);

        Map<String, dynamic> body = jsonDecode(res!.body);
        var data = body['data'];
        print(data);

        customerData = CustomerModel.fromJson(data);
        if (data['customer_tires'] != null) {
          List<TireModel> product = (data['customer_tires'] as List)
              .map((d) => TireModel.fromJson(d))
              .toList();
          if (product.isNotEmpty) {
            tirearr.clear();
            tirearr.addAll(product);
          }
        }
        setState(() {});
        if (!mounted) return;
      } else {
        if (!mounted) return;

        return topMsg(context, "Unable to retrieve data", 4, true);
      }
    });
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
        backgroundColor: Colors.white,
        appBar: AppBar(
            centerTitle: true,
            elevation: 0,
            iconTheme: const IconThemeData(
              color: Colors.black,
            ),
            title: Text(
              "Customer Detail",
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black),
            ),
            actions: <Widget>[
              IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    Navigator.of(context)
                        .push(MaterialPageRoute(
                            builder: (context) => CustomerAddScreen(
                                  isEdit: true,
                                  data: customerData,
                                )))
                        .then((value) {
                      _callGetCustomerDetail(widget.data!.id.toString());
                    });
                  })
            ],
            backgroundColor: Colors.transparent),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: customerData != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        //   margin: const EdgeInsets.all(10),
                        child: Table(
                          defaultColumnWidth: FixedColumnWidth(
                              MediaQuery.of(context).size.width / 2 - 10),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          border: TableBorder.all(
                            color: Palette.appColor,
                            style: BorderStyle.solid,
                            width: 1,
                          ),
                          children: [
                            TableRow(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text("Customer Name: ",
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                          customerData!.first_name.toString() +
                                              " " +
                                              customerData!.last_name
                                                  .toString(),
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.normal)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            TableRow(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text("Mobile No: ",
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                          customerData!.contact_number
                                              .toString(),
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.normal)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            TableRow(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text("Email: ",
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                          customerData!.email_address
                                              .toString(),
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.normal)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Column(
                        children: [
                          Center(
                              child: Text(
                            "Tires in Storage",
                            style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: Colors.black),
                          )),
                          tirearr.length == 0 && isLoading == false
                              ? Container(
                                  //   height: MediaQuery.of(context).size.height - 170,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 20.0),
                                    child: Center(
                                      child: Text("No Storage Records Found"),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  //  controller: _controller,
                                  itemCount: tirearr.length,
                                  padding: const EdgeInsets.only(
                                      top: 20, bottom: 20, left: 5, right: 5),
                                  separatorBuilder:
                                      (BuildContext context, int index) {
                                    return const SizedBox(height: 10);
                                  },
                                  itemBuilder: (context, index) => InkWell(
                                    onTap: () {
                                      print("taaaap");
                                      Navigator.of(context)
                                          .push(MaterialPageRoute(
                                              builder: (context) =>
                                                  TireDetailScreen(
                                                    id: tirearr[index]
                                                        .id
                                                        .toString(),
                                                  )))
                                          .then((value) {
                                        setState(() {
                                          tirearr.clear();
                                        });
                                        _callGetCustomerDetail(
                                            widget.data!.id!.toString());
                                      });
                                    },
                                    child: Container(
                                      width: MediaQuery.of(context).size.width -
                                          20,
                                      //  height: 120,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey),
                                        color: Colors.white,
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(
                                                10)), /* border: Border.all(width: 2)*/
                                      ),
                                      child: Slidable(
                                        key: const ValueKey(1),
                                        endActionPane: ActionPane(
                                          motion: const DrawerMotion(),
                                          children: [
                                            SlidableAction(
                                              flex: 1,
                                              onPressed:
                                                  (BuildContext context) {
                                                Navigator.of(context)
                                                    .push(MaterialPageRoute(
                                                        builder: (context) =>
                                                            TireAddScreen(
                                                              isEdit: true,
                                                              data: tirearr[
                                                                  index],
                                                            )))
                                                    .then((value) {
                                                  setState(() {
                                                    tirearr.clear();
                                                  });
                                                  _callGetCustomerDetail(widget
                                                      .data!.id!
                                                      .toString());
                                                });
                                              },
                                              backgroundColor: Colors.black,
                                              foregroundColor: Colors.white,
                                              icon: Icons.edit,
                                              //label: 'Edit',
                                            ),
                                            SlidableAction(
                                              onPressed:
                                                  (BuildContext context) async {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) =>
                                                      CupertinoAlertDialog(
                                                    title:
                                                        const Text("Delete?"),
                                                    content: const Text(
                                                        "Are you sure you want to delete?"),
                                                    actions: <Widget>[
                                                      CupertinoDialogAction(
                                                        isDefaultAction: true,
                                                        onPressed: () {
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        child: const Text(
                                                            "Cancel"),
                                                      ),
                                                      CupertinoDialogAction(
                                                        textStyle:
                                                            const TextStyle(
                                                                color:
                                                                    Colors.red),
                                                        isDefaultAction: true,
                                                        onPressed: () async {
                                                          _callDeleteAPI(
                                                              tirearr[index]
                                                                  .id
                                                                  .toString());
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        child: const Text(
                                                            "Delete"),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              backgroundColor: Colors.red,
                                              foregroundColor: Colors.white,
                                              icon: Icons.delete,
                                              //label: 'Delete',
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            /*Padding(
                                  padding: const EdgeInsets.only(left: 10.0),
                                  child: Container(
                                    height: 90,
                                    width: 90,
                                    decoration: const BoxDecoration(
                                      color: Colors.grey,
                                    ),
                                    child: tirearr[index].image != ""
                                        ? Image.network(
                                      tirearr[index].image!,
                                      fit: BoxFit.cover,
                                    )
                                        : Icon(
                                      Icons.image,
                                      size: 100,
                                    ),
                                  ),
                                                            ),*/
                                            Padding(
                                              padding: const EdgeInsets.all(5),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        "Brand: ",
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                      ),
                                                      Text(
                                                        tirearr[index]
                                                            .brand
                                                            .toString(),
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        "Model: ",
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                      ),
                                                      Text(
                                                        tirearr[index]
                                                            .model
                                                            .toString(),
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        "Tin: ",
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                      ),
                                                      Text(
                                                        tirearr[index]
                                                            .tin
                                                            .toString(),
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        "Qty: ",
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                      ),
                                                      Text(
                                                        tirearr[index]
                                                            .qty
                                                            .toString(),
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                        ],
                      ),
                      Platform.isIOS
                          ? SizedBox(
                              height: 10,
                            )
                          : Container(),
                    ],
                  )
                : Container(),
          ),
        ),
      ),
    );
  }
}
