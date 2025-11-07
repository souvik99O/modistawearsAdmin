import 'package:flutter/material.dart';
import 'package:modistawearsadmin/pages/Loginpage.dart';
class errorpage extends StatelessWidget {
  const errorpage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body:  Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Center(
            child: Text(
              "!! This site is for Admins Only.",
              style: TextStyle(fontSize: 20, color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),

          MaterialButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Loginpage(),)), color: Colors.grey,child: Text("Go Back"),)
        ],
      )

    );
  }
}
