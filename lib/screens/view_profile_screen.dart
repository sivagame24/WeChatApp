/*import 'dart:developer';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:we_chat/api/api.dart';
import 'package:we_chat/helper/dialogs.dart';
import 'package:we_chat/main.dart';
import 'package:we_chat/models/chat_user.dart';
import 'package:we_chat/screens/auth/login_screen.dart';


class ViewProfileScreen extends StatefulWidget {
  final ChatUser user;

  const ViewProfileScreen({super.key, required this.user});

  @override
  State <ViewProfileScreen> createState() =>  _ViewProfileScreenState();
}

class  _ViewProfileScreenState extends State <ViewProfileScreen> {

 final _formKey = GlobalKey<FormState>();
 String? _image;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        //app bar
        appBar: AppBar(
        elevation: 50,
        title: const Text('Profile Screen'),),
        //floating button to add new user
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: FloatingActionButton.extended (
            backgroundColor: Colors.redAccent,
            onPressed: ()async{
            
            Dialogs.showProgressBar(context);

            await APIs.updateActiveStatus(false);
            
            await APIs.auth.signOut().then((value) async {
              await GoogleSignIn().signOut().then((value){
                 // ignore: use_build_context_synchronously
                Navigator.pop(context);
                // ignore: use_build_context_synchronously
                Navigator.pop(context);
                // ignore: use_build_context_synchronously

                APIs.auth = FirebaseAuth.instance;

                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
              });
            });
          }, icon: const Icon(Icons.logout,color: Colors.white,),label: const Text('Logout',style: TextStyle(color: Colors.white),),),
        ),
      
        body: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: mq.width * .05),
            child: SingleChildScrollView(
              child: Column(children: [
                SizedBox(width: mq.width,height: mq.height * .03,),
                    
                 Stack(
                   children: [

                    _image != null ? 
                     ClipRRect(
                        borderRadius: BorderRadius.circular(mq.height * .1),
                        child: Image.file(File(_image!),
                          width: mq.height * .2,
                          height: mq.height * .2,
                          fit: BoxFit.cover,)
                      ):

                       ClipRRect(
                        borderRadius: BorderRadius.circular(mq.height * .1),
                        child: CachedNetworkImage(
                          width: mq.height * .2,
                          height: mq.height * .2,
                          fit: BoxFit.fill,
                          imageUrl: widget.user.image,
                          errorWidget: (context, url , error) => 
                            const CircleAvatar(
                            child: Icon(CupertinoIcons.person)),
                          ),
                      ),
                    
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: MaterialButton(
                          elevation: 1,
                          onPressed: (){
                            _showBottomSheet();
                          },
                          shape: const CircleBorder(),
                          color: Colors.white,
                          child: const Icon(Icons.edit,color: Colors.blue,),
                        ),
                      ),
                   ],
                 ),
                    
                  SizedBox(height: mq.height * .05,),
                    
                  Text(widget.user.email,style: const TextStyle(color: Colors.black54,fontSize: 16),),
                    
                  // for adding some space
                  SizedBox(height: mq.height * .05),
                    
                  TextFormField(
                    initialValue: widget.user.name,
                    onSaved: (val) => APIs.me.name = val ?? '',
                    validator: (val) => val != null && val.isNotEmpty ? null : 'Required Field',
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person,color: Colors.blue,),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      hintText: 'eg. Happy Sivagame',
                      label: const Text('Name')
                    ),
                  ),
                    
                   // for adding some space
                  SizedBox(height: mq.height * .05),
                    
                   TextFormField(
                    initialValue: widget.user.about,
                     onSaved: (val) => APIs.me.about = val ?? '',
                    validator: (val) => val != null && val.isNotEmpty ? null : 'Required Field',
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.info_outline,color: Colors.blue,),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      hintText: 'eg. Feeling Happy',
                      label: const Text('About')
                    ),
                  ),
                    
                   // for adding some space
                  SizedBox(height: mq.height * .05),
                    
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      maximumSize: Size(mq.width * .5, mq.height * .06),
                      backgroundColor: Colors.blueAccent),
                    onPressed: (){
                      if(_formKey.currentState!.validate()){
                        _formKey.currentState!.save();
                        APIs.updateUserInfo().then((value){
                          // ignore: use_build_context_synchronously
                          Dialogs.showSnackBar(context, 'Profile Uploaded Successfully');
                        });
                      }
                    }, 
                    icon: const Icon(Icons.edit,size: 25,color: Colors.white,),
                    label: const Text('UPDATE',style: TextStyle(fontSize: 16,color: Colors.white),),),
                    
              ],),
            ),
          ),
        ), 
      ),
    );
  }

  void _showBottomSheet(){
    showModalBottomSheet(context: context, 
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20))),
    builder: (_){
      return ListView(
        shrinkWrap: true,
        padding: EdgeInsets.only(top: mq.height * .03, bottom: mq.height * .05),
        children: [
          const Text('Pick Profile Picture',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20,fontWeight: FontWeight.w500),),

          SizedBox(height: mq.height * .02,),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: const CircleBorder(),
                  fixedSize: Size(mq.width * .3, mq.height * .15),
                ),
                onPressed: () async {
                  final ImagePicker picker = ImagePicker();
                  // Pick an image.
                  final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                  if(image != null){
                    log('Image Path: ${image.path} --MimeType: ${image.mimeType}');
                    setState(() {
                      _image = image.path;
                    });

                     APIs.updateProfilePicture(File(_image!));

                    // ignore: use_build_context_synchronously
                    Navigator.pop(context);
                  }
                }, child: Image.asset('images/add_image.png')),
                ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: const CircleBorder(),
                  fixedSize: Size(mq.width * .3, mq.height * .15),
                ),
                onPressed: () async {
                  final ImagePicker picker = ImagePicker();
                  // Pick an image.
                  final XFile? image = await picker.pickImage(source: ImageSource.camera);
                  if(image != null){
                    log('Image Path: ${image.path}');
                    setState(() {
                      _image = image.path;
                    });

                     APIs.updateProfilePicture(File(_image!));

                    // ignore: use_build_context_synchronously
                    Navigator.pop(context);
                  }
                }, child: Image.asset('images/camera.png'))
            ],
          )
        ],
      );
    });
  }
}*/
import 'package:flutter/material.dart';

