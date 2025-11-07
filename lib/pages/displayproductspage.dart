import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:modistawearsadmin/components/imagepreviewer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modistawearsadmin/pages/statemanagement.dart';
import 'dart:typed_data';

import 'package:provider/provider.dart';



class displayproductspage extends StatefulWidget {


  @override
  State<displayproductspage> createState() => _displayproductspageState();
}

class _displayproductspageState extends State<displayproductspage> {

  Uint8List filebytes=Uint8List(0);
  FilePickerResult? img;
  bool isLoading=false;


  String imgname="";
  String imageurl = "";
  TextEditingController namecontroller = TextEditingController();
  TextEditingController typecontroller = TextEditingController();
  TextEditingController descriptioncontroller = TextEditingController();
  TextEditingController longdescriptioncontroller = TextEditingController(); // Added controller
  TextEditingController podcontroller = TextEditingController();
  TextEditingController additemcountcontroller = TextEditingController();
  TextEditingController pricecountcontroller = TextEditingController();
  TextEditingController discountcontroller = TextEditingController(); // Added controller

  // Key highlights controllers
  TextEditingController designController = TextEditingController();
  TextEditingController fitController = TextEditingController();
  TextEditingController neckController = TextEditingController();
  TextEditingController occasionController = TextEditingController();
  TextEditingController sleevestyleController = TextEditingController();
  TextEditingController washcareController = TextEditingController();

  // Colors and tags controllers
  TextEditingController colorsController = TextEditingController();
  TextEditingController tagsController = TextEditingController();

