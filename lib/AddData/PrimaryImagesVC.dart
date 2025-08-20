import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:tirestorage/APIManager/APIManager1.dart';
import 'package:tirestorage/Global/Constant.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';
import 'package:tirestorage/Reusable/Reusable.dart';

class PrimaryImagesVC extends StatefulWidget {
  List<ImageList> imgs;
  PrimaryImagesVC({Key? key, required this.imgs}) : super(key: key);

  @override
  State<PrimaryImagesVC> createState() => _PrimaryImagesVCState();
}

class _PrimaryImagesVCState extends State<PrimaryImagesVC> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool isLoading = false;

  _updateStatus(bool load) {
    setState(() {
      isLoading = load;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: Reusable.appBar(
        Text(
          "Images",
          style: TextStyle(
            color: Palette.appColor,
          ),
        ),
      ),
      body: ModalProgressHUD(
        inAsyncCall: isLoading,
        progressIndicator: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.black), // Set the loader color to black
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: GridView.builder(
              itemCount: widget.imgs.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 24.0,
                mainAxisSpacing: 24.0,
              ),
              itemBuilder: (BuildContext context, int index) {
                return InkWell(
                  onTap: () async {
                    _updateStatus(true);
                    Response res = await APIManager.shared.setPrimaryImg(
                        context,
                        widget.imgs[index].id.toString(),
                        widget.imgs[index].ownerId.toString());
                    _updateStatus(false);
                    if (res.statusCode == 200) {
                      Navigator.of(_scaffoldKey.currentContext!).pop();
                      topMsg(_scaffoldKey.currentContext!,"Successfully added primary image", 4, false);
                    } else {
                      topMsg(_scaffoldKey.currentContext!, "Try again!", 4, true);
                    }
                  },
                  child: Image.network(
                    widget.imgs[index].image!,
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
