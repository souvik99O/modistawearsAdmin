import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:modistawearsadmin/pages/addproductpage.dart';
import 'package:modistawearsadmin/pages/statemanagement.dart';
import 'package:provider/provider.dart';

class imagepreviewer extends StatefulWidget {
  String imagename;
  Uint8List filebytes;
  imagepreviewer({super.key,required this.imagename,required this.filebytes});

  @override
  State<imagepreviewer> createState() => _imagepreviewerState();
}

class _imagepreviewerState extends State<imagepreviewer> {

  @override
  Widget build(BuildContext context) {
    return Consumer<statemanagement>(builder: (context, c, child) => Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            color: Colors.grey,
            height: 50,
            width: 50,
            child: Image.memory(widget.filebytes,fit: BoxFit.cover),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        Expanded(
            child: Container(
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(10)),
              height: 50,
              child: Row(
                children: [
                  Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 25.0),
                        child: Text(widget.imagename),
                      )),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: MaterialButton(
                      height: double.infinity,
                      elevation: 0,
                      onPressed: () {
                        setState(() {
                          c.setflag(0);
                        });
                      },
                      child: Text("Remove",style: TextStyle(color: Colors.white),),
                      color: Colors.redAccent,
                    ),
                  )
                ],
              ),
            )),
      ],
    ),);
  }
}
