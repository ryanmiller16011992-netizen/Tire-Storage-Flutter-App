import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/AddData/TireAddScreen.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';
import 'package:tirestorage/TireDetailScreen.dart';
import 'package:toggle_switch/toggle_switch.dart';

class TireInventoryScreen extends StatefulWidget {
  String? type, month;
  String title = "Tires In Storage";

  TireInventoryScreen(
      {Key? key,
      required this.type,
      this.month,
      this.title = "Tires In Storage"})
      : super(key: key);

  @override
  State<TireInventoryScreen> createState() => _TireInventoryScreenState();
}

class _TireInventoryScreenState extends State<TireInventoryScreen> {
  List<TireModel> tirearr = [];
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
    _screenviewevent("TiresInStorage", "TiresInStorage");
    // TODO: implement initState
    super.initState();
    tirearr.clear();
    _firstLoad();
    _controller = ScrollController()..addListener(_loadMore);
  }

  int _page = 1;
  int toggal_index = 0;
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
                widget.title!,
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
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => TireAddScreen(
                            isEdit: false,
                          ))).then((value) {
                setState(() {
                  tirearr.clear();
                });
                _firstLoad();
              });
            },
          ),
          body: Padding(
            padding: const EdgeInsets.only(left: 5.0, right: 5),
            child: Column(children: [
              widget.type == "0"
                  ? ToggleSwitch(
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
                            tirearr.clear();
                            view_type = "";
                          });
                          _firstLoad();
                        } else {
                          setState(() {
                            toggal_index = 1;
                            view_type = "deleted";
                            tirearr.clear();
                          });
                          _firstLoad();
                        }
                      },
                    )
                  : Container(),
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
                        tirearr.clear();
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
                          tirearr.clear();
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
                  : (_isFirstLoadRunning == false && tirearr.length == 0)
                      ? Expanded(
                          child: Center(
                            child: Text("No Tire Found"),
                          ),
                        )
                      : Expanded(
                          child: ListView.separated(
                            controller: _controller,
                            itemCount: tirearr.length,
                            padding: const EdgeInsets.only(
                                top: 20, bottom: 20, left: 5, right: 5),
                            separatorBuilder:
                                (BuildContext context, int index) {
                              return const SizedBox(height: 10);
                            },
                            itemBuilder: (context, index) => InkWell(
                              onTap: () {
                                if (toggal_index == 0) {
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
                                    _firstLoad();
                                  });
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
                                            onPressed: (BuildContext context) {
                                              Navigator.of(context)
                                                  .push(MaterialPageRoute(
                                                      builder: (context) =>
                                                          TireAddScreen(
                                                            isEdit: true,
                                                            data:
                                                                tirearr[index],
                                                          )))
                                                  .then((value) {
                                                setState(() {
                                                  tirearr.clear();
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
                                            onPressed:
                                                (BuildContext context) async {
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
                                                      child:
                                                          const Text("Cancel"),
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
                                                        Navigator.pop(context);
                                                      },
                                                      child:
                                                          const Text("Delete"),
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
                                        ]
                                      : [
                                          SlidableAction(
                                            flex: 1,
                                            onPressed: (BuildContext context) {
                                              showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    CupertinoAlertDialog(
                                                  title: const Text("Restore?"),
                                                  content: const Text(
                                                      "Are you sure you want to restore this data?"),
                                                  actions: <Widget>[
                                                    CupertinoDialogAction(
                                                      isDefaultAction: true,
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                      child:
                                                          const Text("Cancel"),
                                                    ),
                                                    CupertinoDialogAction(
                                                      textStyle:
                                                          const TextStyle(
                                                              color:
                                                                  Colors.green),
                                                      isDefaultAction: true,
                                                      onPressed: () async {
                                                        Navigator.pop(context);
                                                        _callRestoreAPI(
                                                            tirearr[index]
                                                                .id
                                                                .toString());
                                                      },
                                                      child:
                                                          const Text("Restore"),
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
                                  width: MediaQuery.of(context).size.width - 20,
                                  //  height: 120,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10)),
                                  ),
                                  child: Row(
                                    children: [
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 5.0),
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
                                              : Image.asset(
                                                  "assets/noimage.png",
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(5),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    "Brand: ",
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  Flexible(
                                                    child: Text(
                                                      tirearr[index]
                                                          .brand
                                                          .toString(),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      softWrap: true,
                                                      style: GoogleFonts.outfit(
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Model: ",
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  Flexible(
                                                    child: Text(
                                                      tirearr[index]
                                                          .model
                                                          .toString(),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      softWrap: true,
                                                      style: GoogleFonts.outfit(
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Tin: ",
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  Flexible(
                                                    child: Text(
                                                      tirearr[index]
                                                          .tin
                                                          .toString(),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      softWrap: true,
                                                      style: GoogleFonts.outfit(
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Customer: ",
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  Flexible(
                                                    child: tirearr[index]
                                                                .customer_name !=
                                                            null
                                                        ? Text(
                                                            tirearr[index]
                                                                .customer_name
                                                                .toString(),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxLines: 1,
                                                            softWrap: true,
                                                            style: GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                          )
                                                        : Container(),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Location: ",
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  Flexible(
                                                    child: tirearr[index]
                                                                .location_name !=
                                                            null
                                                        ? Text(
                                                            tirearr[index]
                                                                .location_name
                                                                .toString(),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxLines: 1,
                                                            softWrap: true,
                                                            style: GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                          )
                                                        : Container(),
                                                  ),
                                                ],
                                              ),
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
              if (_isLoadMoreRunning == true)
                const Padding(
                  padding: EdgeInsets.only(top: 10, bottom: 40),
                  child: Center(
                    child: CircularProgressIndicator(),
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

  String msg = "", view_type = "";

  callAPI(String search_text, int page) async {
    try {
      _updateStatus(true);

      Response res;
      if (widget.type == "1") {
        res = await APIManager.shared
            .getTireWithCustomer(context, search_text, page, () {
          setState(() {
            print("hello");
            _updateStatus(true); // Show loader
            print("testt");
          });
        }, () {
          //on completed
          setState(() {
            _updateStatus(false); // Stop loader
          });
        }, (Response? res) {
          Responseall(res!);
        });
      } else if (widget.type == "2") {
        res = await APIManager.shared
            .getTireWithOutCustomer(context, search_text, page, () {
          setState(() {
            _updateStatus(true); // Show loader
          });
        }, () {
          //on completed
          setState(() {
            _updateStatus(false); // Stop loader
          });
        }, (Response? res) {
          Responseall(res!);
        });
      } else if (widget.type == "3") {
        res = await APIManager.shared
            .getTireWithlocation(context, search_text, page, () {
          setState(() {
            _updateStatus(true); // Show loader
          });
        }, () {
          //on completed
          setState(() {
            _updateStatus(false); // Stop loader
          });
        }, (Response? res) {
          Responseall(res!);
        });
      } else if (widget.type == "4") {
        res = await APIManager.shared
            .getTireWithOutlocation(context, search_text, page, () {
          setState(() {
            _updateStatus(true); // Show loader
          });
        }, () {
          //on completed
          setState(() {
            _updateStatus(false); // Stop loader
          });
        }, (Response? res) {
          Responseall(res!);
        });
      } else if (widget.type == "5") {
        res = await APIManager.shared
            .getTireBymonth(context, search_text, page, widget.month!, () {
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
          Responseall(res!);
        });
      } else {
        res = await APIManager.shared
            .getTire(context, search_text, page, view_type, () {
          setState(() {
            print("hello");
            _updateStatus(true); // Show loader
            print("testt");
          });
        }, () {
          //on completed
          setState(() {
            _updateStatus(false); // Stop loader
          });
        }, (Response? res) {
          Responseall(res!);
        });
      }
    } catch (e) {
      print(e);
    }

    //_updateStatus(false);
  }

  Responseall(Response res) {
    print("tire product");
    print(res!.statusCode.toString());
    if (_isFirstLoadRunning) {
      _isFirstLoadRunning = false;
    }
    if (_isLoadMoreRunning) {
      setState(() {
        _isLoadMoreRunning = false;
      });
    }
    if (res == null) {
      print("nullllll");
      return;
    }
    // _updateStatus(true);
    if (res.statusCode == 200) {
      msg = "";
      //productarr.addAll(data);
      print(res.statusCode);
      print(res.body);
      Map<String, dynamic> body = jsonDecode(res.body);
      var data = body['data'];

      List<TireModel> product =
          (data as List).map((d) => TireModel.fromJson(d)).toList();

      if (product.isNotEmpty) {
        tirearr.addAll(product);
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

  _callRestoreAPI(String id) async {
    _updateStatus(true);
    Response res = await APIManager.shared.restoreTire(context, id, () {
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
        tirearr.clear();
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
