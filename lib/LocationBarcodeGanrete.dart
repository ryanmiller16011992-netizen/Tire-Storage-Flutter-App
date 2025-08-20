import 'dart:typed_data';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:tirestorage/ModelClass/LocationModel.dart';
import 'package:tirestorage/Reusable/Reusable.dart';

class LocationBarcodeGanrete extends StatefulWidget {
  LocationModel? data;

  LocationBarcodeGanrete({Key? key, this.data}) : super(key: key);

  @override
  State<LocationBarcodeGanrete> createState() => _LocationBarcodeGanreteState();
}

String barcode_string = "";

class _LocationBarcodeGanreteState extends State<LocationBarcodeGanrete> {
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
    barcode_string = "location/"+widget.data!.id.toString() /*+
        "/" +
        widget.data!.location_code.toString()*/;
    _screenviewevent("LocationLabelPrintScreen", "LocationLabelPrintScreen");

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Reusable.appBar(
        Text(
          "",
          style: GoogleFonts.outfit(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation1: true,
      ),
      body: PdfPreview(
        build: (format) => _generatePdf(format, ""),
        allowSharing: false,
        allowPrinting: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        onPrinted: (BuildContext c) {
          _sendAnalyticsEvent("LocationLabelPrinted", "LocationLabelPrinted");
        },
      ),
    );
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format, String title) async {
    final pdf = pw.Document(version: PdfVersion.pdf_1_4, compress: true);
    pdf.addPage(
      pw.Page(
        //pageFormat: PdfPageFormat.a4.landscape,
        orientation: pw.PageOrientation.portrait,
        pageFormat: PdfPageFormat(
          6 * PdfPageFormat.inch,
          4 * PdfPageFormat.inch,
          marginAll: 0,
        ),
        build: (context) {
          return pw.Container(
            child: pw.Padding(
              padding: pw.EdgeInsets.all(10.0),
              child: pw.Container(
                child: pw.Padding(
                  padding: pw.EdgeInsets.only(
                      top: 0.0, bottom: 0, right: 0, left: 0),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                    children: [
                      pw.Center(
                        child: pw.Text(
                          "" + widget.data!.location_name.toString(),
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                              fontSize: 28, fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Divider(height: 2),
                      pw.Center(
                        child: pw.Text(
                          "" + widget.data!.location_code.toString(),
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                              fontSize: 24, fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Divider(height: 2),

                      pw.Center(
                        child: pw.ClipRRect(
                          // borderRadius: BorderRadius.circular(15),
                          child: pw.BarcodeWidget(
                              barcode: Barcode.code128(useCode128B: true),
                              data: barcode_string,
                              drawText: false,
                              height: 60,
                              width: 160),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    return pdf.save();
  }
}
