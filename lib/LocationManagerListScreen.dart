import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/AddData/LocationAddScreen.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/LocationDetailScreen.dart';
import 'package:tirestorage/ModelClass/LocationModel.dart';
import 'package:toggle_switch/toggle_switch.dart';

class LocationManagerListScreen extends StatefulWidget {
  const LocationManagerListScreen({super.key});

  @override
  State<LocationManagerListScreen> createState() =>
      _LocationManagerListScreenState();
}

class _LocationManagerListScreenState extends State<LocationManagerListScreen> {
  List<LocationModel> locationarr = [];
  TextEditingController searchController = new TextEditingController();
  late ScrollController _controller;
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
    _screenviewevent("LocationManagerListScreen", "LocationManagerListScreen");
    // TODO: implement initState
    super.initState();
    locationarr.clear();
    _firstLoad();
    _controller = ScrollController()..addListener(_loadMore);
  }

  int toggal_index = 0;
  String view_type = "";

  int _page = 1;

  // There is next page or not
  bool _hasNextPage = true;

  // Used to display loading indicators when _firstLoad function is running
  bool _isFirstLoadRunning = false;

  // Used to display loading indicators when _loadMore function is running
  bool _isLoadMoreRunning = false;

  void _firstLoad() async {
    _page = 1;
    setState(() {
      _isFirstLoadRunning = true;
      //  _updateStatus(true);
    });

    callAPI(searchController.text.toString(), _page);
  }

  void _loadMore() async {
    if (_hasNextPage == true &&
        _isFirstLoadRunning == false &&
        _isLoadMoreRunning == false &&
        _controller.position.extentAfter < 300) {
      setState(() {
        _isLoadMoreRunning = true; // Display a progress indicator at the bottom
      });
      _page += 1; // Increase _page by 1
      callAPI(searchController.text.toString(), _page);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: _isFirstLoadRunning,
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
                "Location Manager",
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black),
              ),
              backgroundColor: Colors.transparent),
          // /  floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          floatingActionButton: FloatingActionButton(
            // isExtended: true,
            child: Icon(
              Icons.add,
              color: Colors.white,
            ),
            backgroundColor: Colors.black,
            onPressed: () {
              Navigator.of(context)
                  .push(MaterialPageRoute(
                      builder: (context) => LocationAddScreen(
                            isEdit: false,
                          )))
                  .then((value) {
                setState(() {
                  locationarr.clear();
                });
                _firstLoad();
              });
            },
          ),
          body: Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10),
            child: Column(children: [
              ToggleSwitch(
                minWidth: MediaQuery.of(context).size.width,
                initialLabelIndex: toggal_index,
                cornerRadius: 20.0,
                activeFgColor: Colors.white,
                inactiveBgColor: Colors.grey,
                inactiveFgColor: Colors.white,
                totalSwitches: 2,
                labels: ['Active', 'Inactive'],
                activeBgColors: [
                  [Colors.green],
                  [Colors.red]
                ],
                onToggle: (index) {
                  if (index == 0) {
                    setState(() {
                      toggal_index = 0;
                      locationarr.clear();
                      view_type = "";
                    });
                    _firstLoad();
                  } else {
                    setState(() {
                      toggal_index = 1;
                      view_type = "deleted";
                      locationarr.clear();
                    });
                    _firstLoad();
                  }
                },
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                width: double.infinity,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: Colors.black),
                ),
                child: Center(
                  child: TextField(
                    autofocus: false,
                    controller: searchController,
                    cursorColor: Colors.black,
                    onSubmitted: (String? value) async {
                      if (value != null && value != "") {
                        locationarr.clear();
                        _firstLoad();
                      }
                    },
                    decoration: InputDecoration(
                      iconColor: Colors.black,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Colors.black,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: Colors.black,
                        ),
                        onPressed: () {
                          searchController.text = "";
                          locationarr.clear();
                          _firstLoad();
                        },
                      ),
                      hintText: 'Search here...',
                      hintStyle: GoogleFonts.outfit(fontSize: 16),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              (_isFirstLoadRunning == false && msg != "")
                  ? Expanded(
                      child: Center(
                        child: Text(msg),
                      ),
                    )
                  : (_isFirstLoadRunning == false && locationarr.length == 0)
                      ? Expanded(
                          child: Center(
                            child: Text("No Location Found"),
                          ),
                        )
                      : Expanded(
                          child: ListView.separated(
                              controller: _controller,
                              itemCount: locationarr.length,
                              padding: const EdgeInsets.only(
                                  top: 20, bottom: 20, left: 5, right: 5),
                              separatorBuilder:
                                  (BuildContext context, int index) {
                                return const SizedBox(height: 10);
                              },
                              itemBuilder: (context, index) => InkWell(
                                    onTap: () {
                                      if (toggal_index == 0) {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    LocationDetailScreen(
                                                      id: locationarr[index]
                                                          .id
                                                          .toString(),
                                                    )));
                                      }
                                    },
                                    child: Slidable(
                                      key: const ValueKey(1),
                                      endActionPane: ActionPane(
                                        motion: const DrawerMotion(),
                                        children: toggal_index == 0
                                            ? [
                                                SlidableAction(
                                                  flex: 1,
                                                  onPressed:
                                                      (BuildContext context) {
                                                    Navigator.of(context)
                                                        .push(MaterialPageRoute(
                                                            builder: (context) =>
                                                                LocationAddScreen(
                                                                  isEdit: true,
                                                                  data:
                                                                      locationarr[
                                                                          index],
                                                                )))
                                                        .then((value) {
                                                      setState(() {
                                                        locationarr.clear();
                                                      });
                                                      _firstLoad();
                                                    });
                                                  },
                                                  backgroundColor: Colors.black,
                                                  foregroundColor: Colors.white,
                                                  icon: Icons.edit,
                                                  //label: 'Edit',
                                                ),
                                                SlidableAction(
                                                  onPressed: (BuildContext
                                                      context) async {
                                                    showDialog(
                                                      context: context,
                                                      builder: (context) =>
                                                          CupertinoAlertDialog(
                                                        title: const Text(
                                                            "Delete?"),
                                                        content: locationarr[
                                                                        index]
                                                                    .totalItems ==
                                                                '0'
                                                            ? const Text(
                                                                "Are you sure you want to delete?")
                                                            : const Text(
                                                                "Please move or remove the tires associated with this location before proceeding with deletion"),
                                                        actions: <Widget>[
                                                          CupertinoDialogAction(
                                                            isDefaultAction:
                                                                true,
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
                                                                    color: Colors
                                                                        .red),
                                                            isDefaultAction:
                                                                true,
                                                            onPressed:
                                                                () async {
                                                              if (locationarr[
                                                                          index]
                                                                      .totalItems ==
                                                                  "0") {
                                                                Navigator.pop(
                                                                    context);
                                                                _callDeleteAPI(
                                                                    locationarr[
                                                                            index]
                                                                        .id
                                                                        .toString());
                                                              } else {
                                                                topMsg(
                                                                    context,
                                                                    "Please move or remove the tires associated with this location before proceeding with deletion",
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
                                                  backgroundColor: Colors.red,
                                                  foregroundColor: Colors.white,
                                                  icon: Icons.delete,
                                                  // label: 'Delete',
                                                ),
                                              ]
                                            : [
                                                SlidableAction(
                                                  flex: 1,
                                                  onPressed:
                                                      (BuildContext context) {
                                                    showDialog(
                                                      context: context,
                                                      builder: (context) =>
                                                          CupertinoAlertDialog(
                                                        title: const Text(
                                                            "Restore?"),
                                                        content: const Text(
                                                            "Are you sure you want to restore this data?"),
                                                        actions: <Widget>[
                                                          CupertinoDialogAction(
                                                            isDefaultAction:
                                                                true,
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
                                                                    color: Colors
                                                                        .green),
                                                            isDefaultAction:
                                                                true,
                                                            onPressed:
                                                                () async {
                                                              Navigator.pop(
                                                                  context);

                                                              _callRestoreAPI(
                                                                  locationarr[
                                                                          index]
                                                                      .id
                                                                      .toString());
                                                            },
                                                            child: const Text(
                                                                "Restore"),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  },
                                                  backgroundColor: Colors.green,
                                                  foregroundColor: Colors.white,
                                                  label: 'Restore',
                                                ),
                                              ],
                                      ),
                                      child: Container(
                                        width:
                                            MediaQuery.of(context).size.width -
                                                20,
                                        //height: 70,
                                        decoration: BoxDecoration(
                                          border:
                                              Border.all(color: Colors.grey),
                                          color: Colors.white,
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(
                                                  10)), /* border: Border.all(width: 2)*/
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(5),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      locationarr[index]
                                                          .location_name
                                                          .toString(),
                                                      style: GoogleFonts.outfit(
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ),
                                                  Text(
                                                      "[" +
                                                          locationarr[index]
                                                              .totalItems
                                                              .toString() +
                                                          "]",
                                                      style: GoogleFonts.outfit(
                                                          fontWeight:
                                                              FontWeight.bold))
                                                  //   locationarr[index].location_isAvailable=="0" ?Icon(Icons.circle,color: Colors.red,size: 15,):Container()
                                                ],
                                              ),
                                              Text(
                                                locationarr[index]
                                                    .location_code
                                                    .toString(),
                                                style: GoogleFonts.outfit(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              Text(
                                                locationarr[index]
                                                    .location_des
                                                    .toString(),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.outfit(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ))),
              if (_isLoadMoreRunning == true)
                const Padding(
                  padding: EdgeInsets.only(top: 10, bottom: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.black)),
                  ),
                ),
              Platform.isIOS
                  ? SizedBox(
                      height: 10,
                    )
                  : Container(),
            ]),
          )),
    );
  }

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }

  _callDeleteAPI(String customerId) async {
    _updateStatus(true);
    Response res =
        await APIManager.shared.deleteLocation(context, customerId, () {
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
          locationarr
              .removeWhere((element) => element.id == int.parse(customerId));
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

  String msg = "";

  callAPI(String search_text, int page) async {
    _updateStatus(true);
    Response res = await APIManager.shared
        .getLocation(context, search_text, page, view_type, () {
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
      if (_isFirstLoadRunning) {
        _isFirstLoadRunning = false;
      }
      if (_isLoadMoreRunning) {
        setState(() {
          _isLoadMoreRunning = false;
        });
      }
      if (res.statusCode == 200) {
        msg = "";
        //productarr.addAll(data);
        print(res.statusCode);
        print(res.body);
        Map<String, dynamic> body = jsonDecode(res.body);
        var data = body['data'];

        List<LocationModel> product =
            (data as List).map((d) => LocationModel.fromJson(d)).toList();

        if (product.isNotEmpty) {
          locationarr.addAll(product);
        } else {
          setState(() {
            _hasNextPage = false;
          });
        }
      } else if (res.statusCode == 500) {
        Map<String, dynamic> body = jsonDecode(res.body);
        msg = body['message'];
      } else {
        msg = "";
        Map<String, dynamic> body = jsonDecode(res.body);
        //var data = body['data'];
        print(body['message']);
      }
    });
  }

  _callRestoreAPI(String id) async {
    _updateStatus(true);
    Response res = await APIManager.shared.restoreLocation(context, id, () {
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
      _updateStatus(false);
      print(res!.statusCode);

      if (res.statusCode == 200) {
        locationarr.clear();
        _firstLoad();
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
}
