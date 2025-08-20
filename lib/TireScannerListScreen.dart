import 'dart:convert';
import 'dart:io';

import 'package:another_flushbar/flushbar.dart';
import 'package:camera/camera.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/ImageResultVC.dart';

import 'CameraScreen.dart';
import 'ModelClass/ScanProductModel.dart';
import 'Reusable/Reusable.dart';

class TireScannerListScreen extends StatefulWidget {
  const TireScannerListScreen({super.key});

  @override
  State<TireScannerListScreen> createState() => _TireScannerListScreenState();
}

class _TireScannerListScreenState extends State<TireScannerListScreen> {
  ScanProductModel? scanData;
  List<String> name = [
    "Brand",
    "Model",
    "Size",
    "Tin",
    "Measure Tread Depth",
  ];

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
    scanData = ScanProductModel(
        brand: "",
        model: "",
        size: "",
        tin: "",
        measureTreadDepth: "",
        file: null);
//    _callGetUser();
    // TODO: implement initState
    super.initState();
    _screenviewevent("TireScanMenuList","TireScanMenuList");
  }

  //late UserModel? userDetail = null;

  /*_callGetUser() async {
    Response res = await APIManager.shared.getUserData(context);

    print("user");
    print(res.statusCode);

    setState(() {
      if (res.statusCode == 200) {
        print(res.statusCode);
        Map<String, dynamic> body = jsonDecode(res.body);
        var data = body['data'];
        userDetail = UserModel.fromJson(data);
        print(userDetail!.subscriptionStatus);
      }
    });
  }
*/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
        appBar: Reusable.appBar(
          Text(
            "Capture Tire Data",
            style: TextStyle(
              color: Palette.appColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          elevation1: true,
        ),
        body: SafeArea(
          minimum: const EdgeInsets.all(5),
          child: isLoading
              ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.black)))
              : ListView.builder(
            itemCount: name.length,
            //shrinkWrap: true,
            // physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(
                top: 12, left: 12, right: 12, bottom: 15),
            /* gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: (9 / 7),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),*/
            itemBuilder: (BuildContext context, int index) {
              return InkWell(
                onTap: () async {
                  showCupertinoModalPopup(
                    context: context,
                    builder: (BuildContext context) =>
                        CupertinoActionSheet(
                          title: const Text('Select Photo'),
                          // message: const Text('Your options are'),
                          actions: [
                            CupertinoActionSheetAction(
                              child: const Text("Camera"),
                              onPressed: () {
                                _getFromCamera(name[index]);
                                Navigator.pop(context);
                              },
                            ),
                            CupertinoActionSheetAction(
                              child: const Text("Gallery"),
                              onPressed: () {
                                _getFromGallery(name[index]);
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: Palette.appColor,
                        width: 1.0,
                      ),
                      borderRadius:
                      const BorderRadius.all(Radius.circular(10))),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                            left: 10.0, right: 3, top: 3, bottom: 3),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name[index],
                                    maxLines: 2,
                                    style: TextStyle(
                                      color: Palette.appColor,
                                      fontSize: 18,
                                      //fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  (scanData?.brand != "" ||
                                      scanData?.model != "" ||
                                      scanData?.size != "" ||
                                      scanData?.tin != "" ||
                                      scanData?.measureTreadDepth !=
                                          "")
                                      ? Text(
                                    name[index] == "Brand"
                                        ? scanData!.brand.toString()
                                        : name[index] == "Model"
                                        ? scanData!.model
                                        .toString()
                                        : name[index] == "Size"
                                        ? scanData!.size
                                        .toString()
                                        : name[index] ==
                                        "Tin"
                                        ? scanData!.tin
                                        .toString() /*+ scanData!.manufacture_date.toString()*/
                                        : name[index] ==
                                        "Measure Tread Depth"
                                        ? scanData!
                                        .measureTreadDepth
                                        .toString()
                                        : "",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                      : Container(),
                                ],
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                      color: Palette.appColor,
                                      borderRadius:
                                      const BorderRadius.all(
                                          Radius.circular(10))),
                                  child: const Icon(
                                    Icons.camera_enhance_outlined,
                                    //size:40,
                                    color: Colors.white,
                                  )),
                            ),
                          ],
                        ),
                      ),
                      // Divider(height: 1,color: Colors.grey,)
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: (scanData?.brand != "" ||
            scanData?.model != "" ||
            scanData?.size != "" ||
            scanData?.tin != "" ||
            scanData?.measureTreadDepth != "")
            ? SizedBox(
          height: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text(
                "Create new tire record from scanned data",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          height: 50,
                          // width: MediaQuery.of(context).size.width / 2-10,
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
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      child:/* userDetail?.subscriptionStatus !=
                          "expired" &&
                          userDetail?.plan != null &&
                          userDetail?.plan?.tireScanner == 1
                          ?*/ InkWell(
                        onTap: () {
                          Navigator.of(context).pop(scanData);
                          //topMsg(context, "coming soon", 4, false);
                        },
                        child: Container(
                          height: 50,
                          // width: MediaQuery.of(context).size.width / 2-10,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Palette.appColor,
                          ),
                          child: const Center(
                            child: Text(
                              "Continue",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      )
                          /*: Container(),*/
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
            : const SizedBox(
          height: 1,
        ));
  }

  _getFromGallery(String mode) async {
    XFile? picFile = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1800, maxHeight: 1800);
    String event_name=mode.replaceAll(" ", "");
    _sendAnalyticsEvent(event_name+"_scan_with_gallery", event_name+"_scan_with_gallery");

    if (picFile != null) {
      File imageFile = File(picFile.path);
      if (mode == "Measure Tread Dept") {
        _callDepthScan(imageFile,mode,"gallery");
      } else {
        _callAddImageAPI(imageFile, mode, "gallery");
      }
      if (!mounted) return;

      /*Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ImageResultVC(
                    picture: imageFile,
                    result: 'test data',
                    lable: mode,
                    scanData: scanData!,
                    type: "gallery",
                  ))).then((value) {
        setState(() {
          if (value != null) {
            print("gallery");
            print(value);
            scanData = value; //result1 as ScanProductModel?;
            print(scanData?.brand);
          }
        });
      });*/
    }
  }

  _getFromCamera(String lable) async {
    print("hhh");
    print(scanData?.brand);
    String event_name=lable.replaceAll(" ", "");
    _sendAnalyticsEvent(event_name+"_scan_with_camera", event_name+"_scan_with_camera");
    var result = await availableCameras().then((value) => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => CameraScreen(
              //      camera: value[0],
              lable: lable,
              scanData: scanData!,
            ))));

    /* Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => CameraScreen(
              lable: lable,
              scanData: scanData!,
            ))).then((value) {
      setState(() {
        if (value != null) {
          print("camera");
          print(value);
          scanData = value; //result1 as ScanProductModel?;
          print(scanData?.brand);
        }
      });
    });*/
    print("bb");
    setState(() {
      if (result != null) {
        scanData = result;
      }
    });
    print(scanData?.brand);
    print("test");

    /* XFile? picFile = await ImagePicker()
        .pickImage(source: ImageSource.camera, maxWidth: 1800, maxHeight: 1800);
    if (picFile != null) {
      File imageFile = File(picFile.path);
      if (!mounted) return;
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (context) => const ImageResultVC()));
      setState(() {});
    }*/
  }

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }


  _callAddImageAPI(File img, String mode, String type) async {
    _updateStatus(true);
    var res = await APIManager.shared
        .addImageForScan(context, img, mode.toLowerCase(), () {
      //onLoading
      setState(() {
        _updateStatus(true); // Show loader
      });
    }, () {
      //on completed
      setState(() {
        _updateStatus(false); // Stop loader
      });
    }, (String? res) async {
      print(res);
      if (res != null) {
        if (!mounted) return;
        Map<String, dynamic> body1 = await jsonDecode(res);
        var body=body1['data'];
        _updateStatus(false);
        String result = "";
        if (body.containsKey("AutoCorrect")) {
          if (body['AutoCorrect'] != null || body['AutoCorrect'] != "") {
            result = body['AutoCorrect'];
          } else if (body['BestMatchText'] != null ||
              body['BestMatchText'] != "") {
            result = body['BestMatchText'];
          } else {
            Flushbar(
              backgroundColor: Colors.red,
              flushbarPosition: FlushbarPosition.TOP,
              message: "Try again",
              duration: Duration(seconds: 1),
            ).show(context);
          }
        }
        else if (body['BestMatchText'] != null ||
            body['BestMatchText'] != "") {
          result = body['BestMatchText'];
        } else {
          Flushbar(
            backgroundColor: Colors.red,
            flushbarPosition: FlushbarPosition.TOP,
            message: "Try again",
            duration: Duration(seconds: 1),
          ).show(context);
        }
        /*String result1 = result.replaceAll("slash", "/");
      String resultfinal = result.replaceAll(", ", "");
      */
        if (result == "") {
          Flushbar(
            backgroundColor: Colors.red,
            flushbarPosition: FlushbarPosition.TOP,
            message: "Try again",
            duration: Duration(seconds: 1),
          ).show(context);
        } else if (result == "NotFound" ||
            result == "Notfound" ||
            result == "notfound") {
          Flushbar(
            backgroundColor: Colors.red,
            flushbarPosition: FlushbarPosition.TOP,
            message: "Try again",
            duration: Duration(seconds: 1),
          ).show(context);
        } else {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ImageResultVC(
                    picture: img,
                    result: result,
                    // body['detect_objects_names'],
                    lable: mode,
                    scanData: scanData!,
                    type: "gallery",
                  ))).then((value) {
            setState(() {
              if (value != null) {
                print("gallery");
                print(value);
                scanData = value; //result1 as ScanProductModel?;
                print(scanData?.brand);
              }
            });
          });
          topMsg(context, "Successfully Uploaded", 1, false);
        }
      } else {
        _updateStatus(false);
        // if (!mounted) return;
        //topMsg(context, "Something went wrong please try again!", 1, true);
      }
    });
  }

  _callDepthScan(File img, String mode, String type) async {
    _updateStatus(true);
    var res =
    await APIManager.shared.DepthScan(context, img, mode.toLowerCase(), () {
      //onLoading
      setState(() {
        _updateStatus(true); // Show loader
      });
    }, () {
      //on completed
      setState(() {
        _updateStatus(false); // Stop loader
      });
    }, (String? res) async {
      print(res);
      if (res != null) {
        if (!mounted) return;
        Map<String, dynamic> body = await jsonDecode(res);
        _updateStatus(false);
        String result = "";
        if (body['data']['depth'] != null) {
          result = body['data']['depth'].toString();
        }
        if (result == "") {
          Flushbar(
            backgroundColor: Colors.red,
            flushbarPosition: FlushbarPosition.TOP,
            message: "Try again",
            duration: Duration(seconds: 1),
          ).show(context);
        } else if (result == "NotFound" ||
            result == "Notfound" ||
            result == "notfound") {
          Flushbar(
            backgroundColor: Colors.red,
            flushbarPosition: FlushbarPosition.TOP,
            message: "Try again",
            duration: Duration(seconds: 1),
          ).show(context);
        } else {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ImageResultVC(
                    picture: img,
                    result: result,
                    // body['detect_objects_names'],
                    lable: mode,
                    scanData: scanData!,
                    type: "gallery",
                  ))).then((value) {
            setState(() {
              if (value != null) {
                print("gallery");
                print(value);
                scanData = value; //result1 as ScanProductModel?;
                print(scanData?.brand);
              }
            });
          });
          topMsg(context, "Successfully Uploaded", 1, false);
        }
      } else {
        _updateStatus(false);

        // if (!mounted) return;
        //topMsg(context, "Something went wrong please try again!", 1, true);
      }
    });
  }
}
