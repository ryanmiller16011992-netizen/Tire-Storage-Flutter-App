import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/APIManager/ModelManager.dart';
import 'package:tirestorage/APIManager/SharedPrefrence.dart';
import 'package:tirestorage/DashboardScreen.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/Reusable/Reusable.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  FocusNode emailFocus = FocusNode();

  TextEditingController passController = TextEditingController();
  FocusNode passFocus = FocusNode();

  bool isLoading = false;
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

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }
@override
  void initState() {
    _screenviewevent("LoginScreen", "LoginScreen");
    // TODO: implement initState
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: isLoading,
      progressIndicator: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.black), // Set the loader color to black
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
      //  resizeToAvoidBottomInset: false,

        body: SingleChildScrollView(
          child:  Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: Colors.grey[200],
            ),
            //color: const Color.fromARGB(255, 147, 172, 192),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5)), color: Colors.white,),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
                        child: Column(
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 2 - 30,
                              child: Image.asset(
                                'assets/tire_storagelogo.png',
                              ),
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            const Text(
                              "Sign in and start using Tire Storage",
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 30),

                            /*Reusable.topLabel(
                              "Email Address",
                            ),
                            const SizedBox(height: 5),*/
                            Container(
                                decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(20.0),
                                    border: Border.all(color: Colors.grey)),
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: "Enter email address",
                                    hintStyle: TextStyle(fontSize: 14,fontWeight: FontWeight.normal),
                                    contentPadding:
                                    const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 12),
                                  ),
                                  controller: emailController,
                                  keyboardType: TextInputType.emailAddress,
                                )),
                            const SizedBox(height: 20),

                            Container(
                              decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(20.0),
                                  border: Border.all(color: Colors.grey)),
                              child: TextFormField(
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Enter password",
                                  hintStyle: TextStyle(fontSize: 14,fontWeight: FontWeight.normal),

                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 12),
                                ),
                                controller: passController,
                                obscureText:
                                true, /*child: TxtFieldWidget(
                                    bgColor:Colors.grey[100] ,
                                    hintTxt: "Enter password",
                                    controller: passController,
                                    obsecure: true,
                                  ),*/
                              ),
                            ),
                            /*Reusable.topLabel("Password"),
                            const SizedBox(height: 5),
                            TxtFieldWidget(
                              hintTxt: "Enter password",
                              controller: passController,
                              obsecure: true,
                            ),
*/
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () async {
                                if (emailController.text == "development" &&
                                    passController.text == "development") {
                                  SharedPrefrenceModel.setData(
                                      ModelManager.shared.loginSetting,
                                      "development");
                                  emailController.clear();
                                  passController.clear();
                                  topMsg(
                                      context,
                                      "Now you can login with any development login detail ",
                                      2,
                                      false);
                                } else if (emailController.text ==
                                    "production" &&
                                    passController.text == "production") {
                                  SharedPrefrenceModel.setData(
                                      ModelManager.shared.loginSetting,
                                      "production");
                                  emailController.clear();
                                  passController.clear();
                                  topMsg(
                                      context,
                                      "Now you can login with any production login detail ",
                                      2,
                                      false);
                                } else {
                                  var setting =
                                  await SharedPrefrenceModel.getData(
                                      ModelManager.shared.loginSetting);
                                  if (setting == "development") {
                                    SharedPrefrenceModel.setData(
                                        ModelManager.shared.domainURL,
                                        "https://api.tirecloud.dev/");
                                  } else {
                                    SharedPrefrenceModel.setData(
                                        ModelManager.shared.domainURL,
                                        "https://api.tirecloud.com/");
                                  }
                                  if (emailValidation(emailController.text) ==
                                      false) {
                                    topMsg(context, "Enter Valid Email", 4,
                                        true);
                                  } else if (passController.text.isEmpty) {
                                    topMsg(
                                        context, "Enter Password", 4, true);
                                  } else {
                                    FocusScope.of(context).unfocus();
                                    _updateStatus(true);
                                    Response? res =
                                    await APIManager.shared.login(
                                        context,
                                        emailController.text,
                                        passController.text,
                                            () {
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
                                      print('mm');
                                      print(res?.statusCode);

                                      if (res?.statusCode == 200) {
                                        emailController.clear();
                                        passController.clear();
                                        _sendAnalyticsEvent("Login_successfully","Login_successfully");
                                        //var body = jsonDecode(res.body);
                                        if (!mounted) return;
                                        Navigator.of(context)
                                            .pushAndRemoveUntil(
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    DashboardScreen()), (
                                            Route<dynamic> route) => false);
                                      } else if (res?.statusCode == 401) {
                                        if (!mounted) return;
                                        topMsg(
                                            context,
                                            "Incorrect login credentials provided",
                                            4,
                                            true);
                                        _sendAnalyticsEvent("Login_error","error "+res!.statusCode.toString());

                                      } else if (res?.statusCode == 422) {
                                        if (!mounted) return;
                                          topMsg(
                                            context,
                                            "Incorrect login credentials provided",
                                            4,
                                            true);
                                        _sendAnalyticsEvent("Login_error","error "+res!.statusCode.toString());

                                      } else {
                                        print(res?.statusCode);
                                        if (!mounted) return;
                                        topMsg(context,
                                            "No response from server", 4, true);
                                        _sendAnalyticsEvent("Login_error","error "+res!.statusCode.toString());

                                      }
                                    }
                                    );
                                  }
                                }
                              },
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Palette.appColor,
                                ),
                                width: MediaQuery.of(context).size.width,
                                child: Center(
                                  child: Text(
                                    "Login",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ),

                            // const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
