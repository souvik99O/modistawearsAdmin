
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:modistawearsadmin/pages/mainpage.dart';
import 'package:modistawearsadmin/utils/authpage.dart';


class Loginpage extends StatefulWidget {
  bool ch=false;
  // GestureTapCallback ontap;

  Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {


  TextEditingController  passwordcontroller = TextEditingController();
  TextEditingController  useremailcontroller = TextEditingController();

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: HexColor("f0f0f0"),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 300,
              child: Stack(
                alignment: Alignment(0, -0.12),
                children: [
                  Container(
                    height: 300,
                    width: double.infinity,
                    child: Image.asset(
                      "assets/images/headlg.png",
                      fit: BoxFit.cover,
                    ),
                  ),

                  // Use Align or Positioned for proper placement
                  Positioned(
                    top: 95,
                    left: 35,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              "assets/images/logoborder.webp",
                              width: 38,
                              color: Colors.white,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Modista Wears",
                              style: GoogleFonts.kiteOne(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: 5), // spacing between texts
                        Text(
                          "Style that speaks for you",
                          style: GoogleFonts.kiteOne(
                            color: Colors.white70,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 28),
                        Text(
                          "Sign in to your Admin Account",
                          style: GoogleFonts.rajdhani(
                              color: Colors.white,
                              fontSize: 48,
                              height: 1.1,
                              fontWeight: FontWeight.bold),
                        ),

                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 33.0, top: 38),
              child: Text("Email",
                  style: GoogleFonts.roboto(
                      fontSize: 15, color: HexColor("6e6d6d"))),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 33.0, top: 8, right: 33),
              child: TextField(
                controller: useremailcontroller,
                decoration: InputDecoration(
                    contentPadding: EdgeInsets.all(8),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.black)),
                    hintText: "abc@gmail.coms",
                    hintStyle: TextStyle(color: HexColor("bfbfbf")),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(width: 2))),
                style: TextStyle(color: Colors.black,fontSize: 15),keyboardType: TextInputType.emailAddress,
                cursorColor: Colors.black,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 33.0, top: 20),
              child: Text("Password",
                  style: GoogleFonts.roboto(
                      fontSize: 15, color: HexColor("6e6d6d"))),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 33.0, top: 8, right: 33),
              child: TextField(
                  controller: passwordcontroller,
                  decoration: InputDecoration(
                      contentPadding: EdgeInsets.all(8),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.black)),
                      hintText: "*******",
                      hintStyle: TextStyle(color: HexColor("bfbfbf")),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(width: 2))),
                  style: TextStyle(color: Colors.black,fontSize: 15),obscureText: true,
                  cursorColor: Colors.black
              ),
            ),


            Padding(
              padding: const EdgeInsets.only(left: 20.0, top: 8, right: 39),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(activeColor: Colors.black,side: BorderSide(color: Colors.black),checkColor: Colors.white,value: widget.ch, onChanged: (value) {  setState(() {widget.ch=!widget.ch;});}),
                      Text("Remember Me",style: TextStyle(color: Colors.black),)
                    ],
                  ),
                  Text("Forgot Password",style: TextStyle(color: Colors.black),)
                ],
              ),
            ),

            Padding(
                padding: const EdgeInsets.only(left: 34.0,top: 23,right: 33),
                child: GestureDetector(
                  onTap: () {
                    signin();
                  },
                  child: Container(width: double.infinity ,height: 50,decoration: BoxDecoration(color: Colors.black,borderRadius: BorderRadius.circular(10)),
                    child: Center(
                      child: Text("Sign In",
                          style: GoogleFonts.roboto(
                              fontSize: 18, color: HexColor("ffffff"))),
                    ),),
                )
            ),






          ],
        ),
      ),
    );
  }

  void signin() async {
    // Show loading spinner
    showDialog(
      context: context,
      barrierDismissible: false, // prevent dismiss by tapping outside
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: useremailcontroller.text.trim(),
        password: passwordcontroller.text.trim(),
      );

      Navigator.pop(context);// close loading dialog on success
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => authpage(),));
    }

    on FirebaseAuthException catch (e) {
      Navigator.pop(context); // close loading dialog on error
      String message = "";
      if (e.code == 'user-not-found') {
        message = "No user found with this email.";
      } else if (e.code == 'wrong-password') {
        message = "Incorrect password. Please try again.";
      } else {
        message = "An error occurred: Wrong Email or Password";
      }

      // Show error message in dialog
      showDialog(context: context,
        builder:(context) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text("Login Failed"),
          content: Text(message),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),);
    }
  }
}
