import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/ModelClass/LocationModel.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';

class TireLinkDialog extends StatefulWidget {
  const TireLinkDialog({super.key});

  @override
  State<TireLinkDialog> createState() => _TireLinkDialogState();
}

class _TireLinkDialogState extends State<TireLinkDialog> {
  List<TireModel> tirearr = [];
  late ScrollController _controller;
  TextEditingController searchController = new TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    tirearr.clear();
    _firstLoad();
    _controller = ScrollController()..addListener(_loadMore);
  }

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
    return StatefulBuilder(builder: (context, setState) {
      return Dialog(
        insetPadding: EdgeInsets.all(20.0),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.0))),
        elevation: 0.0,
        backgroundColor: Colors.white,
        child: ModalProgressHUD(
          inAsyncCall: _isFirstLoadRunning,
          progressIndicator: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
                Colors.black), // Set the loader color to black
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topRight,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: 10,
                  ),
                  Center(
                    child: Text(
                      "Link Tire",
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Container(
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
                  ),
                  (_isFirstLoadRunning == false && tirearr.length == 0)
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
                                      Alertdialog(tirearr[index]);
                                      //Navigator.of(context).pop(tirearr[index]);
                                    },
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 20.0,
                                              left: 10,
                                              right: 10,
                                              bottom: 10),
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
                                                  Text(
                                                    tirearr[index]
                                                        .brand
                                                        .toString(),
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.normal),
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
                                                  Text(
                                                    tirearr[index]
                                                        .model
                                                        .toString(),
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.normal),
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
                                                  Text(
                                                    tirearr[index]
                                                        .tin
                                                        .toString(),
                                                    style: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.normal),
                                                  ),
                                                ],
                                              ),
                                              Row(children: [
                                                Text(
                                                  "Customer: ",
                                                  style: GoogleFonts.outfit(
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                tirearr[index].customer_name !=
                                                        null
                                                    ? Text(
                                                        tirearr[index]
                                                            .customer_name
                                                            .toString(),
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                      )
                                                    : Container(),
                                              ]),
                                              Row(children: [
                                                Text(
                                                  "Location: ",
                                                  style: GoogleFonts.outfit(
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                tirearr[index].location_name !=
                                                        null
                                                    ? Text(
                                                        tirearr[index]
                                                            .location_name
                                                            .toString(),
                                                        style:
                                                            GoogleFonts.outfit(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                      )
                                                    : Container()
                                              ])
                                            ],
                                          ),
                                        ),
                                        Divider(
                                          height: 1,
                                          color: Colors.grey,
                                        ),
                                      ],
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
                  /*     Align(
                      alignment: Alignment.bottomRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        //  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [

                          SizedBox(
                            //width: MediaQuery.of(context).size.width / 2 - 20,
                            //height: 50,
                            child: ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                },
                                style: ButtonStyle(
                                    backgroundColor:
                                        MaterialStateProperty.all<Color>(
                                            Colors.red),
                                    shape: MaterialStateProperty.all<
                                            RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                    ))),
                                child: Center(
                                    child: Text(
                                  "Cancel",
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ))),
                          ),
                          SizedBox(
                            width: 20,
                          ),
                        ],
                      )),*/
                  SizedBox(
                    height: 10,
                  ),
                ],
              ),
              Positioned(
                right: -10.0,
                top: -10,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: CircleAvatar(
                    radius: 14.0,
                    backgroundColor: Colors.red,
                    child: Icon(Icons.close, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }

  callAPI(String saerch_text, int page) async {
    _updateStatus(true);
    Response res =
        await APIManager.shared.getTire(context, saerch_text, page, "", () {
      setState(() {
        _updateStatus(true); // Show loader
      });
    }, () {
      setState(() {
        isLoading = false; // Stop loader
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
      _updateStatus(true);
      if (res.statusCode == 200) {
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
      } else {
        Map<String, dynamic> body = jsonDecode(res.body);
        //var data = body['data'];
        print(body['message']);
      }
      _updateStatus(false);
    });
  }

  Alertdialog(TireModel d1) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Are you sure you want to link with below details?"),
                SizedBox(
                  height: 10,
                ),
                Text("Brand : " + d1.brand.toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    )),
                Text("Model : " + d1.model.toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    )),
                Text("Tin : " + d1.tin.toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    )),
              ],
            ),
          ),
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
                Navigator.of(context).pop(d1);
              },
            )
          ],
        );
      },
    );
  }
}
