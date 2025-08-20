import 'dart:io';

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tirestorage/ModelClass/TireModel.dart';

import '../Global/Constant.dart';

class FullScreenImagePage extends StatefulWidget {
  FullScreenImagePage({Key? key, required this.product}) : super(key: key);

  TireModel? product;

  @override
  State<FullScreenImagePage> createState() => _FullScreenImagePageState();
}

class _FullScreenImagePageState extends State<FullScreenImagePage> {
  final controller = PageController(viewportFraction: 1, keepPage: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: Column(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height-20,
              width: MediaQuery.of(context).size.width,
              child: PageView.builder(
                controller: controller,
                itemCount:
                widget.product!.imageList!.length,
                itemBuilder: (context, index) =>
                    PhotoView(

                        imageProvider: NetworkImage(
                          widget.product!
                              .imageList![index].image!,
                        )),
                // ),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            SmoothPageIndicator(
              controller: controller,
              count: widget.product!.imageList!.length,
              effect: const WormEffect(
                dotHeight: 10,
                dotWidth: 10,
                type: WormType.thinUnderground,
              ),
            ),
          ],
        ),
      ),
    );/*SizedBox(
      // height: 300.0,
     // width: MediaQuery.of(context).size.width,
      child: PageIndicatorContainer(
        key: key,
        indicatorSelectorColor: Palette.appColor,
        indicatorColor: Colors.grey,
        align: IndicatorAlign.bottom,
        length: widget.product!.imageList!.length,
        indicatorSpace: 10.0,
        child: PageView.builder(
            itemCount: widget.product!.imageList!.length,

            itemBuilder: (context, index) => PhotoView(
                imageProvider: NetworkImage(
                    widget.product!.imageList![index].image!,

                )))

      ),
    );*/
  }
}
