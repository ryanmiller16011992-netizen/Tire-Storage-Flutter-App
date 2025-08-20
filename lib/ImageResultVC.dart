import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/CameraScreen.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/ModelClass/ScanProductModel.dart';
import 'package:tirestorage/Reusable/Reusable.dart';


class ImageResultVC extends StatefulWidget {
  const ImageResultVC(
      {super.key,
      required this.picture,
      required this.type,
      required this.result,
      required this.scanData,
      required this.lable});

  final File picture;
  final ScanProductModel scanData;

  final String result, lable, type;

  @override
  State<ImageResultVC> createState() => _ImageResultVCState();
}

bool button_show = false;
String size = "", rating = "";

class _ImageResultVCState extends State<ImageResultVC> {
  TextEditingController resultfield_controller = TextEditingController();
  TextEditingController rating_controller = TextEditingController();
  TextEditingController manufacture_controller = TextEditingController();
  FocusNode _focus = FocusNode();

  @override
  void dispose() {
    super.dispose();
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
  }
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
    _focus.addListener(_onFocusChange);
    new Future.delayed(const Duration(seconds: 2), () {
      // deleayed code here
      setState(() {
        button_show = true;
      });
    });

//    _callGetUser();
    // TODO: implement initState
    super.initState();
    if (widget.lable == "Size") {
      resultfield_controller.text = widget.result.toString();
      List<String> split_string = widget.result.toString().split(",");
      if (split_string.length > 1) {
        rating_controller.text = split_string[1];
        rating = split_string[1];
        resultfield_controller.text = split_string[0];
        size = split_string[0];
      }
    } else if (widget.lable == "Tin") {
      String checkdot = widget.result.substring(0, 3);
      if (checkdot == "DOT" || checkdot == "dot" || checkdot == "D0T") {
        resultfield_controller.text =
            widget.result.substring(checkdot.length, widget.result.length);
      } else {
        resultfield_controller.text = widget.result.toString();
      }

     /* if (resultfield_controller.text.length > 4) {
        _onFocusChange();
      }*/
    } else if (widget.lable == "Measure Tread Depth") {
      var depth_result;
      depth_result = (double.parse(widget.result) / 25.4) * 32;
      depth_result = depth_result.round();
      resultfield_controller.text =
          widget.result + 'mm, ' + depth_result.toString() + '/32"';
    } else {
      resultfield_controller.text = widget.result.toString();
    }
    String event_name = widget.lable!.replaceAll(" ", "");