  bool vxxl = false;
  bool vxl = false;
  bool vl = false;
  bool vm = false;
  bool vs = false;
  bool vxs = false;


  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
        body: Consumer<statemanagement>(builder: (context, c, child) => Expanded(
          child:SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Align(
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  //------------------------------ui of image upload section--------------------------------
                  DottedBorder(
                    borderType: BorderType.RRect,
                    radius: const Radius.circular(10),
                    dashPattern: const [7, 5],
                    color: Colors.grey,
                    strokeWidth: 1.5,
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      color: Colors.white,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(icon: Icon(Icons.add, size: 50),
                              color: Colors.black54,
                              onPressed: () {
                                pickimage();
                              },),
                            const Text(
                              "Browse Or Drop Product Image Here.",
                              style: TextStyle(fontSize: 20, color: Colors.grey),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 20,),


                  c.flag==1?imagepreviewer(imagename: imgname, filebytes: filebytes):const SizedBox.shrink(),
                  //------------------------------ui of image upload section ends--------------------------



                  const SizedBox(
                    height: 35,
                  ),
                  //------------------------------ui of basic product details---------------------------
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  "Product Name",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*",style: TextStyle(color: Colors.red),)
                              ],
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: namecontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  "Product Type",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*",style: TextStyle(color: Colors.red),)
                              ],
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            TextField(

                              controller: typecontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "POD Rate",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*",style: TextStyle(color: Colors.red),)
                              ],
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: podcontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Customer Price",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*",style: TextStyle(color: Colors.red),)
                              ],
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: pricecountcontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Count",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*",style: TextStyle(color: Colors.red),)
                              ],
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: additemcountcontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Product Description",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: descriptioncontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  //------------------------------ui of basic product details ends---------------------

                  SizedBox(
                    height: 20,
                  ),

                  //------------------------------ui of additional product details---------------------
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Long Description",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: longdescriptioncontroller,
                              maxLines: 3,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Discount (%)",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: discountcontroller,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  //------------------------------ui of additional product details ends---------------

                  SizedBox(
                    height: 20,
                  ),
                  //------------------------------ui of key highlights------------------------------
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Key Highlights",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Design",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                TextField(
                                  controller: designController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Fit",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                TextField(
                                  controller: fitController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Neck",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                TextField(
                                  controller: neckController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Occasion",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                TextField(
                                  controller: occasionController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Sleeve Style",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                TextField(
                                  controller: sleevestyleController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Wash Care",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                TextField(
                                  controller: washcareController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  //------------------------------ui of key highlights ends------------------------

                  SizedBox(
                    height: 20,
                  ),
                  //------------------------------ui of colors and tags section------------------
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Colors (comma separated)",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: colorsController,
                              decoration: InputDecoration(
                                hintText: "Red, Blue, Green",
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Tags (comma separated)",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            TextField(
                              controller: tagsController,
                              decoration: InputDecoration(
                                hintText: "summer, casual, party",
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  //------------------------------ui of colors and tags section ends------------

                  SizedBox(
                    height: 25,
                  ),
                  //------------------------------ui of sizes section--------------------------
                  Row(
                    children: [
                      Text(
                        "Sizes Available : ",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vxxl,
                        onChanged: (value) {
                          setState(() {
                            vxxl = !vxxl;
                          });
                        },
                      ),
                      Text("XXL"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vxl,
                        onChanged: (value) {
                          setState(() {
                            vxl = !vxl;
                          });
                        },
                      ),
                      Text("XL"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vl,
                        onChanged: (value) {
                          setState(() {
                            vl = !vl;
                          });
                        },
                      ),
                      Text("L"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vm,
                        onChanged: (value) {
                          setState(() {
                            vm = !vm;
                          });
                        },
                      ),
                      Text("M"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vs,
                        onChanged: (value) {
                          setState(() {
                            vs = !vs;
                          });
                        },
                      ),
                      Text("S"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vxs,
                        onChanged: (value) {
                          setState(() {
                            vxs = !vxs;
                          });
                        },
                      ),
                      Text("XS"),
                    ],
                  ),
                  //------------------------------ui of sizes section ends--------------------

                  SizedBox(height: 25),
                  //------------------------------submit button section----------------------
                  SizedBox(
                      width: double.infinity,
                      child: MaterialButton(
                        onPressed: () {
                          addproducttodb();
                        },
                        color: Colors.green,
                        child: const Text(
                          "Submit",
                          style: TextStyle(color: Colors.white),
                        ),
                      ))
                  //------------------------------submit button section ends----------------
                ],
              ),
            ),
          ),



        ),),
      );

  }


  // Future<void> addimage() async {
  //
  //   /*
  //   Step 1. pick the image using a image picker library
  //   Step 2. upload the image to the fire storage
  //   Step 3. get the url of uploaded image
  //   Step 4. store the url in firestore
  //   step 5.display the image
  //   */
  //
  // }


  String productidgenerator() {
    String prodid;
    String iterables = "ABCDEFGHIJKLMNOPQRSTUVWXYZ123456789";
    Random rand = Random();
    prodid =
    "prd_${typecontroller.text[0].toUpperCase()}_${List.generate(
        5, (index) => iterables[rand.nextInt(iterables.length)]).join()}";

    return prodid;
  }

  List checksizes() {
    List sizes = [];
    if (vxxl == true) {
      sizes.add("XXL");
    }
    if (vxl == true) {
      sizes.add("XL");
    }
    if (vl == true) {
      sizes.add("L");
    }
    if (vm == true) {
      sizes.add("M");
    }
    if (vs == true) {
      sizes.add("S");
    }
    if (vxs == true) {
      sizes.add("XS");
    }
    return sizes;
  }

  // New function to process colors input
  List<String> checkcolors() {
    if (colorsController.text.isEmpty) {
      return [];
    }
    // Split by comma and trim whitespace
    return colorsController.text.split(',').map((color) => color.trim()).toList();
  }

  // New function to process tags input
  List<String> fetchtags() {
    if (tagsController.text.isEmpty) {
      return [];
    }
    // Split by comma and trim whitespace
    return tagsController.text.split(',').map((tag) => tag.trim()).toList();
  }

  // New function to create key highlights map
  Map<String, String> fetchkeyhighlights() {
    return {
      "design": designController.text.trim(),
      "fit": fitController.text.trim(),
      "neck": neckController.text.trim(),
      "occasion": occasionController.text.trim(),
      "sleevestyle": sleevestyleController.text.trim(),
      "washcare": washcareController.text.trim(),
    };
  }


  Future<void> addproducttodb() async {
    if (namecontroller.text == "" ||
        typecontroller.text == "" ||
        podcontroller.text == "" ||
        pricecountcontroller.text == "" ||
        additemcountcontroller.text == "") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("fill the required fields"), duration: Duration(seconds: 1)),
      );
      return;
    }

    _showLoadingDialog();

    // Generate product ID once
    String productId = productidgenerator();

    // Upload image
    Reference ref = FirebaseStorage.instance.ref();
    Reference refimages = ref.child("images");
    Reference imageAref = refimages.child((img!.files.first.name));

    try {
      TaskSnapshot task = await imageAref.putData(filebytes, SettableMetadata(contentType: 'image/png'));
      imageurl = await imageAref.getDownloadURL();
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(200),
        elevation: 2,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.redAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(e.message!),
      ));
      Navigator.pop(context); // Close loading dialog on error
      return;
    }

    // Prepare product data map
    final Map<String, dynamic> productData = {
      "name": namecontroller.text.trim(),
      "type": typecontroller.text.trim(),
      "description": descriptioncontroller.text.trim(),
      "longDescription": longdescriptioncontroller.text.trim(),
      "pod rate": podcontroller.text.trim(),
      "productid": productId,
      "additemcount": additemcountcontroller.text.trim(),
      "priceBYcustomer": pricecountcontroller.text.trim(),
      "sizes": checksizes(),
      "imageurl": imageurl,
      "colors": checkcolors(),
      "discount": discountcontroller.text.trim(),
      "keyhighlights": fetchkeyhighlights(),
      "tags": fetchtags(),
    };

    // Write to both collections with the same productid
    await FirebaseFirestore.instance.collection("display_products").doc(productId).set(productData);
    await FirebaseFirestore.instance.collection("products").doc(productId).set(productData);

    // Clear controllers and reset UI (your existing code)
    namecontroller.clear();
    descriptioncontroller.clear();
    longdescriptioncontroller.clear();
    additemcountcontroller.clear();
    pricecountcontroller.clear();
    podcontroller.clear();
    typecontroller.clear();
    discountcontroller.clear();
    longdescriptioncontroller.clear();
    designController.clear();
    fitController.clear();
    neckController.clear();
    occasionController.clear();
    sleevestyleController.clear();
    washcareController.clear();
    colorsController.clear();
    tagsController.clear();

    setState(() {
      vxxl = false;
      vxl = false;
      vl = false;
      vm = false;
      vs = false;
      vxs = false;
    });
    Provider.of<statemanagement>(context, listen: false).setflag(0);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 630, left: 250, right: 250),
        elevation: 2,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: const Text("Product added"),
      ),
    );
  }



  Future<void> pickimage() async {
    img = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png','webp'],
      allowMultiple: false,
      withData: true, // very important for web
    );
    if (img == null) return;
    setState(() {
      Provider.of<statemanagement>(context,listen: false).flag=1;
      filebytes = img!.files.first.bytes!;
      imgname =img!.files.first.name;
    });

  }
  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      },
    );
  }




}
