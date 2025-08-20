import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/AddData/LocationAddScreen.dart';
import 'package:tirestorage/ModelClass/LocationModel.dart';

import '../LocationDetailScreen.dart';

class StorageLinkDialog extends StatefulWidget {
  const StorageLinkDialog({super.key});

  @override
  State<StorageLinkDialog> createState() => _StorageLinkDialogState();
}

class _StorageLinkDialogState extends State<StorageLinkDialog> {
  List<LocationModel> locationarr = [];
  late ScrollController _controller;
  TextEditingController searchController = new TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    locationarr.clear();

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
    print("load more");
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
            clipBehavior: Clip.none, alignment: Alignment.topRight,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: 10,
                  ),
                  Center(
                    child: Text(
                      "Link Storage Location",
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        Expanded(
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
                        ),
                      ],
                    ),
                  ),
                  (_isFirstLoadRunning == false && locationarr.length == 0)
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
                                      Alertdialog(locationarr[index]);
                                    },
                                    child: Column(
                                      children: [
                                        ListTile(
                                          title: Row(
                                            children: [
                                              Expanded(
                                                child: new Text(locationarr[index]
                                                        .location_name
                                                        .toString() +
                                                    " (" +
                                                    locationarr[index]
                                                        .location_code
                                                        .toString() +
                                                    ")"),
                                              ),
                                              Text("["+locationarr[index]
                                                  .totalItems
                                                  .toString()+"]")
                                              /*locationarr[index]
                                                          .location_isAvailable ==
                                                      "0"
                                                  ? Icon(
                                                      Icons.circle,
                                                      color: Colors.red,
                                                      size: 15,
                                                    )
                                                  : Container()*/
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
                  Align(
                      alignment: Alignment.bottomRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        //  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            //width: MediaQuery.of(context).size.width / 2 - 40,
                            //height: 50,
                            child: ElevatedButton(
                                onPressed: () async {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => LocationAddScreen(
                                                isEdit: false,
                                              ))).then((value) {
                                    setState(() {
                                      locationarr.clear();
                                    });
                                    _firstLoad();
                                  });
                                },
                                style: ButtonStyle(
                                    backgroundColor:
                                        MaterialStateProperty.all<Color>(
                                            Colors.blue),
                                    shape: MaterialStateProperty.all<
                                            RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                    ))),
                                child: Center(
                                    child: Text(
                                  "Add Location",
                                  style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                ))),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          SizedBox(
                            //  width: MediaQuery.of(context).size.width / 2 - 40,
                            //height: 50,
                            child: ElevatedButton(
                                onPressed: () async {
                                  var res = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const SimpleBarcodeScannerPage(),
                                      ));
                                  setState(() {
                                    if (res is String && res != "-1") {
                                      var result = res;
                                      var parts = result.split('/');
                                      var location_id = parts[0].trim();
                                      var locationcode = parts[1].trim();
                                      print("locationcode" +
                                          locationcode.toString());
                                      //topMsg(context, result.toString()+" Location code", 4, false);
                                      LocationModel d = new LocationModel();
                                      d.id = int.parse(location_id);
                                      d.location_code = locationcode;
                                      d.location_name = "";
                                      d.location_des = "";
                                      //print("scann11");
                                      Alertdialog(d);
                                    }
                                  });
                                },
                                style: ButtonStyle(
                                    backgroundColor:
                                        MaterialStateProperty.all<Color>(
                                            Colors.green),
                                    shape: MaterialStateProperty.all<
                                            RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                    ))),
                                child: Center(
                                    child: Text(
                                  "Scan Barcode ",
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ))),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                        ],
                      )),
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

  callAPI(String search_text, int page) async {
    _updateStatus(true);
    Response res =
        await APIManager.shared.getLocation(context, search_text, page,"",() {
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
          if (_isFirstLoadRunning) {
            _isFirstLoadRunning = false;
          }
          if (_isLoadMoreRunning) {
            setState(() {
              _isLoadMoreRunning = false;
            });
          }
          if (res!.statusCode == 200) {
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
          } else {
            Map<String, dynamic> body = jsonDecode(res.body);
            //var data = body['data'];
            print(body['message']);
          }
        });

  }

  Alertdialog(LocationModel d1) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: RichText(
            text: TextSpan(
              text: 'Are you sure you want to link with ',
              style: TextStyle(fontSize: 14,color: Colors.black),
              children: <TextSpan>[
                TextSpan(
                    text: d1.location_code,
                    style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,)),
                TextSpan(text: ' storage location ?'),
              ],
            ),),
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
