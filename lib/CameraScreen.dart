import 'dart:convert';
import 'dart:io';
import 'dart:io' show Platform;
import 'package:another_flushbar/flushbar.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:tirestorage/ImageResultVC.dart';

import 'APIManager/APIManager1.dart';
import 'ModelClass/ScanProductModel.dart';
import 'Reusable/Reusable.dart';


class CameraScreen extends StatefulWidget {
  CameraScreen({Key? key, required this.lable, required this.scanData})
      : super(key: key);

  final String? lable;
  final ScanProductModel scanData;

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

var screen_width, camera_controall_size;
var screen_height;

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  late Future<void> _initializeControllerFuture;
  File? imageFile = null;
  Directory? imagesDirectory = null;
  double _zoomLevel = 1.0;
  double _maxZoomLevel = 1.0;
  double _baseZoomLevel = 1.0;
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  bool is_tutorial = false;
  bool is_capture = false;
  bool is_button = false;
  bool is_button_loader = false;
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
    String event_name = widget.lable!.replaceAll(" ", "");

    _screenviewevent(
        event_name + "_CameraScreen", event_name + "_CameraScreen");
    super.initState();
    _initializeControllerFuture = _initializeCamera();
  }

  late List<CameraDescription> _cameras;

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();

    _controller = CameraController(
      _cameras[0],
      ResolutionPreset.high,
      imageFormatGroup: ImageFormatGroup.jpeg,
      enableAudio: false,

      //enableDisplayOrientationLock: true,
    );
    //  _cameraController.value.isCaptureOrientationLocked=true;

    await _controller!.initialize();
    _controller!.lockCaptureOrientation(DeviceOrientation.portraitUp);
    _controller!.setFlashMode(FlashMode.off);

    _maxZoomLevel = await _controller!.getMaxZoomLevel();

    if (mounted) {
      setState(() {});
    }
    _controller!.setZoomLevel(_zoomLevel);

    final appDocumentsDirectory = await getApplicationDocumentsDirectory();

    // Create a subdirectory named 'images'
    imagesDirectory = Directory('${appDocumentsDirectory?.path}/imagess');
    if (!imagesDirectory!.existsSync()) {
      imagesDirectory!.createSync();
    }
  }

  @override
  void dispose() {
    _controller!.dispose();
    super.dispose();
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      _zoomLevel = (_baseZoomLevel * details.scale).clamp(1.0, _maxZoomLevel);
    });
    if (_maxZoomLevel > 1.0) {
      _controller!.setZoomLevel(_zoomLevel);
    }
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _baseZoomLevel = _zoomLevel;
  }

  @override
  Widget build(BuildContext context) {
    screen_width = MediaQuery.of(context).size.width;
    screen_height = MediaQuery.of(context).size.height;
    camera_controall_size = MediaQuery.of(context).size.height * 0.20;
    bool useSensor = true;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.black,
      //appBar: AppBar(title: Text("Title",style: TextStyle(color: Colors.white ),),),
      body: Stack(
        children: [
          _controller == null
              ? Container()
              : FutureBuilder<void>(
              future: _initializeControllerFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  // Set autofocus mode after the camera preview is displayed
                  WidgetsBinding.instance!.addPostFrameCallback((_) {
                    _controller!.setFocusMode(FocusMode.auto);
                  });
                  return CameraPreview(_controller!);
                } else {
                  return Center(child: CircularProgressIndicator());
                }
              }),
          Positioned(
            top: 50,
            //left: 20,
            right: 20,
            child: Column(
              children: [
                RotatedBox(
                  quarterTurns: Platform.isIOS ? 1 : 1,
                  child: Row(
                    children: [
                      Container(
                          color: Colors.red,
                          child: Container(
                            child: Text(
                              " " + widget.lable! + " :",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16),
                            ),
                          )),
                      // SizedBox(width: 10,),
                      Container(
                        width: MediaQuery.of(context).size.height -
                            MediaQuery.of(context).size.height * 0.40,
                        color: Color.fromARGB(100, 22, 44, 33),
                        child: Text(
                          widget.lable == "Brand"
                              ? " Center tire brand in view, take clear photo."
                              : widget.lable == "Model"
                              ? " Center tire model in view, take clear photo."
                              : widget.lable == "Size"
                              ? " Center tire size & service rating in view, take clear photo."
                              : widget.lable == "Tin"
                              ? " Center TIN/DOT code in view, take clear photo."
                              : widget.lable ==
                              "Measure Tread Depth"
                              ? " Put coin in center, position camera at tire side."
                              : "",
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          /*isLoading
              ? const Center(child: CircularProgressIndicator())
              : Container(),*/
          is_capture
              ? Container()
              : Padding(
            padding: EdgeInsets.only(
                bottom: (MediaQuery.of(context).size.height * 0.20),
                top: 30),
            child: Center(
              child: CustomPaint(
                painter: widget.lable == "Measure Tread Depth"
                    ? SmallCirclePainter()
                    : VerticalRectanglePainter(), // Replace this with your custom painter
              ),
            ),
          ),
          is_capture
              ? Padding(
            padding: EdgeInsets.only(
                bottom: (MediaQuery.of(context).size.height * 0.20),
                top: 30),
            child: Center(
                child: RotatedBox(
                  quarterTurns: 1,
                  child: Container(
                    // color: Color.fromARGB(100, 22, 44, 33),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Please wait your tire is scanning....",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        const Center(
                            child: SizedBox(
                                width: 150,
                                height: 10,
                                child: LinearProgressIndicator(
                                  minHeight: 20,
                                ))),
                        SizedBox(
                          height: 5,
                        ),
                        AppButton(
                          title: "Cancel",
                          context: context,
                          height: 35,
                          bgColor: Colors.red,
                          width: 100,
                          onTap: () {
                            _controller!.dispose();
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                )),
          )
              : Container(),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              // width: MediaQuery.of(context).size.height * 0.20,
                height: MediaQuery.of(context).size.height * 0.20,
                decoration: const BoxDecoration(
                    borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
                    color: Colors.black),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 30.0),
                        child: InkWell(
                          onTap: () {
                            _controller!.dispose();
                            Navigator.of(context).pop();
                          },
                          child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                  color: Color.fromARGB(100, 22, 44, 33),
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(50))),
                              child: Center(
                                  child: Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                  ))),
                        ),
                      ),
                    ),
                    Center(
                      child: ClipOval(
                        //color: Colors.red,
                        child: Material(
                          color: Colors.transparent,
                          child: IconButton(
                            onPressed: is_button ? null : takePicture,
                            iconSize: 70,
                            padding: EdgeInsets.zero,
                            // constraints: const BoxConstraints(),
                            icon: is_button
                                ? Icon(Icons.circle, color: Colors.grey)
                                : Icon(Icons.circle, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    is_button_loader
                        ? Center(
                        child: SizedBox(
                            width: 70,
                            height: 70,
                            child: CircularProgressIndicator(
                              color: Colors.red,
                            )))
                        : Container()
                  ],
                )),
          ),

        ],
      ),
    );
  }

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }

  Future<XFile?> compressFile(File file) async {
    final filePath = file.absolute.path;

    // Create output file path
    // eg:- "Volume/VM/abcd_out.jpeg"
    final lastIndex = filePath.lastIndexOf(new RegExp(r'.jp'));
    final splitted = filePath.substring(0, (lastIndex));
    final outPath = "${splitted}_out${filePath.substring(lastIndex)}";
    var result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      outPath,
      quality: 50,
    );

    print(file.lengthSync());

    return result;
  }

  Future takePicture() async {
    if (!_controller!.value.isInitialized) {
      return null;
    }
    if (_controller!.value.isTakingPicture) {
      return null;
    }
    setState(() {
      is_button = true;
      is_button_loader = true;
    });
    try {
      //
      XFile picture = await _controller!.takePicture();
      _controller!.pausePreview();

      if (picture != null) {
        _updateStatus(true);

        setState(() {
          is_capture = true;
          is_button_loader = false;
        });

        imageFile = File(picture.path);

        XFile? a = await compressFile(imageFile!);
        imageFile = File(a!.path);

        var decodedImage =
        await decodeImageFromList(imageFile!.readAsBytesSync());
        bool isHorizontalImage = decodedImage.width > decodedImage.height;

        File? imageFile1 = null;
        if (!isHorizontalImage) {
          final originalImage = img.decodeImage(await imageFile!.readAsBytes());
          final rotatedImage = img.copyRotate(originalImage!, angle: 270);
          final rotatedImageBytes = img.encodePng(rotatedImage);

          final imageName =
              'image_${DateTime.now().millisecondsSinceEpoch}.png';
          final imagePath = '${imagesDirectory!.path}/$imageName';
          imageFile1 = File(imagePath);
          // Replace with save path
          await imageFile1!.writeAsBytes(rotatedImageBytes);
          //await imageFile?.writeAsBytes(rotatedImageBytes);
        } else {
          final originalImage = img.decodeImage(await imageFile!.readAsBytes());
          //  final rotatedImage = img.copyRotate(originalImage!, angle: 270);
          final rotatedImageBytes = img.encodePng(originalImage!);
          final imageName =
              'image_${DateTime.now().millisecondsSinceEpoch}.png';
          final imagePath = '${imagesDirectory!.path}/$imageName';
          imageFile1 = File(imagePath);

          // Replace with save path
          await imageFile1!.writeAsBytes(rotatedImageBytes);
        }
        try {
          String event_name=widget.lable!.replaceAll(" ", "");
          _sendAnalyticsEvent(event_name+"_Image_clicked", event_name+"_Image_clicked");
        } catch (e) {
          print(e);
        }
        if (widget.lable == "Measure Tread Depth") {
          _callDepthScan(imageFile1);
        } else {
          _callAddImageAPI(imageFile1!);
        }
      } else {
        _updateStatus(false);
        //_controller.setFlashMode(FlashMode.off);
        _initializeControllerFuture = _initializeCamera();

        setState(() {
          is_capture = false;
          is_button = false;
          is_button_loader = false;
        });
        //_controller!.resumePreview();
      }
    } on CameraException catch (e) {
      debugPrint('Error occurred while taking picture: $e');
      return null;
    }
  }

  _callDepthScan(File img) async {
    // _updateStatus(true);
    try {
      var res = await APIManager.shared
          .DepthScan(context, img, widget.lable.toString().toLowerCase(), () {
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
        print("depth");
        if (res != null && res != "null") {
          if (!mounted) return;
          Map<String, dynamic> body = await jsonDecode(res);
          print(body);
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
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => ImageResultVC(
                  picture: img,
                  result: result,
                  //body['detect_objects_names'],
                  lable: widget.lable!,
                  scanData: widget.scanData!,
                  type: "camera",
                )));
            Flushbar(
              backgroundColor: Colors.green,
              flushbarPosition: FlushbarPosition.TOP,
              message: "Successfully Uploaded",
              duration: Duration(seconds: 1),
            ).show(context);
          }

          setState(() {
            _initializeControllerFuture = _initializeCamera();
            is_capture = false;
            is_button = false;
          });
          //  _controller!.resumePreview();
        } else {
          print("depth");
          _sendAnalyticsEvent("DepthScan_Api", "error");

          try {
            setState(() {
              _initializeControllerFuture = _initializeCamera();
              is_capture = false;
              is_button = false;
            });
            // _controller!.resumePreview();
            _updateStatus(false);
          } catch (e) {
            print(e);
          }
        }
      });
    } catch (e) {
      print(e);
    }
  }

  _callAddImageAPI(File img) async {
    // _updateStatus(true);
    try {
      var res = await APIManager.shared.addImageForScan(
          context, img, widget.lable.toString().toLowerCase(), () {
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
        print("res");
        if (res != null && res != "null") {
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
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => ImageResultVC(
                  picture: img,
                  result: result,
                  //body['detect_objects_names'],
                  lable: widget.lable!,
                  scanData: widget.scanData!,
                  type: "camera",
                )));
            Flushbar(
              backgroundColor: Colors.green,
              flushbarPosition: FlushbarPosition.TOP,
              message: "Successfully Uploaded",
              duration: Duration(seconds: 1),
            ).show(context);
          }
          setState(() {
            _initializeControllerFuture = _initializeCamera();
            is_capture = false;
            is_button = false;
          });
          // _controller!.resumePreview();
          // topMsg(context, "Successfully Uploaded", 1, false);
        } else {
          String event=widget.lable.toString().replaceAll(" ", "");
          _sendAnalyticsEvent(event+"_Api", "error");
          Flushbar(
            backgroundColor: Colors.red,
            flushbarPosition: FlushbarPosition.TOP,
            message: "Try again",
            duration: Duration(seconds: 1),
          ).show(context);
          try {
            setState(() {
              _initializeControllerFuture = _initializeCamera();
              is_capture = false;
              is_button = false;
            });
            // _controller!.resumePreview();
            _updateStatus(false);
          } catch (e) {
            print(e);
          }
          // if (!mounted) return;
          // topMsg(context, "Something went wrong please try again!", 1, true);
        }
      });
    } catch (e) {
      print(e);
    }
  }
}

class VerticalRectanglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = 3;
    final Paint paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final Rect rect = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: 120,
        height: screen_height -
            camera_controall_size -
            130 //, (size.width) / 16 * 9, // Adjust the height to match your rectangle aspect ratio
    );
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}

class SmallCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = 3;
    final Paint paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(size.center(Offset.zero), 70, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