    _screenviewevent(
        event_name + "_ScanResultScreen", event_name + "_ScanResultScreen");
  }

  void _onFocusChange() {
    var date = resultfield_controller.text
        .substring(resultfield_controller.text.length - 4);

    widget.scanData.manufacture_date = date;
    print("date");
    print(date);
    print(RegExp(r'^[a-z]+$').hasMatch(date));
    print("number");
    print(RegExp(r'^[0-9]+$').hasMatch(date));
    if (RegExp(r'^[0-9]+$').hasMatch(date)) {
      var year = date.substring(date.length - 2);

      var week = date.substring(0, 2);

      int longYear;
      DateTime now = new DateTime.now();

      // DateTime current_year = new DateTime(now.year);

      var formatter = new DateFormat('yy');
      String current_year = formatter.format(now);
      print(current_year);
      if (int.parse(year) <= int.parse(current_year)) {
        // this should be the number where you think it stops to be 20xx (like 15 for 2015; for every number after that it will be 19xx)
        longYear = int.parse(year) + 2000;
      } else {
        longYear = int.parse(year) + 1900;
      }
      print(longYear);
      print(week);

      var month = weekNumberToMonth(int.parse(week), longYear);
      setState(() {
        manufacture_controller.text = month + " - " + longYear.toString();
      });
    }
  }

  String weekNumberToMonth(int weekNumber, int year) {
    final firstDayOfYear = DateTime(year, 1, 1);
    final firstMondayOfYear =
        firstDayOfYear.subtract(Duration(days: firstDayOfYear.weekday));

    final targetDate = firstMondayOfYear.add(Duration(days: (weekNumber) * 7));
    final monthFormat = DateFormat.MMM(); // Use MMM for abbreviated month name

    return monthFormat.format(targetDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: Reusable.appBar(
        Text(
          widget.lable!,
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation1: true,
      ),
      //resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
              /*  Navigator.of(context).push(MaterialPageRoute(
                    builder: (BuildContext context) =>
                        FullScreenImage(picture: widget.picture)));*/
              },
              child: Image.file(
                File(widget.picture.path),
                fit: BoxFit.cover,
                height: 250,
                width: MediaQuery.of(context).size.width,
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.all(10.0),
              child: Text("Result : "),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10),
              child: TxtFieldWidget(
                controller: resultfield_controller,
              ), // Text(widget.result),
            ),
          /*  widget.lable == "Size"
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      const Padding(
                        padding: EdgeInsets.all(10.0),
                        child: Text("Service Rating : "),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10, right: 10),
                        child: TxtFieldWidget(
                          controller: rating_controller,
                        ), // Text(widget.result),
                      ),
                    ],
                  )
                : Container(),*/
            /*widget.lable == "Tin"
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      const Padding(
                        padding: EdgeInsets.all(10.0),
                        child: Text("Manufacture Date : "),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10, right: 10),
                        child: TxtFieldWidget(
                          focusNode: _focus,
                          controller: manufacture_controller,
                        ), // Text(widget.result),
                      ),
                    ],
                  )
                : Container(),*/
            const SizedBox(
              height: 20,
            ),
           /* userDetail == null ||
                    (userDetail?.subscriptionStatus != "expired" &&
                            userDetail?.plan != null ||
                        userDetail?.plan?.tireScanner != 1)
                ? Container()
                : const Padding(
                    padding: EdgeInsets.all(10.0),
                    child: Text(
                      "Welcome to our working demo! Data won't be saved. Subscribe to unlock this feature! ",
                      style: TextStyle(
                          color: Colors.blue,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ),*/
        /*    userDetail != null &&*/ button_show
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      InkWell(
                        onTap: () async {

                          String event_name = widget.lable!.replaceAll(" ", "");

                          _sendAnalyticsEvent(event_name+"_Retake_click", event_name+"_Retake_click");
                          /* Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => CameraScreen(
                                    lable: widget.lable,
                                    scanData: widget.scanData,
                                  )));*/
                          await availableCameras()
                              .then((value) => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => CameraScreen(
                                            lable: widget.lable,
                                            scanData: widget.scanData,
                                          ))));
                          // Navigator.popUntil(context, ModalRoute.withName('/CameraVC'));

                          if (widget.type == "gallery") {
                            Navigator.of(context).pop();
                          } else {
                            Navigator.of(context)
                              ..pop()
                              ..pop();
                          }
                        },
                        child: Container(
                          height: 50,
                          width: MediaQuery.of(context).size.width / 3 - 10,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.amber,
                          ),
                          child: const Center(
                            child: Text(
                              "Re-take",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(context)
                            ..pop()
                            ..pop();
                        },
                        child: Container(
                          width: MediaQuery.of(context).size.width / 3 - 10,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.red,
                          ),
                          child: const Center(
                            child: Text(
                              "Cancel",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      /*userDetail?.subscriptionStatus != "expired" &&
                              userDetail?.plan != null &&
                              userDetail?.plan?.tireScanner == 1
                          ?*/ InkWell(
                              onTap: () {
                                if (resultfield_controller.text != "") {
                                  if (widget.lable == "Brand") {
                                    widget.scanData.brand =
                                        resultfield_controller.text;

                                    /*if (widget.result.toString() !=
                                        resultfield_controller.text) {
                                      //call api
                                      addChangeScanResultData(
                                          context,
                                          widget.result.toString(),
                                          resultfield_controller.text,
                                          "TBL");
                                    } else {
                                      addChangeScanResultData(
                                          context,
                                          widget.result.toString(),
                                          widget.result.toString(),
                                          "TBL");
                                    }*/
                                  } else if (widget.lable == "Model") {
                                    widget.scanData.model =
                                        resultfield_controller.text;
                                  /*  if (widget.result.toString() !=
                                        resultfield_controller.text) {
                                      addChangeScanResultData(
                                          context,
                                          widget.result.toString(),
                                          resultfield_controller.text,
                                          "TML");
                                    } else {
                                      addChangeScanResultData(
                                          context,
                                          widget.result.toString(),
                                          widget.result.toString(),
                                          "TML");
                                    }*/
                                  } else if (widget.lable == "Size") {
                                    widget.scanData.size =
                                        resultfield_controller.text;

                                    widget.scanData.service_rating =
                                        rating_controller.text;

                                    if (size != resultfield_controller.text ||
                                        rating != rating_controller.text) {
                                      //call api
                                    }
                                  } else if (widget.lable == "Tin") {
                                    widget.scanData.tin =
                                        resultfield_controller.text;
                                    if (widget.result.toString() !=
                                        resultfield_controller.text) {
                                      //call api
                                    }
                                  } else if (widget.lable ==
                                      "Measure Tread Depth") {
                                    widget.scanData.measureTreadDepth =
                                        resultfield_controller.text;

                                    //calculate

                                    if (widget.result.toString() !=
                                        resultfield_controller.text) {
                                      //call api
                                    }
                                  }
                                  if (widget.picture != null) {
                                    widget.scanData.file = widget.picture;
                                  }
                                  if (widget.type == "gallery") {
                                    Navigator.of(context)..pop(widget.scanData);
                                  } else {
                                    Navigator.of(context)
                                      ..pop()
                                      ..pop(widget.scanData);
                                  }
                                } else {
                                  topMsg(context, "Please Re-take ", 4, true);
                                }
                              },
                              child: Container(
                                width:
                                    MediaQuery.of(context).size.width / 3 - 10,
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  color: Palette.appColor,
                                ),
                                child: const Center(
                                  child: Text(
                                    "Continue",
                                    style: TextStyle(
                                      fontSize: 16,
                                      //fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            )
                         /* : Container(),*/
                    ],
                  )
                : Container(),
          ],
        ),
      ),
    );
  }


 /* addChangeScanResultData(BuildContext context, String current_item_name,
      item_name, category) async {
    var res = await APIManager.shared.addChangeScanData(
        context, current_item_name, item_name, category, widget.picture);

    // print(res.statusCode);
    print("Add Change Scan Data");
    if (res != null) {
      //Map<String, dynamic> body = jsonDecode(res.body);
      //var data = body;
      //print(data['message']+"");
      //topMsg(context, data['message']+"", 4, false);
    }
  }
*/
  showAlertDialog(BuildContext context) {
    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: const Text("Alert"),
      content: const Text("Are you confirm with this data?"),
      actions: [
        TextButton(
          child: const Text("No"),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          child: const Text("Yes"),
          onPressed: () {
            Navigator.of(context).pop();
          },
        )
      ],
    );
    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }
}
