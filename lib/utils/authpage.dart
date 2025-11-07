import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:modistawearsadmin/pages/Loginpage.dart';
import 'package:modistawearsadmin/pages/errorpage.dart';
import 'package:modistawearsadmin/pages/mainpage.dart';
class authpage extends StatelessWidget {
  late User user;

  authpage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Show loading indicator while StreamBuilder is connecting
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          // Check if user is logged in
          if (snapshot.hasData) {
            User user = snapshot.data!;
            return FutureBuilder<bool>(
                future: checkrole(user),
                builder: (context, roleSnapshot) {
                  // Show loading while checking role
                  if (roleSnapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  // Navigate based on role
                  if (roleSnapshot.hasData && roleSnapshot.data == true) {
                    return mainpage();
                  } else {
                    return errorpage();
                  }
                }
            );
          } else {
            return Loginpage();
          }
        },
      ),
    );
  }


  //retrieving from the DB--------------------------------------user and their roles-------------------
  Future<bool> checkrole(User user) async {

    QuerySnapshot snapshot= await FirebaseFirestore.instance.collection("Users").get();

    for(int i=0; i<snapshot.docs.length;i++)
      {
        if(snapshot.docs[i].get("email")==user.email &&
          snapshot.docs[i].get("role")=="admin")
          {
            return true;
          }
      }
    return false;

    // for( var doc in snapshot.docs)
    //   {
    //     if(doc["email"]==user.email && doc['role']=="admin")
    //       {
    //         return true;
    //       }
    //   }

  }


}
