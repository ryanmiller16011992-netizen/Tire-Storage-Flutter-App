import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/AddData/PrimaryImagesVC.dart';
import 'package:tirestorage/Dialog/CustomerLinkDialog.dart';
import 'package:tirestorage/Dialog/StorageLinkDialog.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/ModelClass/LocationModel.dart';
import 'package:tirestorage/ModelClass/RangeModelClass.dart';
import 'package:tirestorage/ModelClass/ScanProductModel.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';
import 'package:tirestorage/TireScannerListScreen.dart';
import 'package:image_picker/image_picker.dart';

import '../Reusable/Reusable.dart';
import '../TireDetailScreen.dart';

class TireAddScreen extends StatefulWidget {
  bool isEdit;
  TireModel? data;

  TireAddScreen({Key? key, required this.isEdit, this.data}) : super(key: key);

  @override
  State<TireAddScreen> createState() => _TireAddScreenState();
}

class _TireAddScreenState extends State<TireAddScreen> {
  TextEditingController constructController = TextEditingController();
  TextEditingController loadController = TextEditingController();
  final controller = PageController(viewportFraction: 1, keepPage: true);

  TextEditingController brandController = TextEditingController();
  TextEditingController modelController = TextEditingController();
  TextEditingController sizeController = TextEditingController();
  TextEditingController depthController = TextEditingController();
  TextEditingController tinController = TextEditingController();
  TextEditingController vehicleController = TextEditingController();
  TextEditingController qtyController = TextEditingController();
  GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  String? locationId = "", location_name = "", customerId = "";
  final ImagePicker imagePicker = ImagePicker();
  List<XFile> imageFileList = [];
  List<ImageList> imgNetworkList = [];

  //GlobalKey<PageContainerState> key = GlobalKey();

  String? diameterString;
  List<String> diameter = [
    '10',
    '12',
    '13',
    '14',
    '15',
    '16',
    '16.5',
    '17',
    '18',
    '19',
    '20',
    '21',
    '22',
    '22.5',
    '23',
    '24',
    '25',
    '26',
    '28',
    '30',
  ];

  String? ratioString;
  List<String> ratio = [
    '25',
    '30',
    '35',
    '40',
    '45',
    '50',
    '55',
    '60',
    '65',
    '70',
    '75',
    '80',
    '85',
    '90',
    '95',
    '7.5',
    '8.5',
    '9.5',
    '10.5',
    '11.5',
    '12.5',
    '13.5',
    '14',
    '14.5',
    '15.5',
    '16.5',
    '18.5',
  ];

  String? widthString;
  List<String> width = [
    '105',
    '115',
    '125',
    '135',
    '145',
    '155',
    '165',
    '175',
    '185',
    '195',
    '205',
    '215',
    '225',
    '235',
    '245',
    '255',
    '265',
    '275',
    '285',
    '295',
    '305',
    '315',
    '325',
    '335',
    '345',
    '355',
    '375',
    '395',
    '405',
    '24X',
    '25X',
    '26X',
    '27X',
    '29X',
    '30X',
    '31X',
    '32X',
    '33X',
    '34X',
    '35X',
    '36X',
    '37X',
    '38X',
    '39X',
    '40X',
    '42X',
    '6.40',
    '7',
    '7.5',
    '8',
    '8.5',
    '8.75',
    '9.5',
  ];
  String? speed;
  List<String> speedString = [];
  String? speedKey;

  List<RangeModelClass> speedArr = [
    RangeModelClass(val: "", keyword: "NOT RATED"),
    RangeModelClass(val: "L", keyword: "L = 75 MPH"),
    RangeModelClass(val: "M", keyword: "M = 81 MPH"),
    RangeModelClass(val: "N", keyword: "N = 87 MPH"),
    RangeModelClass(val: "P", keyword: "P = 93 MPH"),
    RangeModelClass(val: "Q", keyword: "Q = 99 MPH"),
    RangeModelClass(val: "R", keyword: "R = 106 MPH"),
    RangeModelClass(val: "S", keyword: "S = 112 MPH"),
    RangeModelClass(val: "T", keyword: "T = 118 MPH"),
    RangeModelClass(val: "U", keyword: "U = 124 MPH"),
    RangeModelClass(val: "H", keyword: "H = 130 MPH"),
    RangeModelClass(val: "V", keyword: "V = 149 MPH"),
    RangeModelClass(val: "Z", keyword: "Z = 149+ MPH"),
    RangeModelClass(val: "W", keyword: "W = 168 MPH"),
    RangeModelClass(val: "Y", keyword: "Y = 186 MPH"),
    RangeModelClass(val: "(Y)", keyword: "(Y) = 186+ MPH"),
  ];

