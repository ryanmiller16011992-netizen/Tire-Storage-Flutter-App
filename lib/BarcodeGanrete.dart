import 'dart:typed_data';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';
import 'package:tirestorage/Reusable/Reusable.dart';

class BarcodeGanrete extends StatefulWidget {
  TireModel? data;

  BarcodeGanrete({Key? key, this.data}) : super(key: key);

  @override
  State<BarcodeGanrete> createState() => _BarcodeGanreteState();
}

String barcode_string = "";
//String location_date = "";

class _BarcodeGanreteState extends State<BarcodeGanrete> {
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
    barcode_string = "tire/" + widget.data!.id.toString();
    _screenviewevent("TireLabelPrintScreen", "TireLabelPrintScreen");

    /*  if (widget.data!.location_date != "") {
      DateTime parseDate = new DateFormat("yyyy-MM-dd HH:mm:ss")
          .parse(widget.data!.location_date.toString());
      var inputDate = DateTime.parse(parseDate.toString());
      var outputFormat = DateFormat('dd-MM-yyyy hh:mm:ss');
      location_date = outputFormat.format(inputDate);
    } else {
      location_date = "";
    }*/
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
          _sendAnalyticsEvent("TireLabelPrinted", "TireLabelPrinted");
        },
      ),
    );
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format, String title) async {
    final pdf = pw.Document(version: PdfVersion.pdf_1_4, compress: true);
    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.portrait,
        pageFormat: PdfPageFormat(
          6 * PdfPageFormat.inch,
          4 * PdfPageFormat.inch,
          marginAll: 0,
        ),
        build: (context) {
          return pw.Container(
            child: pw.Padding(
              padding: pw.EdgeInsets.all(0.0),
              child: pw.Container(
                child: pw.Padding(
                  padding: pw.EdgeInsets.only(
                      top: 10.0, bottom: 0, right: 0, left: 0),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisSize: pw.MainAxisSize.min,
                    children: [
                      pw.SizedBox(height: 15),
                      pw.Center(
                          child: pw.Padding(
                        padding: pw.EdgeInsets.only(left: 5, right: 5),
                        child: widget.data!.customer != null
                            ? _buildDynamicFontSizeText(
                                text:
                                    "" + widget.data!.customer_name.toString(),
                                maxFontSize: 26,
                                minFontSize: 10,
                                maxHeight: 50,
                                maxWidth: 220,
                                // Set the maximum font size
                              )
                            : pw.Text(
                                ""), /* widget.data!.customer != null
                            ? pw.Text(
                                "" + widget.data!.customer_name.toString().toUpperCase(),
                               maxLines: 1,
                                style: pw.TextStyle(
                                    fontSize: 20,

                                    fontWeight: pw.FontWeight.bold),
                              )
                            : pw.Text(""),*/
                      )),
                      pw.SizedBox(height: 15),
                      pw.Divider(height: 2),
                      pw.SizedBox(height: 15),
                      pw.Center(
                          child: pw.Padding(
                        padding: pw.EdgeInsets.only(left: 5, right: 5),
                        child: _buildDynamicFontSizeText(
                          text: widget.data!.vehicle.toString(),
                          maxFontSize: 26,
                          minFontSize: 10,
                          maxHeight: 50,
                          maxWidth: 220,
                          // Set the maximum font size
                        ),
                      )),
                      pw.SizedBox(height: 15),
                      pw.Divider(height: 2),
                      pw.SizedBox(height: 10),

                      pw.Center(
                        child: pw.Text(
                          "Tire Detail:", // widget.objTire!.model.toString(),
                          style: pw.TextStyle(
                              color: PdfColors.grey600,
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      // pw.Divider(height: 2),
                      /* pw.Padding(
                        padding: pw.EdgeInsets.only(left: 10),
                        child: pw.Row(children: [
                          pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                              "Brand: ",
                              // widget.objTire!.model.toString(),
                              style: pw.TextStyle(
                                  //color:  pw.Colors.black,
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.normal),
                            ),
                          ),
                          pw.Text(
                            widget.data!.brand.toString(),
                            // widget.objTire!.model.toString(),
                            style: pw.TextStyle(
                                //color:  pw.Colors.black,
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold),
                          ),
                        ]),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Padding(
                        padding: pw.EdgeInsets.only(left: 10),
                        child: pw.Row(children: [
                          pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                              "Model: ",
                              // widget.objTire!.model.toString(),
                              style: pw.TextStyle(
                                  //color:  pw.Colors.black,
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.normal),
                            ),
                          ),
                          pw.Text(
                            widget.data!.model.toString(),
                            // widget.objTire!.model.toString(),
                            style: pw.TextStyle(
                                //color:  pw.Colors.black,
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold),
                          ),
                        ]),
                      ),
                      pw.SizedBox(height: 5),

                      pw.Padding(
                        padding: pw.EdgeInsets.only(left: 10),
                        child: pw.Row(children: [
                          pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                              "Size: ",
                              // widget.objTire!.model.toString(),
                              style: pw.TextStyle(
                                  //color:  pw.Colors.black,
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.normal),
                            ),
                          ),
                          pw.Text(
                            widget.data!.width.toString(),
                            // widget.objTire!.model.toString(),
                            style: pw.TextStyle(
                                //color:  pw.Colors.black,
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold),
                          ),
                        ]),
                      ),
                      pw.SizedBox(height: 5),

                      pw.Padding(
                        padding: pw.EdgeInsets.only(left: 10),
                        child: pw.Row(children: [
                          pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                              "Depth: ",
                              // widget.objTire!.model.toString(),
                              style: pw.TextStyle(
                                  //color:  pw.Colors.black,
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.normal),
                            ),
                          ),
                          pw.Text(
                            widget.data!.thread_depth.toString(),
                            // widget.objTire!.model.toString(),
                            style: pw.TextStyle(
                                //color:  pw.Colors.black,
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold),
                          ),
                        ]),
                      ),
                      pw.SizedBox(height: 5),

                      pw.Padding(
                          padding: pw.EdgeInsets.only(left: 10),
                          child: pw.Row(children: [
                            pw.SizedBox(
                              width: 50,
                              child: pw.Text(
                                "Tin: ",
                                // widget.objTire!.model.toString(),
                                style: pw.TextStyle(
                                    //color:  pw.Colors.black,
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.normal),
                              ),
                            ),
                            pw.Text(
                              widget.data!.tin.toString(),
                              // widget.objTire!.model.toString(),
                              style: pw.TextStyle(
                                  //color:  pw.Colors.black,
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold),
                            ),
                          ])),
                          */

                      pw.Container(
                          //   margin: const EdgeInsets.all(10),
                          child: pw.Table(
                              columnWidths: {
                                0: pw.FlexColumnWidth(0.6),
                                1: pw.FlexColumnWidth(),
                              },
                              /*defaultColumnWidth: FixedColumnWidth(
                                  MediaQuery.of(context).size.width / 2 - 10),*/
                              defaultVerticalAlignment:
                                  pw.TableCellVerticalAlignment.middle,
                              border: pw.TableBorder.all(
                                color: PdfColors.grey500,
                                //style: BorderStyle.solid,
                                width: 1,
                              ),
                              children: [
                                pw.TableRow(
                                  children: [
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            "Brand: ",
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight:
                                                    pw.FontWeight.normal),
                                          ),
                                        )
                                      ],
                                    ),
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            widget.data!.brand.toString(),
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight: pw.FontWeight.bold),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                                pw.TableRow(
                                  children: [
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            "Model: ",
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight:
                                                    pw.FontWeight.normal),
                                          ),
                                        )
                                      ],
                                    ),
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            widget.data!.model.toString(),
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight: pw.FontWeight.bold),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                                pw.TableRow(
                                  children: [
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            "Size: ",
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight:
                                                    pw.FontWeight.normal),
                                          ),
                                        )
                                      ],
                                    ),
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            //"$width_s/$ratio_s$co$diameter_s
                                            widget.data!.width.toString() +
                                                "/" +
                                                widget.data!.aspect_ratio
                                                    .toString() +
                                                "R" +
                                                widget.data!.diameter
                                                    .toString(),
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight: pw.FontWeight.bold),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                                pw.TableRow(
                                  children: [
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            "Depth: ",
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight:
                                                    pw.FontWeight.normal),
                                          ),
                                        )
                                      ],
                                    ),
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            widget.data!.thread_depth
                                                .toString(),
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight: pw.FontWeight.bold),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                                pw.TableRow(
                                  children: [
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            "Tin: ",
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight:
                                                    pw.FontWeight.normal),
                                          ),
                                        )
                                      ],
                                    ),
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            widget.data!.tin.toString(),
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight: pw.FontWeight.bold),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                                pw.TableRow(
                                  children: [
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            "Storage date: ",
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight:
                                                    pw.FontWeight.normal),
                                          ),
                                        )
                                      ],
                                    ),
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                          padding: pw.EdgeInsets.all(5),
                                          child: pw.Text(
                                            widget.data!.location_date!,
                                            style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                                fontWeight: pw.FontWeight.bold),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                                pw.TableRow(
                                  decoration: pw.BoxDecoration(
                                      border: pw.Border(
                                          bottom: pw.BorderSide.none)),
                                  children: [
                                    pw.Column(
                                        crossAxisAlignment:
                                            pw.CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            pw.MainAxisAlignment.center,
                                        children: [
                                          pw.Center(
                                            child: pw.Text(
                                              "Item No: ",
                                              style: pw.TextStyle(
                                                //color:  pw.Colors.black,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                          pw.Text(
                                            "#" + widget.data!.id.toString(),
                                            // widget.objTire!.prod_code.toString(),
                                            style: pw.TextStyle(
                                              fontWeight: pw.FontWeight.bold,
                                              //color:  pw.Colors.black,
                                              fontSize: 18,
                                            ),
                                          ),
                                        ]),
                                    pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Padding(
                                            padding: pw.EdgeInsets.only(
                                                top: 10, bottom: 10),
                                            child: pw.Center(
                                              child: pw.ClipRRect(
                                                // borderRadius: BorderRadius.circular(15),
                                                child: pw.BarcodeWidget(
                                                    barcode: Barcode.code128(
                                                        useCode128B: true),
                                                    data: barcode_string,
                                                    drawText: false,
                                                    height: 60,
                                                    width: 100),
                                              ),
                                            ))
                                      ],
                                    ),
                                  ],
                                ),
                              ])),
                      /*   pw.SizedBox(height: 10),
                      pw.Divider(height: 2),*/
                      //  pw.SizedBox(height: 10),
                      /* pw.Expanded(
                          child: pw.Row(
                              crossAxisAlignment: pw.CrossAxisAlignment.center,
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceEvenly,
                              children: [
                            pw.Column(
                                crossAxisAlignment:
                                    pw.CrossAxisAlignment.center,
                                mainAxisAlignment: pw.MainAxisAlignment.center,
                                children: [
                                  pw.Text(
                                    "Item Number: ",
                                    style: pw.TextStyle(
                                      //color:  pw.Colors.black,
                                      fontSize: 16,
                                    ),
                                  ),
                                  pw.Text(
                                    "#" + widget.data!.id.toString(),
                                    // widget.objTire!.prod_code.toString(),
                                    style: pw.TextStyle(
                                      fontWeight: pw.FontWeight.bold,
                                      //color:  pw.Colors.black,
                                      fontSize: 18,
                                    ),
                                  ),
                                ]),
                            pw.VerticalDivider(width: 2,),
                            pw.Center(
                              child: pw.ClipRRect(
                                // borderRadius: BorderRadius.circular(15),
                                child: pw.BarcodeWidget(
                                    barcode: Barcode.code128(useCode128B: true),
                                    data: barcode_string,
                                    drawText: false,
                                    height: 60,
                                    width: 100),
                              ),
                            )
                          ]))*/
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

  pw.Widget _buildDynamicFontSizeText({
    required String text,
    required double maxWidth,
    required double maxHeight,
    required double minFontSize,
    required double maxFontSize,
  }) {
    double fontSize = maxFontSize;

    // Function to estimate the width of the text
    double calculateTextWidth(String text, double fontSize) {
      // Estimate average width of characters
      final avgCharWidth = 0.5; // Approximation: Adjust based on your font
      return text.length * avgCharWidth * fontSize;
    }

    // Function to calculate the height of the text
    double calculateTextHeight(double fontSize) {
      return fontSize; // For a single line of text, height is approximately equal to the font size
    }

    // Adjust the font size to fit within the specified width and height
    while (fontSize > minFontSize) {
      final textWidth = calculateTextWidth(text, fontSize);
      final textHeight = calculateTextHeight(fontSize);

      if (textWidth <= maxWidth && textHeight <= maxHeight) {
        break;
      }

      fontSize -= 1;
    }

    return pw.Text(
      text.toUpperCase(),
      maxLines: 1,
      style: pw.TextStyle(fontSize: fontSize, fontWeight: pw.FontWeight.bold),
    );
  }
}
