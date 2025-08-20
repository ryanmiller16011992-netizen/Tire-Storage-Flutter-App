import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/BarcodeGanrete.dart';
import 'package:tirestorage/Dialog/CustomerLinkDialog.dart';
import 'package:tirestorage/Dialog/StorageLinkDialog.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/LocationDetailScreen.dart';
import 'package:tirestorage/ModelClass/LocationModel.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';

import 'AddData/TireAddScreen.dart';
import 'FullScreenImagePage.dart';

class TireDetailScreen extends StatefulWidget {
  String? id;

  String? fromscreen;

  TireDetailScreen({Key? key, required this.id, this.fromscreen})
      : super(key: key);

  @override
  State<TireDetailScreen> createState() => _TireDetailScreenState();
}

class _TireDetailScreenState extends State<TireDetailScreen> {
//  GlobalKey<PageContainerState> key = GlobalKey();
  final controller = PageController(viewportFraction: 1, keepPage: true);
  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  _screenviewevent(String screenClass, String screenName) async {
    await analytics.logScreenView(
        screenClass: screenClass, screenName: screenName);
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
    _screenviewevent("TireDetailScreen", "TireDetailScreen");
    // TODO: implement initState
    super.initState();
    _callGetTireDetail(widget.id!.toString(), false);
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
        floatingActionButton: TireData != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 30.0),
                child: SpeedDial(
                  animatedIcon: AnimatedIcons.menu_close,
                  animatedIconTheme:
                      IconThemeData(size: 22, color: Colors.white),
                  backgroundColor: Colors.black,
                  visible: true,
                  curve: Curves.bounceIn,
                  children: [
                    // FAB 1
                    SpeedDialChild(
                      shape: CircleBorder(),
                      child: Icon(
                        Icons.location_on_outlined,
                        color: Colors.white,
                      ),
                      backgroundColor: Colors.blue,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return StorageLinkDialog(); // Show custom dialog
                          },
                        ).then((value) {
                          // Handle returned value
                          if (value != null) {
                            LocationModel d1 = new LocationModel();
                            d1 = value;
                            TireData!.locationId = d1.id.toString();
                            _callMoveToLocationAPI();
                            // Perform actions based on the selected value
                          }
                        });
                      },
                      label: TireData!.locationId == ""
                          ? "Link Storage Location"
                          : "Move To Other Location",
                      labelStyle: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontSize: 16.0),
                      labelBackgroundColor: Colors.blue,
                    ),
                    // FAB 2
                    if (TireData!.location != null)
                      SpeedDialChild(
                        shape: CircleBorder(),
                        child: Icon(
                          Icons.location_off_outlined,
                          color: Colors.white,
                        ),
                        backgroundColor: Colors.red,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text(
                                  "Remove From Storage",
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                content: Text(
                                    "Are you sure you want to remove tire from storage location?"),
                                actions: [
                                  TextButton(
                                    child: Text(
                                      "Cancel",
                                      style:
                                          GoogleFonts.outfit(color: Colors.red),
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                  ),
                                  TextButton(
                                    child: Text("Yes",
                                        style: GoogleFonts.outfit(
                                            color: Colors.green)),
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _callRemoveFromLocationAPI();
                                    },
                                  )
                                ],
                              );
                            },
                          );
                        },
                        label: 'Remove From Storage',
                        labelStyle: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontSize: 16.0),
                        labelBackgroundColor: Colors.red,
                      ),
                    SpeedDialChild(
                      shape: CircleBorder(),
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                      ),
                      backgroundColor: Colors.green,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return CustomerLinkDialog(); // Show custom dialog
                          },
                        ).then((value) {
                          // Handle returned value
                          if (value != null) {
                            TireData!.customerId = value.toString();
                            _callMoveToCustomerAPI(); // Perform actions based on the selected value
                          }
                        });
                      },
                      label: TireData!.customer == null
                          ? "Link Customer"
                          : "Move To Other Customer",
                      labelStyle: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontSize: 16.0),
                      labelBackgroundColor: Colors.green,
                    ),
                    if (TireData!.customer != null)
                      SpeedDialChild(
                        shape: CircleBorder(),
                        child: Icon(
                          Icons.person_off,
                          color: Colors.white,
                        ),
                        backgroundColor: Colors.red,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text(
                                  "Remove Customer",
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                content: Text(
                                    "Are you sure you want to remove tire from Customer?"),
                                actions: [
                                  TextButton(
                                    child: Text(
                                      "Cancel",
                                      style:
                                          GoogleFonts.outfit(color: Colors.red),
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                  ),
                                  TextButton(
                                    child: Text("Yes",
                                        style: GoogleFonts.outfit(
                                            color: Colors.green)),
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _callRemoveFromCustomerAPI();
                                    },
                                  )
                                ],
                              );
                            },
                          );
                        },
                        label: 'Remove Customer',
                        labelStyle: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontSize: 16.0),
                        labelBackgroundColor: Colors.red,
                      )
                  ],
                ),
              )
            : Container(),
        backgroundColor: Colors.white,
        appBar: AppBar(
            centerTitle: true,
            elevation: 0,
            iconTheme: const IconThemeData(
              color: Colors.black,
            ),
            title: Text(
              "Tire Detail",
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
                            builder: (context) => TireAddScreen(
                                  isEdit: true,
                                  data: TireData,
                                )))
                        .then((value) {
                      _callGetTireDetail(widget.id!.toString(), false);
                    });
                  }),
              IconButton(
                  icon: Icon(Icons.print_outlined),
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => BarcodeGanrete(
                              data: TireData!,
                            )));
                  })
            ],
            backgroundColor: Colors.transparent),
        body: TireData != null
            ? Column(
                children: [
                  Expanded(
                    child: CustomScrollView(slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Visibility(
                              visible: TireData!.imageList == null ||
                                  TireData!.imageList!.length == 0,
                              child: Image.asset(
                                "assets/noimage.png",
                                height: 200,
                                // fit: BoxFit.cover,
                                width: MediaQuery.of(context).size.width,
                              ),
                            ),
                            Visibility(
                              visible: TireData!.imageList == null ||
                                  TireData!.imageList!.length != 0,
                              child: TireData!.imageList != null &&
                                      TireData!.imageList!.length != 0 &&
                                      TireData!.imageList!.length == 1
                                  ? InkWell(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  FullScreenImagePage(
                                                      product: TireData!)),
                                        );
                                      },
                                      child: Image.network(
                                        TireData!.imageList![0].image!,
                                        height: 300,
                                        fit: BoxFit.cover,
                                        width:
                                            MediaQuery.of(context).size.width,
                                      ),
                                    )
                                  : SizedBox(
                                      //  height: 300.0,
                                      width: MediaQuery.of(context).size.width,
                                      /*child: PageIndicatorContainer(
                                  key: key,
                                  indicatorSelectorColor: Palette.appColor,
                                  indicatorColor: Colors.grey,
                                  align: IndicatorAlign.bottom,
                                  length: TireData!.imageList!.length,
                                  indicatorSpace: 10.0,*/
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: 300.0,
                                            width: double.infinity,
                                            child: PageView.builder(
                                              controller: controller,
                                              itemCount:
                                                  TireData!.imageList!.length,
                                              itemBuilder: (context, index) =>
                                                  InkWell(
                                                onTap: () {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            FullScreenImagePage(
                                                                product:
                                                                    TireData!)),
                                                  );
                                                },
                                                child: Container(
                                                  width: MediaQuery.of(context)
                                                      .size
                                                      .width,
                                                  child: Image.network(
                                                    TireData!.imageList![index]
                                                        .image!,
                                                    height: 200,
                                                    fit: BoxFit.cover,
                                                    width:
                                                        MediaQuery.of(context)
                                                            .size
                                                            .width,
                                                  ),
                                                ),
                                              ),
                                              // ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 5,
                                          ),
                                          SmoothPageIndicator(
                                            controller: controller,
                                            count: TireData!.imageList!.length,
                                            effect: const WormEffect(
                                              dotHeight: 10,
                                              dotWidth: 10,
                                              type: WormType.thinUnderground,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                            Container(
                              margin: const EdgeInsets.all(10),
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Brand ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.brand!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Model ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.model!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Tire Width ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.width!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Aspect Ratio ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.aspect_ratio!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Thread Depth ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.thread_depth!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Diameter ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.diameter!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Tin ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.tin!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Qty ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.qty!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Vehicle ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              TireData!.vehicle!,
                                              style: GoogleFonts.outfit(
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "Storage Location ",
                                              style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      InkWell(
                                        onTap: () {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      LocationDetailScreen(
                                                        id: TireData!.locationId
                                                            .toString(),
                                                      )));
                                        },
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Text(
                                                TireData!.location_name!,
                                                style: GoogleFonts.outfit(
                                                    fontWeight:
                                                        FontWeight.normal),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  TireData!.location_date != ""
                                      ? TableRow(
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Text(
                                                    "Location Added Date",
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Text(
                                                    TireData!.location_date!,
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.normal),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        )
                                      : TableRow(
                                          children: [Container(), Container()]),
                                  TireData!.customer_date != ""
                                      ? TableRow(
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Text(
                                                    "Customer Added Date",
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Text(
                                                    TireData!.customer_date!,
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.normal),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        )
                                      : TableRow(
                                          children: [Container(), Container()])
                                ],
                              ),
                            ),
                            TireData!.customer != null
                                ? Padding(
                                    padding: const EdgeInsets.all(0.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 20,
                                        ),
                                        Center(
                                          child: Text(
                                            "Customer Detail",
                                            style: GoogleFonts.outfit(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Container(
                                            margin: const EdgeInsets.all(10),
                                            child: Table(
                                                defaultColumnWidth:
                                                    FixedColumnWidth(
                                                        MediaQuery.of(context)
                                                                    .size
                                                                    .width /
                                                                2 -
                                                            10),
                                                defaultVerticalAlignment:
                                                    TableCellVerticalAlignment
                                                        .middle,
                                                border: TableBorder.all(
                                                  color: Palette.appColor,
                                                  style: BorderStyle.solid,
                                                  width: 1,
                                                ),
                                                children: [
                                                  TableRow(
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8.0),
                                                            child: Text(
                                                              "Customer Name ",
                                                              style: GoogleFonts.outfit(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8.0),
                                                            child: Text(
                                                              TireData!
                                                                      .customer!
                                                                      .first_name! +
                                                                  " " +
                                                                  TireData!
                                                                      .customer!
                                                                      .last_name!,
                                                              style: GoogleFonts.outfit(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  TableRow(
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8.0),
                                                            child: Text(
                                                              "Contact No",
                                                              style: GoogleFonts.outfit(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8.0),
                                                            child: Text(
                                                              TireData!
                                                                  .customer!
                                                                  .contact_number!,
                                                              style: GoogleFonts.outfit(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  TableRow(
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8.0),
                                                            child: Text(
                                                              "Email",
                                                              style: GoogleFonts.outfit(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8.0),
                                                            child: Text(
                                                              TireData!
                                                                  .customer!
                                                                  .email_address!,
                                                              style: GoogleFonts.outfit(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ])),
                                      ],
                                    ),
                                  )
                                : Container(),
                            SizedBox(
                              height: 20,
                            ),
                            TireData!.history!.length != 0 &&
                                    TireData!.history != null
                                ? Column(
                                    children: [
                                      Center(
                                        child: Text(
                                          "Tire History",
                                          style: GoogleFonts.outfit(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 20,
                                      ),
                                    ],
                                  )
                                : Container()
                          ],
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => Padding(
                            padding: const EdgeInsets.only(
                                bottom: 0, right: 10, left: 10),
                            child: Container(
                              width: MediaQuery.of(context).size.width - 20,
                              //height: 90,
                              decoration: BoxDecoration(
                                border: Border(
                                  top:
                                      BorderSide(color: Colors.black, width: 1),
                                  bottom: index == TireData!.history!.length - 1
                                      ? BorderSide(
                                          color: Colors.black, width: 1)
                                      : BorderSide(
                                          color: Colors.black, width: 0),
                                  right:
                                      BorderSide(color: Colors.black, width: 1),
                                  left:
                                      BorderSide(color: Colors.black, width: 1),
                                ),
                                color: Colors.white,
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(right: 5.0, left: 5),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      TireData!.history![index].history_remarks
                                          .toString(),
                                      style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.normal),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                    Text(
                                      TireData!.history![index].created_at
                                          .toString(),
                                      style: GoogleFonts.outfit(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.normal),
                                    ),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: Text(
                                        TireData!
                                            .history![index].created_human_date
                                            .toString(),
                                        style: GoogleFonts.outfit(
                                            color: Colors.grey,
                                            fontSize: 10,
                                            fontWeight: FontWeight.normal),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          childCount: TireData!.history!.length,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 100,
                        ),
                      )
                    ]),
                  ),
                  TireData!.customer == null
                      ? Text(
                          "Please link this tire record to customer to keep your inventory accurate",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        )
                      : Container(),
                  Platform.isIOS
                      ? SizedBox(
                          height: 10,
                        )
                      : Container(),
                ],
              )
            : Container(),
      ),
    );
  }

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }

  _callMoveToCustomerAPI() async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);

    Response res = await APIManager.shared.TireMoveToCustomer(
        context, widget.id!.toString(), TireData!.customerId, () {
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
        if (!mounted) return;

        var body = jsonDecode(res.body);
        if (body['status'] == "error") {
          topMsg(context, body['message'], 4, true);
          _sendAnalyticsEvent("Link_Customer_api_error",
              "Error " + res.statusCode.toString() + " msg:" + body['message']);
        } else {
          print(body);
          topMsg(context, body['message'], 1, false);
          _callGetTireDetail(widget.id.toString(), true);
        }
      } else if (res.statusCode == 500) {
        var body = jsonDecode(res.body);

        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Link_Customer_api_error",
            "Error " + res.statusCode.toString() + " msg:" + body['message']);
      } else {
        if (!mounted) return;
        try {
          var body = jsonDecode(res.body);

          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent(
                "Link_Customer_api_error",
                "Error " +
                    res.statusCode.toString() +
                    " msg:" +
                    body['message']);
          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Link_Customer_api_error",
                "Error " + res.statusCode.toString());
          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);

          print(e);
        }
      }
    });
  }

  _callMoveToLocationAPI() async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);

    Response res = await APIManager.shared.TireMoveToLocation(
        context, widget.id!.toString(), TireData!.locationId, () {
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
      print(res);
      if (res.statusCode == 200) {
        if (!mounted) return;

        var body = jsonDecode(res.body);
        if (body['status'] == "error") {
          topMsg(context, body['message'], 4, true);
          _sendAnalyticsEvent("Link_Location_api_error",
              "Error " + res.statusCode.toString() + " msg:" + body['message']);
        } else {
          print(body);
          topMsg(context, body['message'], 1, false);
          _callGetTireDetail(widget.id.toString(), false);
        }
      } else if (res.statusCode == 500) {
        var body = jsonDecode(res.body);

        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Link_Location_api_error",
            "Error " + res.statusCode.toString() + " msg:" + body['message']);
      } else {
        if (!mounted) return;
        try {
          var body = jsonDecode(res.body);

          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent(
                "Link_Location_api_error",
                "Error " +
                    res.statusCode.toString() +
                    " msg:" +
                    body['message']);
          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Link_Location_api_error",
                "Error " + res.statusCode.toString());
          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);

          print(e);
        }
      }
    });
  }

  _callRemoveFromLocationAPI() async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);

    Response res = await APIManager.shared
        .TireRemoveFromLocation(context, widget.id!.toString(), () {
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
        if (!mounted) return;

        var body = jsonDecode(res.body);
        if (body['status'] == "error") {
          topMsg(context, body['message'], 4, true);
          _sendAnalyticsEvent("Remove_from_Location_api_error",
              "Error " + res.statusCode.toString() + " msg:" + body['message']);
        } else {
          topMsg(context, body['message'], 4, false);
          _callGetTireDetail(widget.id.toString(), false);
        }
      } else if (res.statusCode == 500) {
        var body = jsonDecode(res.body);

        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Remove_from_Location_api_error",
            "Error " + res.statusCode.toString() + " msg:" + body['message']);
      } else {
        if (!mounted) return;
        try {
          var body = jsonDecode(res.body);

          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent(
                "Remove_from_Location_api_error",
                "Error " +
                    res.statusCode.toString() +
                    " msg:" +
                    body['message']);
          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Remove_from_Location_api_error",
                "Error " + res.statusCode.toString());
          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);

          print(e);
        }
      }
    });
  }

  _callRemoveFromCustomerAPI() async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);

    Response res = await APIManager.shared
        .TireRemoveFromCustomer(context, widget.id!.toString(), () {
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
        if (!mounted) return;

        var body = jsonDecode(res.body);
        if (body['status'] == "error") {
          topMsg(context, body['message'], 4, true);
          _sendAnalyticsEvent("Remove_from_Customer_api_error",
              "Error " + res.statusCode.toString() + " msg:" + body['message']);
        } else {
          topMsg(context, body['message'], 4, false);
          _callGetTireDetail(widget.id.toString(), false);
        }
      } else if (res.statusCode == 500) {
        var body = jsonDecode(res.body);

        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Remove_from_Customer_api_error",
            "Error " + res.statusCode.toString() + " msg:" + body['message']);
      } else {
        if (!mounted) return;
        try {
          var body = jsonDecode(res.body);

          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent(
                "Remove_from_Customer_api_error",
                "Error " +
                    res.statusCode.toString() +
                    " msg:" +
                    body['message']);
          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Remove_from_Customer_api_error",
                "Error " + res.statusCode.toString());
          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);

          print(e);
        }
      }
    });
  }

  TireModel? TireData;

  _callGetTireDetail(String id, bool open_print) async {
    _updateStatus(true);
    Response? res = await APIManager.shared.TireDetailById(context, id, () {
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
        print("hello");

        print(data);

        TireData = TireModel.fromJson(data);
        print(TireData!.imageList!.length);
        if (open_print) {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => BarcodeGanrete(
                    data: TireData!,
                  )));
        }
        if (widget.fromscreen == "add" && TireData!.customer == null) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return CustomerLinkDialog(); // Show custom dialog
            },
          ).then((value) {
            // Handle returned value
            if (value != null) {
              TireData!.customerId = value.toString();
              _callMoveToCustomerAPI(); // Perform actions based on the selected value
            }
          });
        }
        setState(() {});
        if (!mounted) return;
      } else {
        if (!mounted) return;

        return topMsg(context, "Unable to retrieve data", 4, true);
      }
    });
  }
}
