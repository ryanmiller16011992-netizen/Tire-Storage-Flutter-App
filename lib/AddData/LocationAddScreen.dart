import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/ModelClass/LocationModel.dart';

import '../Reusable/Reusable.dart';

class LocationAddScreen extends StatefulWidget {
  bool isEdit = false;
  LocationModel? data;

  LocationAddScreen({Key? key, required this.isEdit, this.data})
      : super(key: key);

  @override
  State<LocationAddScreen> createState() => _LocationAddScreenState();
}

class _LocationAddScreenState extends State<LocationAddScreen> {
  TextEditingController locationNameController = TextEditingController();
  TextEditingController locationCodeController = TextEditingController();
  TextEditingController locationDescriptionController = TextEditingController();
  GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  int sto_isAvailable = 1;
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
    if (widget.isEdit) {
      _screenviewevent("EditLocationScreen", "EditLocationScreen");
      locationNameController.text = widget.data!.location_name!;
      locationCodeController.text = widget.data!.location_code!;
      locationDescriptionController.text = widget.data!.location_des!;
      sto_isAvailable = int.parse(widget.data!.location_isAvailable!);
    }else{
      _screenviewevent("AddLocationScreen", "AddLocationScreen");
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
              widget.isEdit == true ? "Edit Location" : "Location Add",
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black),
            ),
            backgroundColor: Colors.transparent),
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              key: _formKey,
              child: Column(
                children: [
                  Reusable.topLabel("Location Name"),
                  const SizedBox(height: 5),
                  TxtFieldWidget(
                    hintTxt: "Enter location Name",
                    controller: locationNameController,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Location name is required.';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Reusable.topLabel("Location Code"),
                  const SizedBox(height: 5),
                  TxtFieldWidget(
                    hintTxt: "Enter location Code",
                    controller: locationCodeController,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Location code is required.';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Reusable.topLabel("Location Description"),
                  const SizedBox(height: 5),
                  TxtFieldWidget(
                    minLine: 5,
                    maxLine: 50,
                    keyboardType: TextInputType.multiline,
                    hintTxt: "Enter location description",
                    controller: locationDescriptionController,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Location Description is required.';
                      }
                      return null;
                    },
                  ),
                  /*  SizedBox(
                    height: 10,
                  ),
                  Reusable.topLabel("Location Available?"),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Radio(
                        value: 1,
                        groupValue: sto_isAvailable,
                        activeColor: Colors.black,
                        onChanged: (value) {
                          setState(() {
                            sto_isAvailable = value!;
                          });
                        },
                      ),
                      Text(
                        'Yes',
                        style: GoogleFonts.outfit(color: Colors.black),
                      ),
                      Radio(
                        value: 0,
                        groupValue: sto_isAvailable,
                        activeColor: Colors.black,
                        onChanged: (value) {
                          setState(() {
                            sto_isAvailable = value!;
                          });
                        },
                      ),
                      Text('No', style: GoogleFonts.outfit(color: Colors.black)),
                    ],
                  ),*/
                  SizedBox(
                    height: 20,
                  ),
                  AppButton(
                    bgColor: Colors.black,
                    width: MediaQuery.sizeOf(context).width,
                    title: "Save",
                    context: context,
                    onTap: () {
                      if (_formKey.currentState!.validate()) {
                        // use the information provided
                        _formKey.currentState!.save();
                        if (widget.isEdit) {
                          Alertdialog(context);
                          // _callEditAPI(widget.data!.id!);
                        } else {
                          _callAddAPI();
                        }
                      }
                    },
                  ),
                  Platform.isIOS
                      ? SizedBox(
                          height: 10,
                        )
                      : Container(),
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
                _callEditAPI(widget.data!.id!, context1);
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

  _callEditAPI(int location_id, BuildContext context) async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);
    Response res = await APIManager.shared.updateLocation(
        context,
        location_id,
        locationNameController.text,
        locationCodeController.text,
        locationDescriptionController.text,
        sto_isAvailable,() {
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
      print("edit");
      print(res!.statusCode);
      var body = jsonDecode(res.body);
      var data = body["data"];
      print(data);

      if (res.statusCode == 200) {
        if (!mounted) return;
        if (body['status'] == "error") {
          topMsg(context, body['message'], 4, true);
          _sendAnalyticsEvent("Edit_location_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

        } else {
          Navigator.of(context).pop(data);
          topMsg(context, body['message'], 4, false);
        }
      } else {
        if (!mounted) return;
        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Edit_location_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

      }
    });
  }

  _callAddAPI() async {
    _updateStatus(true);
    Response res = await APIManager.shared.addLocation(
        context,
        locationNameController.text,
        locationCodeController.text,
        locationDescriptionController.text,
        sto_isAvailable, () {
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
        if (!mounted) return;

        final body = jsonDecode(res.body);

        if (body['status'] == "error") {
          topMsg(context, body['message'], 4, true);
          _sendAnalyticsEvent("Add_location_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

        } else {
          Navigator.of(context).pop();
          topMsg(context, body['message'], 1, false);
        }
        //-----------------------------------------
      } else if (res.statusCode == 500) {
        final body = jsonDecode(res.body);
        // print(decodedMap['message']);
        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Add_location_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

        print(body['message']);
        // print(body['message']);
        // var data1 = body['data'];
      } else {
        if (!mounted) return;
        try {
          final body = jsonDecode(res.body);

          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent("Add_location_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Add_location_api_error","Error "+res.statusCode.toString());

          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);

          print(e);
        }
      }
    });
  }
}