  String? range;
  List<String> rangeString = [];
  String? rangeKey;

  List<RangeModelClass> rangeArr = [
    RangeModelClass(val: "", keyword: "NOT RATED"),
    RangeModelClass(val: "LL", keyword: "Light Load (LL)"),
    RangeModelClass(val: "S", keyword: "Standard Load (S)"),
    RangeModelClass(val: "RF", keyword: "Reinforced (RF)"),
    RangeModelClass(val: "XL", keyword: "Extra Load XL"),
    RangeModelClass(val: "HL", keyword: "High Load (HL)"),
    RangeModelClass(val: "C", keyword: "Load Range C (C)"),
    RangeModelClass(val: "D", keyword: "Load Range D (D)"),
    RangeModelClass(val: "E", keyword: "Load Range E (E)"),
    RangeModelClass(val: "F", keyword: "Load Range F (F)"),
    RangeModelClass(val: "G", keyword: "Load Range G (G)"),
    RangeModelClass(val: "H", keyword: "Load Range H (H)"),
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
    // TODO: implement initState
    super.initState();
    constructController.text = "R";
    for (var i = 0; i < rangeArr.length; i++) {
      rangeString.add(rangeArr[i].keyword ?? "");
    }

    for (var i = 0; i < speedArr.length; i++) {
      speedString.add(speedArr[i].keyword ?? "");
    }

    if (widget.isEdit) {
      _screenviewevent("EditTire_screen", "EditTire_screen");
      print(widget.data);
      /*if (widget.data?.speedRating != null ||
          widget.data?.speedRating != "") {
        speed = widget.data?.speedRatingName ?? "";
        speedKey = widget.data?.speedRating ?? "";
      }

      if (widget.data?.loadRange != null) {
        print(widget.data?.loadRange);
        range = widget.data?.loadRangeName ?? "";
        rangeKey = widget.data?.loadRange ?? "";
      }*/
      _callGetTireDetail(widget.data!.id.toString());
    }else{
      _screenviewevent("AddTire_screen", "AddTire_screen");

    }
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
            iconTheme: const IconThemeData(
              color: Colors.black,
            ),
            title: Text(
              widget.isEdit ? "Edit Tire" : "Add Tire",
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
            child: Form(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              key: _formKey,
              child: Column(
                children: [
                  widget.isEdit == true
                      ?
                      //network image
                      imgNetworkList.isEmpty
                          ? SizedBox(
                              height: 150,
                              width: MediaQuery.of(context).size.width - 60,
                              child: DottedBorder(
                                color: Palette.appColor,
                                dashPattern: const [10, 3],
                                strokeWidth: 2,
                                child: Center(
                                  child: InkWell(
                                    onTap: () {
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
                                                widget.isEdit == true
                                                    ? _getFromCamera()
                                                    : imageSelector(
                                                        context, "camera");
                                                Navigator.pop(context);
                                              },
                                            ),
                                            CupertinoActionSheetAction(
                                              child: const Text("Gallery"),
                                              onPressed: () {
                                                widget.isEdit == true
                                                    ? _getFromGallery()
                                                    : imageSelector(
                                                        context, "gallery");
                                                Navigator.pop(context);
                                              },
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    child: Image.asset("assets/Addimage.png"),
                                  ),
                                ),
                              ),
                            )
                          : imgNetworkList.length == 1
                              ? Stack(
                                  children: [
                                    Image.network(
                                      imgNetworkList[0].image!,
                                      height: 200,
                                      fit: BoxFit.cover,
                                      width: MediaQuery.of(context).size.width,
                                    ),
                                    Positioned(
                                      right: 10,
                                      top: 10,
                                      child: InkWell(
                                        onTap: () async {
                                          //call remove image api
                                          showDialog(
                                            context: context,
                                            builder: (context) =>
                                                CupertinoAlertDialog(
                                              title: const Text("Delete?"),
                                              content: const Text(
                                                  "Are you sure you want to delete?"),
                                              actions: <Widget>[
                                                CupertinoDialogAction(
                                                  isDefaultAction: true,
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                  },
                                                  child: const Text("Cancel"),
                                                ),
                                                CupertinoDialogAction(
                                                  textStyle: const TextStyle(
                                                      color: Colors.red),
                                                  isDefaultAction: true,
                                                  onPressed: () async {
                                                    Navigator.pop(context);
                                                    _updateStatus(true);
                                                    Response res =
                                                        await APIManager.shared
                                                            .removeImage(
                                                                context,
                                                                imgNetworkList[
                                                                        0]
                                                                    .id
                                                                    .toString()
                                                                    .toString(),
                                                                widget.data!.id
                                                                    .toString());

                                                    _updateStatus(false);
                                                    print(res.statusCode);
                                                    if (res.statusCode == 200) {
                                                      setState(() {
                                                        imgNetworkList
                                                            .removeAt(0);
                                                      });
                                                      topMsg(
                                                          context,
                                                          "Successfully deleted",
                                                          4,
                                                          false);
                                                      if (!mounted) return;
                                                    } else {
                                                      topMsg(
                                                          context,
                                                          "Tyr again!",
                                                          4,
                                                          true);
                                                      if (!mounted) return;
                                                    }
                                                  },
                                                  child: const Text("Delete"),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        child: const CircleAvatar(
                                          child: Icon(Icons.close),
                                        ),
                                      ),
                                    )
                                  ],
                                )
                              : SizedBox(
                                  // height: 200.0,
                                  width: MediaQuery.of(context).size.width,
                                  /* child: PageIndicatorContainer(
                      key: key,
                      indicatorColor: Colors.blue[200]!,
                      indicatorSelectorColor: Colors.blue,
                      align: IndicatorAlign.bottom,
                      length: imgNetworkList.length,
                      indicatorSpace: 10.0,*/
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 200.0,
                                        child: PageView.builder(
                                          controller: controller,
                                          itemCount: imgNetworkList.length,
                                          itemBuilder: (context, index) =>
                                              InkWell(
                                            child: imgNetworkList.isEmpty
                                                ? Container()
                                                : Stack(
                                                    children: [
                                                      Image.network(
                                                        imgNetworkList[index]
                                                            .image!,
                                                        height: 200,
                                                        fit: BoxFit.cover,
                                                        width: MediaQuery.of(
                                                                context)
                                                            .size
                                                            .width,
                                                      ),
                                                      Positioned(
                                                        right: 10,
                                                        top: 10,
                                                        child: InkWell(
                                                          onTap: () async {
                                                            //call remove image api

                                                            showDialog(
                                                              context: context,
                                                              builder: (c) =>
                                                                  CupertinoAlertDialog(
                                                                title: const Text(
                                                                    "Delete?"),
                                                                content: const Text(
                                                                    "Are you sure you want to delete?"),
                                                                actions: <Widget>[
                                                                  CupertinoDialogAction(
                                                                    isDefaultAction:
                                                                        true,
                                                                    onPressed:
                                                                        () {
                                                                      Navigator
                                                                          .pop(
                                                                              c);
                                                                    },
                                                                    child: const Text(
                                                                        "Cancel"),
                                                                  ),
                                                                  CupertinoDialogAction(
                                                                    textStyle: const TextStyle(
                                                                        color: Colors
                                                                            .red),
                                                                    isDefaultAction:
                                                                        true,
                                                                    onPressed:
                                                                        () async {
                                                                      Navigator
                                                                          .pop(
                                                                              c);
                                                                      _updateStatus(
                                                                          true);
                                                                      Response res = await APIManager.shared.removeImage(
                                                                          context,
                                                                          imgNetworkList[index]
                                                                              .id
                                                                              .toString()
                                                                              .toString(),
                                                                          widget
                                                                              .data!
                                                                              .id
                                                                              .toString());

                                                                      _updateStatus(
                                                                          false);
                                                                      print(res
                                                                          .statusCode);
                                                                      if (res.statusCode ==
                                                                          200) {
                                                                        topMsg(
                                                                            context,
                                                                            "Successfully deleted",
                                                                            4,
                                                                            false);
                                                                        setState(
                                                                            () {
                                                                          imgNetworkList
                                                                              .removeAt(index);
                                                                        });

                                                                        if (!mounted)
                                                                          return;
                                                                      } else {
                                                                        if (!mounted)
                                                                          return;

                                                                        topMsg(
                                                                            context,
                                                                            "Tyr again!",
                                                                            4,
                                                                            true);
                                                                      }
                                                                    },
                                                                    child: const Text(
                                                                        "Delete"),
                                                                  ),
                                                                ],
                                                              ),
                                                            );
                                                          },
                                                          child:
                                                              const CircleAvatar(
                                                            child: Icon(
                                                                Icons.close),
                                                          ),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 5,
                                      ),
                                      SmoothPageIndicator(
                                        controller: controller,
                                        count: imgNetworkList.length,
                                        effect: const WormEffect(
                                          dotHeight: 10,
                                          dotWidth: 10,
                                          type: WormType.thinUnderground,
                                        ),
                                      ),
                                    ],
                                  ),
                                  // ),
                                )
                      :
                      //file image
                      imageFileList.isEmpty
                          ? SizedBox(
                              height: 150,
                              width: MediaQuery.of(context).size.width - 60,
                              child: DottedBorder(
                                color: Palette.appColor,
                                dashPattern: const [10, 3],
                                strokeWidth: 2,
                                child: Center(
                                  child: InkWell(
                                    onTap: () {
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
                                                imageSelector(
                                                    context, "camera");
                                                Navigator.pop(context);
                                              },
                                            ),
                                            CupertinoActionSheetAction(
                                              child: const Text("Gallery"),
                                              onPressed: () {
                                                imageSelector(
                                                    context, "gallery");
                                                Navigator.pop(context);
                                              },
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    child: Image.asset("assets/Addimage.png"),
                                  ),
                                ),
                              ),
                            )
                          : imageFileList.length == 1
                              ? Image.file(
                                  File(imageFileList[0].path),
                                  height: 200,
                                  fit: BoxFit.cover,
                                  width: MediaQuery.of(context).size.width,
                                )
                              : SizedBox(
                                  //height: 200.0,
                                  width: MediaQuery.of(context).size.width,
                                  /*child: PageIndicatorContainer(
                      key: key,
                      indicatorColor: Colors.blue[200]!,
                      indicatorSelectorColor: Colors.blue,
                      align: IndicatorAlign.bottom,
                      length: widget.isEdit == true
                          ? imgNetworkList.length
                          : imageFileList.length,
                      indicatorSpace: 10.0,*/
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 200.0,
                                        child: PageView.builder(
                                          controller: controller,
                                          itemCount: widget.isEdit == true
                                              ? imgNetworkList.length
                                              : imageFileList.length,
                                          itemBuilder: (context, index) =>
                                              InkWell(
                                                  child: imageFileList.isEmpty
                                                      ? Container()
                                                      : Image.file(
                                                          File(imageFileList[
                                                                  index]
                                                              .path),
                                                          height: 200,
                                                          fit: BoxFit.cover,
                                                          width: MediaQuery.of(
                                                                  context)
                                                              .size
                                                              .width,
                                                        )),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 5,
                                      ),
                                      SmoothPageIndicator(
                                        controller: controller,
                                        count: widget.isEdit == true
                                            ? imgNetworkList.length
                                            : imageFileList.length,
                                        effect: const WormEffect(
                                          dotHeight: 10,
                                          dotWidth: 10,
                                          type: WormType.thinUnderground,
                                        ),
                                      ),
                                    ],
                                  ),
                                  //),
                                ),
                  Visibility(
                    visible: imageFileList.isNotEmpty
                        ? true
                        : false || imgNetworkList.isNotEmpty
                            ? true
                            : false,
                    child: const SizedBox(height: 10),
                  ),
                  Visibility(
                    visible: imageFileList.isNotEmpty
                        ? true
                        : false || imgNetworkList.isNotEmpty
                            ? true
                            : false,
                    child: AppButton(
                      title: "Add image",
                      context: context,
                      height: 35,
                      bgColor: Palette.appColor,
                      onTap: () {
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
                                  if (widget.isEdit == true) {
                                    _getFromCamera();
                                  } else {
                                    imageSelector(context, "camera");
                                  }
                                  Navigator.pop(context);
                                },
                              ),
                              CupertinoActionSheetAction(
                                child: const Text("Gallery"),
                                onPressed: () {
                                  if (widget.isEdit == true) {
                                    _getFromGallery();
                                  } else {
                                    imageSelector(context, "gallery");
                                  }

                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Visibility(
                    visible: widget.isEdit == true && imgNetworkList.isNotEmpty
                        ? true
                        : false,
                    child: AppButton(
                      title: "Set Primary image",
                      context: context,
                      height: 35,
                      bgColor: Palette.appColor,
                      width: MediaQuery.of(context).size.width - 180,
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) =>
                                PrimaryImagesVC(imgs: imgNetworkList)));
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        TireScannerListScreen())).then((value) {
                              setState(() {
                                if (value != null) {
                                  ScanProductModel? scanData;
                                  scanData = value;
                                  brandController.text = scanData!.brand!;
                                  modelController.text = scanData!.model!;
                                  if (scanData!.size != null) {
                                    _callTireSizeSplit(scanData!.size!);
                                  }
                                  sizeController.text = scanData!.size!;

                                  tinController.text = scanData!.tin!;
                                  depthController.text =
                                      scanData!.measureTreadDepth!;
                                  /* manufactureDateContoroller.text =
                                          scanData!.manufacture_date!;*/
                                }
                              });
                            });
                          },
                          child: Container(
                            //margin: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 1.0,
                                ),
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(10))),
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  left: 3.0, right: 10, top: 3, bottom: 3),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.camera_alt_outlined,
                                    size: 40,
                                    color: Colors.black,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10.0),
                                    child: Reusable.topLabel("Tire Scanner"),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Reusable.topLabel("Brand"),
                        const SizedBox(height: 5),
                        TxtFieldWidget(
                          controller: brandController,
                          hintTxt: "Enter Brand",
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Brand is required.';
                            }
                            return null;
                          },
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Reusable.topLabel("Model"),
                        const SizedBox(height: 5),
                        TxtFieldWidget(
                          hintTxt: "Enter Model",
                          controller: modelController,
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Model is required.';
                            }
                            return null;
                          },
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Reusable.topLabel("Size"),
                        const SizedBox(height: 5),
                        InkWell(
                          onTap: () {
                            SizeDialog(context);
                          },
                          child: IgnorePointer(
                            child: TxtFieldWidget(
                              controller: sizeController,
                              onchange: () {
                                sizeCalculation();
                              },
                              readOnly: true,
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Tire size is required';
                                }
                                return null;
                              },
                              //readOnly: true,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Reusable.topLabel("Tire Identification Number"),
                        const SizedBox(height: 5),
                        TxtFieldWidget(
                          hintTxt: "Enter Tire Identification Number",
                          controller: tinController,
                          /* validator: (value) {
                        if (value!.isEmpty) {
                          return 'Tire Identification Number is required.';
                        }
                        return null;
                      },*/
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Reusable.topLabel("Tire Depth"),
                        const SizedBox(height: 5),
                        TxtFieldWidget(
                          hintTxt: "Enter Tire Depth",
                          controller: depthController,
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Depth is required.';
                            }
                            return null;
                          },
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Reusable.topLabel("Vehicle"),
                        const SizedBox(height: 5),
                        TxtFieldWidget(
                          hintTxt: "Enter vehicle",
                          controller: vehicleController,
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Vehicle is required.';
                            }
                            return null;
                          },
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Reusable.topLabel("QTY"),
                        const SizedBox(height: 5),
                        TxtFieldWidget(
                          hintTxt: "Enter qty",
                          keyboardType:
                              TextInputType.numberWithOptions(decimal: true),
                          controller: qtyController,
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Qty is required.';
                            }
                            return null;
                          },
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Visibility(
                          visible: widget.isEdit == true ? false : true,
                          child: InkWell(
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
                                  locationId = d1.id.toString();
                                  location_name = d1.location_name.toString() +
                                      "(" +
                                      d1.location_code.toString() +
                                      ")";
                                  setState(() {});
                                  // Perform actions based on the selected value
                                }
                              });
                            },
                            child: Container(
                              width: MediaQuery.of(context).size.width,
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: Colors.blue,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      color: Colors.white,
                                    ),
                                    Expanded(
                                      child: Center(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Link Storage Location",
                                              style: GoogleFonts.outfit(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            location_name != ""
                                                ? Text(
                                                    location_name!,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: GoogleFonts.outfit(
                                                      fontSize: 12,
                                                      //  fontWeight: FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  )
                                                : Container(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    locationId != ""
                                        ? Icon(
                                            Icons.done,
                                            color: Colors.white,
                                          )
                                        : Container(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        /*SizedBox(
                      height: 20,
                    ),
                    InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return CustomerLinkDialog(); // Show custom dialog
                          },
                        ).then((value) {
                          // Handle returned value
                          if (value != null) {
                            customerId = value.toString();
                            setState(() {});
                            // Perform actions based on the selected value
                          }
                        });
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.green,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.person_2_outlined,
                                color: Colors.white,
                              ),
                              Expanded(
                                child: Center(
                                  child: Text(
                                    "Link Customer",
                                    style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              customerId != ""
                                  ? Icon(
                                      Icons.done,
                                      color: Colors.white,
                                    )
                                  : Container(),
                            ],
                          ),
                        ),
                      ),
                    ),*/
                        SizedBox(height: 20),
                        AppButton(
                          bgColor: Colors.black,
                          width: MediaQuery.sizeOf(context).width,
                          title: "Save",
                          context: context,
                          onTap: () {
                            if (_formKey.currentState!.validate()) {
                              // use the information provided
                              _formKey.currentState!.save();
                              if (widget.isEdit == false) {
                                if (widthString == null ||
                                    widthString == "" ||
                                    ratioString == null ||
                                    ratioString == "" ||
                                    diameterString == null ||
                                    diameterString == "") {
                                  topMsg(context, "Please Add Valid TireSize",
                                      2, true);
                                } else {
                                  _callAddAPI();
                                }
                              } else {
                                Alertdialog(context);
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Alertdialog(BuildContext context1) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Text(
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              "Are you sure you want to edit data?"),
          actions: [
            TextButton(
              child: Text(
                "Cancel",
                style: GoogleFonts.outfit(color: Colors.red),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            TextButton(
              child:
                  Text("Yes", style: GoogleFonts.outfit(color: Colors.green)),
              onPressed: () {
                Navigator.pop(context);
                _callEditAPI(context1);
              },
            )
          ],
        );
      },
    );
  }

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }

  TireModel? TireData;

  _callAddAPI() async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);
    List<File>? imgFile = imageFileList.map((e) => File(e.path)).toList();
    StreamedResponse res = await APIManager.shared.addTire(
        context,
        brandController.text,
        modelController.text,
        widthString!,
        ratioString!,
        diameterString!,
        depthController.text,
        tinController.text,
        vehicleController.text,
        qtyController.text,
        customerId,
        locationId,
        sizeController.text,
        imgFile, () {
      //onLoading
      setState(() {
        _updateStatus(true); // Show loader
      });
    }, () {
      //on completed
      setState(() {
        _updateStatus(false); // Stop loader
      });
    }, (StreamedResponse? res) async {
      _updateStatus(false);
      print("tire add");
      print(res!.statusCode);

      if (res.statusCode == 200) {
        if (!mounted) return;

        var responseString = await res.stream.bytesToString();
        final body = json.decode(responseString);
        Navigator.of(context).pop();
        var data = body['data'];

        TireData = TireModel.fromJson(data);
        if (body['data']['customer_id'] == null) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => TireDetailScreen(
                        id: TireData!.id.toString(),
                        fromscreen: "add",
                      )));
        }
        topMsg(context, body['message'], 4, false);
      }
      else if (res.statusCode == 500) {
        var responseString = await res.stream.bytesToString();
        final body = json.decode(responseString);

        // print(decodedMap['message']);
        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Add_Tire_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

      } else {
        if (!mounted) return;
        try {
          var responseString = await res.stream.bytesToString();
          final body = json.decode(responseString);

          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent("Add_Tire_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);
          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Add_Tire_api_error","Error "+res.statusCode.toString());
          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);
          print(e);
        }
      }
    });
  }

  _callEditAPI(BuildContext context) async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);

    Response res = await APIManager.shared.updateTire(
        context,
        widget.data!.id!,
        brandController.text,
        modelController.text,
        widthString!,
        ratioString!,
        diameterString!,
        depthController.text,
        tinController.text,
        vehicleController.text,
        qtyController.text,
        customerId,
        locationId,
        sizeController.text, () {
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
      print("tire update");
      print(res!.statusCode);

      if (res.statusCode == 200) {
        if (!mounted) return;

        var body = jsonDecode(res.body);
        var data = body["data"];

        print(data);
        Navigator.of(context).pop(1);
        topMsg(context, body['message'], 4, false);
      } else if (res.statusCode == 500) {
        var body = jsonDecode(res.body);

        // print(decodedMap['message']);
        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Edit_Tire_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

      } else {
        if (!mounted) return;
        try {
          var body = jsonDecode(res.body);

          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent("Edit_Tire_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Edit_Tire_api_error","Error "+res.statusCode.toString());

          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);

          print(e);
        }
      }
    });
  }

