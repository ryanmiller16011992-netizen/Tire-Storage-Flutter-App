import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import 'APIManager/APIManager1.dart';
import 'ModelClass/HistoryModel.dart';
import 'ModelClass/TireModel.dart';

class ActionHistory extends StatefulWidget {
  const ActionHistory({super.key});

  @override
  State<ActionHistory> createState() => _ActionHistoryState();
}

class _ActionHistoryState extends State<ActionHistory> {
  late ScrollController _controller;
  List<HistoryModel> historyarr = [];
  TextEditingController searchController = new TextEditingController();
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
    _screenviewevent("ActionHistoryScreen", "ActionHistoryScreen");
    historyarr.clear();
    _firstLoad();
    _controller = ScrollController()..addListener(_loadMore);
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
        appBar: AppBar(
            centerTitle: true,
            elevation: 0,
            iconTheme: const IconThemeData(
              color: Colors.black,
            ),
            title: Text(
              "Action History",
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black),
            ),
            backgroundColor: Colors.transparent),
        backgroundColor: Colors.white,
        body: Column(
          children: [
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
                        historyarr.clear();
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
                          historyarr.clear();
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
            (_isFirstLoadRunning == false && msg != "")
                ? Expanded(
                    child: Center(
                      child: Text(msg),
                    ),
                  )
                : (_isFirstLoadRunning == false && historyarr.length == 0)
                    ? Expanded(
                        child: Center(
                          child: Text("Data not available"),
                        ),
                      )
                    : Expanded(
                        child: ListView.separated(
                          controller: _controller,
                          itemCount: historyarr.length,
                          separatorBuilder: (BuildContext context, int index) {
                            return const SizedBox(height: 0);
                          },
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.only(
                                bottom: 0, right: 10, left: 10),
                            child: Container(
                              width: MediaQuery.of(context).size.width - 20,
                              //height: 90,
                              decoration: BoxDecoration(
                                border: Border(
                                  top:
                                      BorderSide(color: Colors.black, width: 1),
                                  bottom: index == historyarr.length - 1
                                      ? BorderSide(
                                          color: Colors.black, width: 1)
                                      : BorderSide(
                                          color: Colors.black, width: 0),
                                  right:
                                      BorderSide(color: Colors.black, width: 1),
                                  left:
                                      BorderSide(color: Colors.black, width: 1),
                                ),
                                color: Colors.white,
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(right: 5.0, left: 5),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      historyarr[index].remarks.toString(),
                                      style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.normal),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                    Text(
                                      historyarr[index].created_at.toString(),
                                      style: GoogleFonts.outfit(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.normal),
                                    ),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: Text(
                                        historyarr[index]
                                            .created_human_date
                                            .toString(),
                                        style: GoogleFonts.outfit(
                                            color: Colors.grey,
                                            fontSize: 10,
                                            fontWeight: FontWeight.normal),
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
          ],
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

    callAPI(searchController.text, _page);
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
      callAPI(searchController.text, _page);
    }
  }

  String msg = "";

  callAPI(String search_text, int page) async {
    _updateStatus(true);

    Response res =
        await APIManager.shared.getHistory(context, search_text, page, () {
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
      print("tire product");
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
        msg = "";
        //productarr.addAll(data);
        print(res.statusCode);
        print(res.body);
        Map<String, dynamic> body = jsonDecode(res.body);
        var data = body['data'];

        List<HistoryModel> product =
            (data as List).map((d) => HistoryModel.fromJson(d)).toList();

        if (product.isNotEmpty) {
          historyarr.addAll(product);
        } else {
          setState(() {
            _hasNextPage = false;
          });
        }
        print(historyarr.length);
      } else if (res.statusCode == 500) {
        Map<String, dynamic> body = jsonDecode(res.body);
        msg = body['message'];
      } else {
        msg = "";
        Map<String, dynamic> body = jsonDecode(res.body);
        //var data = body['data'];
        //print(body['message']);
      }
    });
  }
}
