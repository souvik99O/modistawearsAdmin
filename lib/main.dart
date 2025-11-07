import 'package:flutter/material.dart';
import 'package:modistawearsadmin/pages/mainpage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:modistawearsadmin/pages/statemanagement.dart';
import 'package:modistawearsadmin/utils/authpage.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<statemanagement>(
          create: (context) => statemanagement(),
        )
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Modista Wears Dashboard',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Color(0xFFF5F5F5),
        ),
        home: authpage(),
      ),
    );
  }
}
