import 'dart:io';

import 'package:watch_city/widgets/button/rounded_elevated_button.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';

import '../constants/colors.dart';
import '../model/report_model.dart';
import 'bild_divider.dart' show BuildDivider;
import 'text/build_text.dart';

class ReportCard extends StatefulWidget {
  const ReportCard({
    super.key,
    required this.size,
    required this.onAttachImage,
    required this.onAccept,
    required this.onCancel,
    this.previewFile,
    this.onClearImage,
    required this.reportModel,
  });

  final Size size;
  final VoidCallback onAttachImage;
  final VoidCallback onAccept;
  final VoidCallback onCancel;
  final PlatformFile? previewFile;
  final VoidCallback? onClearImage;
  final ReportModel reportModel;

  @override
  State<ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<ReportCard> {
  List<Placemark> placemarks = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Widget buildPreview() {
      if (widget.previewFile == null) {
        return const SizedBox.shrink();
      }

      final double height = 150;
      final BoxDecoration boxDecoration = BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kGrayColor),
      );

      if (widget.previewFile!.bytes != null) {
        return Stack(
          children: <Widget>[
            Container(
              height: height,
              width: double.infinity,
              decoration: boxDecoration,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  widget.previewFile!.bytes!,
                  fit: BoxFit.fitWidth,
                  width: double.infinity,
                ),
              ),
            ),
            if (widget.onClearImage != null)
              Positioned(
                right: 6,
                top: 6,
                child: Material(
                  color: Colors.black26,
                  shape: const CircleBorder(),
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                    onPressed: widget.onClearImage,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                ),
              ),
          ],
        );
      } else if (widget.previewFile!.path != null &&
          widget.previewFile!.path!.isNotEmpty) {
        return Stack(
          children: <Widget>[
            Container(
              height: height,
              width: double.infinity,
              decoration: boxDecoration,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(widget.previewFile!.path!),
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),
            if (widget.onClearImage != null)
              Positioned(
                right: 6,
                top: 6,
                child: IconButton(
                  onPressed: widget.onClearImage,
                  icon: CircleAvatar(
                    backgroundColor: Colors.black,
                    child: Icon(Icons.close, color: kWhiteColor),
                  ),
                ),
              ),
          ],
        );
      } else {
        return Container(
          height: height,
          width: double.infinity,
          decoration: boxDecoration,
          child: const Center(child: Icon(Icons.image_not_supported)),
        );
      }
    }

    return Container(
      width: widget.size.width,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              "พิกัด",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.43,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(15)),
                border: Border.all(color: kGrayColor, width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  BuildText(
                    icon: Icons.pin_drop_sharp,
                    msg: "${widget.reportModel.Address}",
                  ),
                  const BuildDivider(),
                  const BuildText(
                    icon: Icons.person_outline_outlined,
                    msg: "สมใจ ใจดี",
                  ),
                  const BuildDivider(),
                  const BuildText(icon: Icons.warning_amber, msg: "ไฟป่า"),
                  const BuildDivider(),
                  BuildText(
                    icon: Icons.list,
                    msg: "${widget.reportModel.Area}",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Preview area
            buildPreview(),
            if (widget.previewFile != null) const SizedBox(height: 8),
            RoundedElevatedButton(
              onPressed: widget.onAttachImage,
              label: "รูปภาพประกอบ",
              backgroundColor: kWhiteColor,
              textColor: kBlackColor,
              borderRadius: 10,
              side: const BorderSide(color: kGrayColor, width: 1),
            ),

            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: RoundedElevatedButton(
                    label: "รับเรื่อง",
                    onPressed: widget.onAccept,
                    backgroundColor: kGreenColor,
                    textColor: kWhiteColor,
                    borderRadius: 16,
                    fullWidth: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RoundedElevatedButton(
                    label: "ยกเลิก",
                    onPressed: widget.onCancel,
                    backgroundColor: kRedColor,
                    textColor: kWhiteColor,
                    borderRadius: 16,
                    fullWidth: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
