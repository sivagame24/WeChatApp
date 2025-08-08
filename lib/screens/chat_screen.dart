
import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:we_chat/api/api.dart';
import 'package:we_chat/helper/my_date_util.dart';
import 'package:we_chat/main.dart';
import 'package:we_chat/models/message.dart';
import 'package:we_chat/screens/view_profile_screen.dart';
import 'package:we_chat/widgets/message_card.dart';

import '../models/chat_user.dart';

class ChatScreen extends StatefulWidget {
  final ChatUser user;

  const ChatScreen({super.key, required this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

  List<Message> list = [];

  bool _showEmoji = false, _isUploading = false;

  final _textController = TextEditingController();

  @override
  Widget build(BuildContext context){
    return GestureDetector(

      onTap: ()=> FocusScope.of(context).unfocus,
      child: SafeArea(
        // ignore: deprecated_member_use
        child: WillPopScope(
          onWillPop: (){
          if(_showEmoji){
            setState(() =>
              _showEmoji = !_showEmoji);
            return Future.value(false);
          }else{
            return Future.value(true);
          }
        },
          child: Scaffold(
            appBar: AppBar(
              elevation: 1,
              backgroundColor: Colors.white,
              automaticallyImplyLeading: false,
              flexibleSpace: _appBar(),
            ),
            
            backgroundColor: const Color.fromARGB(255, 234, 248, 255),
                
            body: Column(
              children: [
                Expanded(
                  child: StreamBuilder(
                  stream: APIs.getAllMessages(widget.user),
                  builder: (context,snapshot){
                          
                    switch (snapshot.connectionState){
                      //if data is loading
                      case ConnectionState.waiting:
                      case ConnectionState.none:
                        return const SizedBox();
                          
                      //if some or all data is loaded then show it
                      case ConnectionState.active:
                      case ConnectionState.done:
                          
                      final data = snapshot.data?.docs;
                      
                      list =
                       data?.map((e) => Message.fromJson(e.data())).toList() ?? [];
                      
                      if(list.isNotEmpty){
                        return ListView.builder(
                        reverse: true,
                        itemCount: list.length,
                        padding: EdgeInsets.only(top: mq.height * .01),
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index){
                          // ignore: prefer_const_constructors
                          return MessageCard(message: list[index],);
                      });
                      }else{
                        return const Center(
                          child: Text('Say Hii👋!',
                          style: TextStyle(fontSize: 20),));
                      }
                    }
                  },
                  ),
                ), 

              if(_isUploading)
                const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                    child: CircularProgressIndicator(strokeWidth: 2))),

                _chatInput(),
                
              if(_showEmoji)
                SizedBox(
                  height: mq.height * .35,
                  child: EmojiPicker(
                      textEditingController: _textController,
                      config: Config(
                            height: 256,
                            //bgColor: const Color(0xFFF2F2F2),
                            checkPlatformCompatibility: true,
                            emojiViewConfig: EmojiViewConfig(
                            // Issue: https://github.com/flutter/flutter/issues/28894
                            emojiSizeMax: 28 *
                            (Platform.isIOS
                                ?  1.20
                                :  1.0),
                            ),
                          ),
                      ),
                  ),
                ],
            ),
          ),
        ), 
        ),
    );
  }

  Widget _appBar() {
    return InkWell(
      onTap: (){
        Navigator.push(context, MaterialPageRoute(builder: (_) => ViewProfileScreen(user: widget.user)));
      },
      child: StreamBuilder(
        stream: APIs.getUserInfo(widget.user), 
        builder: (context, snapshot){
          final data = snapshot.data?.docs;
              final list =
                  data?.map((e) => ChatUser.fromJson(e.data())).toList() ?? [];
          
        return Row(
        children: [
          IconButton(onPressed: () => Navigator.pop(context), 
          icon: const Icon(Icons.arrow_back, color: Colors.black54,)),
      
          ClipRRect(
              borderRadius: BorderRadius.circular(mq.height * .3),
              child: CachedNetworkImage(
                width: mq.height * .05,
                height: mq.height * .05,
                imageUrl: list.isNotEmpty ? list[0].image: widget.user.image,
                errorWidget: (context, url, error) => const CircleAvatar(child: Icon(CupertinoIcons.person)),
                   ),
            ),
      
            const SizedBox(width: 10,),
      
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(list.isNotEmpty ? list[0].name:widget.user.name,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                  ),),
      
                  const SizedBox(height: 1,),
      
                  Text(list.isNotEmpty 
                    ? list[0].isOnline 
                      ? 'Online' 
                        : MyDateUtil.getLastActiveTime(context: context, lastActive: list[0].lastActive)
                          :MyDateUtil.getLastActiveTime(context: context, lastActive:widget.user.lastActive),
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  ),),
              ],
            ),
        ],
    );
  }) );
  }

  Widget _chatInput() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: mq.height * .01,horizontal: mq.width * .025),
      child: Row(
        children: [
          Expanded(
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [
                   IconButton(onPressed: (){
                    FocusScope.of(context).unfocus();
                    setState(() => _showEmoji = !_showEmoji);
                   }, 
                    icon: const Icon(Icons.emoji_emotions, color: Colors.blueAccent,size: 25,)),
              
                    Expanded(child: TextField(
                      controller: _textController,
                      keyboardType: TextInputType.multiline,
                      maxLines: null,
                      onTap: (){
                        if(_showEmoji) setState(() => _showEmoji = !_showEmoji);
                      },
                      decoration: const InputDecoration(
                        hintText: 'Type Something...',
                        hintStyle: TextStyle(color: Colors.blueAccent),
                        border: InputBorder.none,
                      ),
                    )),
              
                    IconButton(onPressed: () async {
                      final ImagePicker picker = ImagePicker();
                      final List<XFile> images = await picker.pickMultiImage(imageQuality: 70);
                      for(var i in images){
                        log('Image Path: ${i.path}');
                        setState(() => _isUploading = true);
                        await APIs.sendChatImage(widget.user , File(i.path));
                        setState(() => _isUploading = false);
                      }
                    }, 
                    icon: const Icon(Icons.image, color: Colors.blueAccent,size: 26,)),
              
                    IconButton(onPressed: () async {
                      final ImagePicker picker = ImagePicker();
                      final XFile? image = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
                    if(image != null){
                      log('Image Path: ${image.path}');
                      setState(() => _isUploading = true);
                      await APIs.sendChatImage(widget.user , File(image.path));
                      setState(() => _isUploading = false);
                    }
                    }, 
                    icon: const Icon(Icons.camera_alt_rounded, color: Colors.blueAccent,size: 26,)),

                    SizedBox(width: mq.width * .02,),
                ],
              ),
            ),
          ),
      
      
          MaterialButton(
            onPressed: (){
              if(_textController.text.isNotEmpty){
                if (list.isEmpty) {
                  //on first message (add user to my_user collection of chat user)
                  APIs.sendFirstMessage(
                      widget.user, _textController.text, Type.text);
                } else {
                  //simply send message
                  APIs.sendMessage(
                      widget.user, _textController.text, Type.text);
                }
                _textController.text = '';
              }
            },
            minWidth: 0,
            padding: const EdgeInsets.only(top: 10,bottom: 10,left: 10,right: 5),
            shape: const CircleBorder(),
            color: Colors.green,
            child: const Icon(
              Icons.send,color: Colors.white,
              size: 28,),)
        ],
      ),
    );
  }
}