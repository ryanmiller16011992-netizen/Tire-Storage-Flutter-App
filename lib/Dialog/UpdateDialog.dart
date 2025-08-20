import 'dart:io';

import 'package:flutter/material.dart';
import 'package:new_version_plus/new_version_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateDialog extends StatelessWidget {
  final NewVersionPlus newVersion;

  UpdateDialog({required this.newVersion});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(

        title: Text("Tire Storage is out of date",
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              "assets/update.png",
              height: 150,
              fit: BoxFit.contain,
            ),
            SizedBox(
              height: 20,
            ),
            Text(
              "New Version is now available",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(
              height: 10,
            ),
            Text(
              "Please click the button below to update the application ",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.normal,
                  fontSize: 14),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue, // background
              ),
              onPressed: () {
                Platform.isIOS
                    ? newVersion.launchAppStore(
                        "https://apps.apple.com/app/apple-store/id6670739494",
                        launchMode: LaunchMode
                            .externalApplication) // Assuming NewVersionPlus has a method to launch the update:
                    : newVersion.launchAppStore(
                        "https://play.google.com/store/apps/details?id=com.tirestorage",
                        launchMode: LaunchMode
                            .externalApplication);

                // Assuming NewVersionPlus has a method to launch the update
              },
              child: Text(
                "Update application",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