import '../../helper/my_date_util.dart';
import '../../main.dart';
import '../../models/chat_user.dart';
import '../widgets/profile_image.dart';

//view profile screen -- to view profile of user
class ViewProfileScreen extends StatefulWidget {
  final ChatUser user;

  const ViewProfileScreen({super.key, required this.user});

  @override
  State<ViewProfileScreen> createState() => _ViewProfileScreenState();
}

class _ViewProfileScreenState extends State<ViewProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // for hiding keyboard
      onTap: FocusScope.of(context).unfocus,
      child: Scaffold(
          //app bar
          appBar: AppBar(title: Text(widget.user.name)),

          //user about
          floatingActionButton: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Joined On: ',
                style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                    fontSize: 15),
              ),
              Text(
                  MyDateUtil.getLastMessageTime(
                      context: context,
                      time: widget.user.createdAt,
                      showYear: true),
                  style: const TextStyle(color: Colors.black54, fontSize: 15)),
            ],
          ),

          //body
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: mq.width * .05),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // for adding some space
                  SizedBox(width: mq.width, height: mq.height * .03),

                  //user profile picture
                  ProfileImage(
                    size: mq.height * .2,
                    url: widget.user.image,
                  ),

                  // for adding some space
                  SizedBox(height: mq.height * .03),

                  // user email label
                  Text(widget.user.email,
                      style:
                          const TextStyle(color: Colors.black87, fontSize: 16)),

                  // for adding some space
                  SizedBox(height: mq.height * .02),

                  //user about
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'About: ',
                        style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                            fontSize: 15),
                      ),
                      Text(widget.user.about,
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 15)),
                    ],
                  ),
                ],
              ),
            ),
          )),
    );
  }
}