  _callTireSizeSplit(String size) async {
    var res = await APIManager.shared.TireSizeplit(context, size);
    print(res.statusCode);
    if (res.statusCode == 200) {
      print(res.statusCode);
      Map<String, dynamic> body = jsonDecode(res.body);
      var data = body['data'];

      widthString = data['width'];
      ratioString = data['ratio'];
      diameterString = data['diameter'];
      print("w: " +
          widthString! +
          "R: " +
          ratioString! +
          "D: " +
          diameterString!);

      // print(userDetail.plan?.planName);
    } else {}
  }

  SizeDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(builder: (stfContext, stfSetState) {
          // The .sw comes from flutter screen utils package... similar
          // to mediaquery height and width
          return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Container(
                // height: MediaQuery.of(context).size.height - 100,
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        //const SizedBox(height: 20),
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Align(
                            alignment: Alignment.topRight,
                            child: Icon(
                              Icons.close,
                            ),
                          ),
                        ),
                        Reusable.topLabel("Width"),
                        const SizedBox(height: 5),
                        DropdownButtonFormField(
                          validator: (value) {
                            if (value == null || widthString == null) {
                              return 'The Width field is required';
                            }
                            return null;
                          },
                          items: width.map((String widt) {
                            return DropdownMenuItem(
                              value: widt,
                              child: Text(widt),
                            );
                          }).toList(),
                          onTap: () {},
                          onChanged: (String? newValue) {
                            setState(() {
                              widthString = newValue;
                              sizeCalculation();
                            });
                          },
                          value: widthString,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            filled: true,
                            fillColor: Colors.white,
                            hintText: "Select width",
                            hintStyle: const TextStyle(
                                color: Colors.blueGrey, fontSize: 15),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                          ),
                        ),
                        // TxtFieldWidget(
                        //   hintTxt: "Enter Width",
                        //   controller: widthController,
                        // ),
                        const SizedBox(height: 20),
                        Reusable.topLabel("Ratio"),
                        const SizedBox(height: 5),
                        DropdownButtonFormField(
                          items: ratio.map((String rat) {
                            return DropdownMenuItem(
                              value: rat,
                              child: Text(rat),
                            );
                          }).toList(),
                          onTap: () {},
                          onChanged: (String? newValue) {
                            setState(() {
                              ratioString = newValue;
                              sizeCalculation();
                            });
                          },
                          validator: (value) {
                            if (value == null || ratioString == null) {
                              return 'Tire Aspect Ratio field is required';
                            }
                            return null;
                          },
                          value: ratioString,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            filled: true,
                            fillColor: Colors.white,
                            hintText: "Select ratio",
                            hintStyle: const TextStyle(
                                color: Colors.blueGrey, fontSize: 15),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                          ),
                        ),
                        // TxtFieldWidget(
                        //   hintTxt: "Enter Ratio",
                        //   controller: aspectController,
                        // ),
                        const SizedBox(height: 20),
                        Reusable.topLabel("Construct"),
                        const SizedBox(height: 5),
                        TxtFieldWidget(
                          hintTxt: "Enter Construct",
                          controller: constructController,
                          onchange: () {
                            sizeCalculation();
                          },
                          //readOnly: true,
                        ),
                        const SizedBox(height: 20),
                        Reusable.topLabel("Diameter"),
                        const SizedBox(height: 5),
                        DropdownButtonFormField(
                          items: diameter.map((String dia) {
                            return DropdownMenuItem(
                              value: dia,
                              child: Text(dia),
                            );
                          }).toList(),
                          onTap: () {},
                          validator: (value) {
                            if (value == null || diameterString == null) {
                              return 'The Diameter field is required';
                            }
                            return null;
                          },
                          onChanged: (String? newValue) {
                            setState(() {
                              diameterString = newValue;
                              sizeCalculation();
                            });
                          },
                          value: diameterString,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            filled: true,
                            fillColor: Colors.white,
                            hintText: "Select diameter",
                            hintStyle: const TextStyle(
                                color: Colors.blueGrey, fontSize: 15),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                          ),
                        ),
                        // TxtFieldWidget(
                        //   hintTxt: "Enter Diameter",
                        //   controller: rimController,
                        // ),
                        /* const SizedBox(height: 20),
                        Reusable.topLabel("Load Index"),
                        const SizedBox(height: 5),
                        TxtFieldWidget(
                          hintTxt: "Enter load index",
                          controller: loadController,
                          onchange: () {
                            sizeCalculation();
                          },
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'The load index field is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Reusable.topLabel("Speed Rating"),
                        const SizedBox(height: 5),
                        DropdownButtonFormField(
                          items: speedString.map((String speed) {
                            return DropdownMenuItem(
                              value: speed,
                              child: Text(speed),
                            );
                          }).toList(),
                          onTap: () {},
                          validator: (value) {
                            if (value == null || speedKey == null) {
                              return 'The speed rating field is required';
                            }
                            return null;
                          },
                          onChanged: (String? newValue) {
                            setState(() {
                              speed = newValue;
                              for (var i = 0; i < speedArr.length; i++) {
                                if (speed == speedArr[i].keyword) {
                                  speedKey = speedArr[i].val;
                                }
                              }
                              sizeCalculation();
                            });
                          },
                          value: speed,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            filled: true,
                            fillColor: Colors.white,
                            hintText: "Select speed rating",
                            hintStyle: const TextStyle(
                                color: Colors.blueGrey, fontSize: 15),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Reusable.topLabel("Load Range"),
                        const SizedBox(height: 5),
                        DropdownButtonFormField(
                          items: rangeString.map((String range) {
                            return DropdownMenuItem(
                              value: range,
                              child: Text(range),
                            );
                          }).toList(),
                          onTap: () {},
                          validator: (value) {
                            if (value == null || rangeKey == null) {
                              return 'Enter Load Range';
                            }
                            return null;
                          },
                          onChanged: (String? newValue) {
                            setState(() {
                              range = newValue;
                              for (var i = 0; i < rangeArr.length; i++) {
                                if (range == rangeArr[i].keyword) {
                                  rangeKey = rangeArr[i].val;
                                }
                              }
                              sizeCalculation();
                            });
                          },
                          value: range,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            filled: true,
                            fillColor: Colors.white,
                            hintText: "Select load range",
                            hintStyle: const TextStyle(
                                color: Colors.blueGrey, fontSize: 15),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                          ),
                        ),*/
                        SizedBox(
                          height: 10,
                        ),
                        Align(
                            alignment: Alignment.bottomRight,
                            child: ElevatedButton(
                                style: ButtonStyle(
                                    backgroundColor:
                                        MaterialStateProperty.all<Color>(
                                            Colors.black),
                                    shape: MaterialStateProperty.all<
                                            RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                    ))),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: const Text("Save TireSize",
                                    style: TextStyle(color: Colors.white)))),
                        Platform.isIOS
                            ? SizedBox(
                                height: 10,
                              )
                            : Container(),
                      ],
                    ),
                  ),
                ),
              ));
        });
      },
    );
  }

  sizeCalculation() {
    var co = constructController.text.toString() != null
        ? constructController.text.toString()
        : "";
    var load = loadController?.text.toString() != null
        ? loadController?.text.toString()
        : "";
    var width_s = widthString != null ? widthString : "";
    var ratio_s = ratioString != null ? ratioString : "";
    var diameter_s = diameterString != null ? diameterString : "";
    //  var speed_s = speedKey != null ? speedKey : "";
    //var rang_s = rangeKey != null ? rangeKey : "";
    // var ss = "$width_s/$ratio_s$co$diameter_s/* $load $speed_s $rang_s*/";
    var ss = "$width_s/$ratio_s$co$diameter_s";
    sizeController.text = ss;
    setState(() {});
  }

  _getFromGallery() async {
    XFile? picFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 50);

    if (picFile != null) {
      File imageFile = File(picFile.path);
      setState(() {
        if (widget.isEdit == true) {
          _callAddImageAPI(imageFile);
        }
      });
    }
  }

  _getFromCamera() async {
    XFile? picFile = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 50);
    if (picFile != null) {
      File imageFile = File(picFile.path);

      setState(() {
        if (widget.isEdit == true) {
          _callAddImageAPI(imageFile);
        }
      });
    }
  }

  Future imageSelector(BuildContext context, String pickerType) async {
    switch (pickerType) {
      case "gallery":
        final List<XFile> selectedImages = await imagePicker.pickMultiImage(
          imageQuality: 50,
          maxWidth: 1800,
          maxHeight: 1800,
        );
        if (selectedImages.isNotEmpty) {
          setState(() {
            imageFileList.addAll(selectedImages);
          });
        }
        break;

      case "camera":
        XFile? imageFile;
        imageFile = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 50,
          maxWidth: 1800,
          maxHeight: 1800,
        );
        if (imageFile != null) {
          setState(() {
            imageFileList.add(imageFile!);
          });
        }
        break;
    }
  }

  _callAddImageAPI(File img) async {
    _updateStatus(true);
    print("single image file size");
    print(img.lengthSync());

    var res = await APIManager.shared
        .addImage(context, widget.data!.id.toString(), "tire", img);
    _updateStatus(false);
    var decode = jsonDecode(res);
    List<ImageList> imgList =
        (decode['data'] as List).map((d) => ImageList.fromJson(d)).toList();

    print(imgList);
    setState(() {
      imgNetworkList.clear();
      imgNetworkList.addAll(imgList);
    });

    if (res != null) {
      if (!mounted) return;
      topMsg(context, "Successfully updated", 4, false);
    } else {
      if (!mounted) return;
      topMsg(context, "Try again!", 4, true);
    }
  }

  _callGetTireDetail(String id) async {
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
      _updateStatus(false);

      if (res?.statusCode == 200) {
        print(res?.statusCode);

        Map<String, dynamic> body = jsonDecode(res!.body);
        var data = body['data'];
        print(data);

        widget.data = TireModel.fromJson(data);
        if (widget.data?.width != null) {
          widthString = widget.data?.width ?? "";
        }
        if (widget.data?.aspect_ratio != null) {
          ratioString = widget.data?.aspect_ratio ?? "";
        }
        if (widget.data?.diameter != null) {
          diameterString = widget.data?.diameter ?? "";
        }
        qtyController.text = widget.data?.qty.toString() ?? "";
        brandController.text = widget.data?.brand ?? "";
        modelController.text = widget.data?.model ?? "";
        depthController.text = widget.data?.thread_depth ?? "";
        tinController.text = widget.data?.tin ?? "";
        vehicleController.text = widget.data?.vehicle ?? "";
        customerId = widget.data?.customerId ?? "";
        locationId = widget.data?.locationId ?? "";
        location_name = widget.data?.location_name ?? "";
        sizeCalculation();
        if (widget.data?.imageList?.length != 0) {
          imgNetworkList.addAll(widget.data!.imageList!);
        }

        if (!mounted) return;
      } else {
        if (!mounted) return;

        return topMsg(context, "Unable to retrieve data", 4, true);
      }
    });
  }
}
