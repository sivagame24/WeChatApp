import 'dart:developer';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:we_chat/api/api.dart';
import 'package:we_chat/helper/dialogs.dart';
import 'package:we_chat/main.dart';
import 'package:we_chat/screens/home_screen.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State <LoginScreen> createState() =>  LoginScreenState();
}

class  LoginScreenState extends State <LoginScreen> {

  bool isAnimate = false;

  @override
  void initState(){
    super.initState();
    Future.delayed(const Duration(milliseconds: 500),(){
      setState(() {
        isAnimate = true;
      });
    });
  }

  _handleGoogleBtnClick(){
    Dialogs.showProgressBar(context);
    _signInWithGoogle().then((user) async {
      //for hiding progress bar
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
      if(user != null){
        log('\nUser: ${user.user}');
        log('\nUserAdditionalInfo: ${user.additionalUserInfo}');

        if((await APIs.userExists())){
            // ignore: use_build_context_synchronously
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
        }else{
          APIs.createUser().then((value){
            // ignore: use_build_context_synchronously
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
          });
        }
      }
    });
  }

  Future<UserCredential?>_signInWithGoogle() async{
    try{
      await InternetAddress.lookup('google.com');
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

    final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth?.accessToken,
      idToken: googleAuth?.idToken,
    );

    return await APIs.auth.signInWithCredential(credential);
    }catch(e) {
      log('\n_signInWithGoogle: $e');
      // ignore: use_build_context_synchronously
      Dialogs.showSnackBar(context, 'Something Went Wrong (Check Internet)');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    //mq = MediaQuery.of(context).size;

    return Scaffold(
      //app bar
      appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const Text('Welcome to We Chat'),
      elevation: 50,
      ),
      body: Stack(children: [
        AnimatedPositioned(
          top: mq.height *.15,
          right: isAnimate ? mq.width *0.3 : -mq.width * .900,
          width: mq.width *.4,
          duration: const Duration(seconds: 4),
          child: Image.asset('images/icon.png')),
        Positioned(
          bottom: mq.height *.15,
          left: mq.width *0.148,
          width: mq.width *.7,
          height: mq.height * 0.06,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 219, 255, 178),
            shape: const StadiumBorder(),elevation: 3),
            onPressed: (){
              //Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
              _handleGoogleBtnClick();
            }, icon:Image.asset('images/google.png', height: mq.height *.03 ,), 
            label: RichText(text: const TextSpan(
              style: TextStyle(color: Colors.black, fontSize: 17),
              children: [
              TextSpan(text: 'Login With '),
              TextSpan(text: 'Google', style: TextStyle(fontWeight: FontWeight.w500)),
            ]),))),
          ],),
    );
  }
}