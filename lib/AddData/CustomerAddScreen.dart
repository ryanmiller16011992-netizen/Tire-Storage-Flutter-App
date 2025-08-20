import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/Dialog/TireLinkDialog.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/ModelClass/CustomerModel.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';

import '../Reusable/Reusable.dart';

class CustomerAddScreen extends StatefulWidget {
  bool isEdit = false;
  CustomerModel? data;

  CustomerAddScreen({Key? key, required this.isEdit, this.data})
      : super(key: key);

  @override
  State<CustomerAddScreen> createState() => _CustomerAddScreenState();
}

class _CustomerAddScreenState extends State<CustomerAddScreen> {
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController contactNoController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  String tire_id = "", tire_brand = "";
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
      _screenviewevent("EditCustomerScreen", "EditCustomerScreen");
      firstNameController.text = widget.data!.first_name.toString();
      lastNameController.text = widget.data!.last_name.toString();
      contactNoController.text = widget.data!.contact_number.toString();
      emailController.text = widget.data!.email_address.toString();
    }else{
      _screenviewevent("AddCustomerScreen", "AddCustomerScreen");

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
        backgroundColor: Colors.white,
        appBar: AppBar(
            centerTitle: true,
            elevation: 0,
            iconTheme: const IconThemeData(
              color: Colors.black,
            ),
            title: Text(
              widget.isEdit == true ? "Edit Customer" : "Add Customer",
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black),
            ),
            backgroundColor: Colors.transparent),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              key: _formKey,
              child: Column(
                children: [
                  Reusable.topLabel("First Name"),
                  const SizedBox(height: 5),
                  TxtFieldWidget(
                    hintTxt: "Enter first name",
                    controller: firstNameController,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'First name is required.';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Reusable.topLabel("Last Name"),
                  const SizedBox(height: 5),
                  TxtFieldWidget(
                    hintTxt: "Enter last name",
                    controller: lastNameController,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Last name is required.';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Reusable.topLabel("Contact No."),
                  const SizedBox(height: 5),
                  TxtFieldWidget(
                    keyboardType: TextInputType.phone,
                    hintTxt: "Enter Contact No",
                    controller: contactNoController,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Contact no is required.';
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Reusable.topLabel("Email"),
                  const SizedBox(height: 5),
                  TxtFieldWidget(
                    hintTxt: "Enter email",
                    controller: emailController,
                    /* validator: (value) {
                    if (value!.isEmpty) {
                      return 'Email field is required.';
                    }
                    return null;
                  },*/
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
                            return TireLinkDialog(); // Show custom dialog
                          },
                        ).then((value) {
                          // Handle returned value
                          if (value != null) {
                            TireModel d1 = new TireModel();
                            d1 = value;
                            tire_id = d1.id.toString();
                            tire_brand = d1.brand.toString();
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
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.tire_repair_sharp,
                                color: Colors.white,
                              ),
                              Expanded(
                                child: Center(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Link Tire",
                                        style: GoogleFonts.outfit(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      tire_brand != ""
                                          ? Text(
                                              tire_brand!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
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
                              tire_id != ""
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
                  SizedBox(height: 20),
                  AppButton(
                    bgColor: Colors.black,
                    width: MediaQuery.sizeOf(context).width,

                    ///
                    title: "Save",
                    context: context,
                    onTap: () {
                      if (_formKey.currentState!.validate()) {
                        // use the information provided
                        _formKey.currentState!.save();
                        if (widget.isEdit) {
                          Alertdialog(context);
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

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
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

  _callEditAPI(int customer_id, BuildContext context) async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);
    Response res = await APIManager.shared.updateCustomer(
        context,
        customer_id,
        firstNameController.text,
        lastNameController.text,
        contactNoController.text,
        emailController.text, () {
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
          _sendAnalyticsEvent("Edit_customer_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);

        } else {
          Navigator.of(context).pop(data);
          _sendAnalyticsEvent("Edit_customer_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);
          topMsg(context, body['message'], 4, false);

        }
      } else {
        if (!mounted) return;
        _sendAnalyticsEvent("Edit_customer_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);
        topMsg(context, body['message'], 4, true);

      }
    });
  }

  _callAddAPI() async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);

    Response res = await APIManager.shared.addCustomer(
        context,
        firstNameController.text,
        lastNameController.text,
        contactNoController.text,
        emailController.text, () {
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
        if (tire_id != "") {
          String customer_id = body['data']['id'].toString();
          if (customer_id != null) {
            _callMoveToCustomerAPI(customer_id);
          }
        }
        if (body['status'] == "error") {
          topMsg(context, body['message'], 4, true);
        } else {
          Navigator.of(context).pop();

          topMsg(context, body['message'], 1, false);
        }
        //-----------------------------------------
      } else if (res.statusCode == 500) {
        final body = jsonDecode(res.body);
        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Add_customer_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);
      } else {
        if (!mounted) return;
        try {
          final body = jsonDecode(res.body);
          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent("Add_customer_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);
          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Add_customer_api_error","Error "+res.statusCode.toString());
          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);
          _sendAnalyticsEvent("Add_customer_api_error","Error "+res.statusCode.toString());
          print(e);
        }
      }
    });
  }

  _callMoveToCustomerAPI(String customer_id) async {
    FocusScope.of(context).unfocus();
    _updateStatus(true);

    Response res = await APIManager.shared
        .TireMoveToCustomer(context, tire_id.toString(), customer_id, () {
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
        topMsg(context, body['message'], 4, false);
      }
      else if (res.statusCode == 500) {
        var body = jsonDecode(res.body);
        topMsg(context, body['message'], 4, true);
        _sendAnalyticsEvent("Link_customer_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);
      } else {
        if (!mounted) return;
        try {
          var body = jsonDecode(res.body);
          if (body != null) {
            topMsg(context, body['message'], 4, true);
            _sendAnalyticsEvent("Link_customer_api_error","Error "+res.statusCode.toString()+" msg:"+body['message']);
          } else {
            topMsg(context, "Try again!", 4, true);
            _sendAnalyticsEvent("Link_customer_api_error","Error "+res.statusCode.toString());
          }
        } catch (e) {
          topMsg(context, "Try again!", 4, true);
          _sendAnalyticsEvent("Link_customer_api_error","Error "+res.statusCode.toString());
          print(e);
        }
      }
    });
  }
}
