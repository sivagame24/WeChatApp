import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:we_chat/api/api.dart';
import 'package:we_chat/main.dart';
import 'package:we_chat/screens/auth/login_screen.dart';
import 'package:we_chat/screens/home_screen.dart';

//splash screen

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State <SplashScreen> createState() =>  SplashScreenState();
}

class  SplashScreenState extends State <SplashScreen> {


  @override
  void initState(){
    super.initState();
    Future.delayed(const Duration(seconds: 2),(){

      //exit full screen
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white , statusBarColor: Colors.white
      ));
          

          if(APIs.auth.currentUser != null){
             log('\nUser: ${APIs.auth.currentUser}');
            //navigate to home screen  
            // ignore: use_build_context_synchronously
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
          }else{
            //navigate to login screen  
            // ignore: use_build_context_synchronously
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
          }      
    });
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return Scaffold(
      //app bar
      appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const Text('Welcome to We Chat'),
      elevation: 50,
      ),
      body: Stack(children: [
        Positioned(
          top: mq.height *.15,
          right: mq.width *0.3,
          width: mq.width *.4,
          child: Image.asset('images/icon.png')),
        Positioned(
          bottom: mq.height *.15,
          //left: mq.width *0.148,
          width: mq.width,
          //height: mq.height * 0.06,
          child: const Text('MADE IN INDIA WITH ❤️', 
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.black87, letterSpacing: .5),)),
          ],),
    );
  }
}