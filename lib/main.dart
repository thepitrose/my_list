import 'dart:convert';
import 'dart:math' as math;
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Ensure these files exist and exports TaskList and TaskType
import 'CustomDivider.dart';
import 'CustomErrorDialogOneBtn.dart';
import 'NotebookListPage.dart';
import 'types.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // pageNum must be inside the State class to persist changes
  int pageNum = 0;
  late Future<List<TaskList>> _dataFuture;
  List<TaskList>? allLists;
  final TextEditingController _controller = TextEditingController();
  int _tapCount = 0;
  DateTime? _startTime;
  String currentTab ="";

  @override
  void initState() {
    super.initState();
    // Initialize the future once to prevent getData() from re-running
    // every time the UI rebuilds.
    _dataFuture = getData();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: FutureBuilder<List<TaskList>>(
          future: _dataFuture,
          builder: (BuildContext context, AsyncSnapshot<List<TaskList>> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
               allLists = snapshot.data!;
               return SafeArea(
                   left: false,
                   top: true,
                   right: false,
                   bottom: true,
                   child: Column(
                       children: [
                       Expanded(
                       flex: 1,
                       child: Center(
                         child:  Text("Notebook List"),
                       ),
                   ),
                   Expanded(
                     flex: 8,
                     child: NotebookListPage(taskList: allLists![pageNum], onPressed: (){}, userData:  allLists ??= [], nameTab: allLists![pageNum].name),
                   ),


                  Expanded(
                    flex: 1,
                    child:  Container(
                    height: 60,
                      alignment: Alignment.centerLeft,
                      child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child:   Row(
                        children: [
                          _customDivider(taskList: allLists!, context: context ),
                          _customDividerPlue(context: context),
                        ],
                      ) ,
                      ),

                    ),

                  )
                       ]
                   ));


            } else {
              return SafeArea(
                  left: false,
                  top: true,
                  right: false,
                  bottom: true,
                  child: Column(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Center(
                          child:  Text("Notebook List"),
                        ),


                      ),

                      Expanded(
                        flex: 4,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.black,
                              width: 4,
                            ),
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          // Wrap the Text widget with Center
                          child: Center(
                            child: Text("No Data Found"),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child:  Container(
                          height: 60,
                          alignment: Alignment.centerLeft,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child:   Row(
                              children: [
                                _customDividerPlue(context: context),
                              ],
                            ) ,
                          ),

                        ),


                      ),
                    ],
                  ));

            }
          },
        ),
      ),
    );
  }

  Future<List<TaskList>> getData() async {
    final prefs = await SharedPreferences.getInstance();


    final jsonString = prefs.getString('user_data'); // ✅ SAME KEY

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List decoded = jsonDecode(jsonString);


    return decoded
        .map((e) => TaskList.fromJson(e as Map<String, dynamic>))
        .toList();
  }




  Widget _customDivider({required List<TaskList> taskList , required BuildContext context}) {
    return  Row(
      children: [
        for (int i = 0; i < taskList.length; i++) ...[
          squareButton(
            text: taskList[i].name,
            color: taskList[i].color,
            onPressed: () {

              setState(() {
                pageNum = i;
              });

              DateTime now = DateTime.now();


              // If it's the first tap or the 3-second window has expired, reset
              if (_startTime == null || now.difference(_startTime!) > const Duration(seconds: 3)) {
                _startTime = now;
                currentTab = taskList[i].name;
                _tapCount = 1;
              } else {

                if(currentTab!=taskList[i].name){
                  _tapCount =0;
                  currentTab =  taskList[i].name;
                }
                else{
                  _tapCount++;
                }
              }
              if (_tapCount == 5) {
                _triggerSecretAction(context);
                _tapCount = 0;
                _startTime = null;
              }

            },
          ),
          const SizedBox(width: 8) // spacing between buttons
        ],
      ],
    );
  }

  Widget _customDividerPlue({required BuildContext context} ) {
    return squareButton(
      text: "+",
      color: Colors.white,
      onPressed: () {
        showConfirmationDialog(context);
      },
    );
  }


  Widget squareButton({
    required String text,
    required Color color,
    VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 80,
      height: 80,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(4), // Reduce padding to give text more room
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: FittedBox(
          fit: BoxFit.scaleDown, // This shrinks the text if it's too long
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black),
          ),
        ),
      ),
    );  }



  void showConfirmationDialog(BuildContext context) {

    showDialog(
      barrierColor: Colors.blueGrey.withOpacity(0.5),
      context: context,
      builder: (BuildContext context) {
          return  AlertDialog(

            elevation: 0,

            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6.0),
            ),
            content:SizedBox(
              width:  MediaQuery.of(context).size.width ,
              height: MediaQuery.of(context).size.height *0.2,

              child: Column(
                children: [
                  Text("Add now tab"),
                  TextField(
                    textDirection: TextDirection.rtl,
                    controller: _controller,
                    textAlign: TextAlign.center, // Horizontal center
                    textAlignVertical: TextAlignVertical.center, // Vertical center
                    textInputAction: TextInputAction.done,
                    onSubmitted: _handleSubmitted,
                    decoration: const InputDecoration(
                      // Remove labelText as it shifts the input down to make room above
                      hintText: 'Add new task +',

                      // Remove default padding that prevents perfect vertical centering
                      contentPadding: EdgeInsets.zero,

                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
          );
      },
    );
  }

  Future<void> _handleSubmitted(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final random = Random();
    Color getLightColor() {
      return Color.fromARGB(
        255,
        200 + random.nextInt(56),
        200 + random.nextInt(56),
        200 + random.nextInt(56),
      );
    }

    TaskList tmp = TaskList(
      name: value,
      color: getLightColor(),
      list: [],
    );

    allLists ??= [];
    allLists!.add(tmp);

    final jsonString = jsonEncode(
      allLists!.map((e) => e.toJson()).toList(),
    );

    await prefs.setString('user_data', jsonString);

    setState(() {
      _dataFuture = getData(); // ✅ refresh FutureBuilder
    });

    setState(() {
      _controller.clear();
    });

    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(); // close dialog
  }

  void _triggerSecretAction( BuildContext context) {
    showDialog(
      barrierColor: Colors.blueGrey.withOpacity(0.5),
      context: context,
      builder: (BuildContext context) {
        return  AlertDialog(

          elevation: 0,

          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6.0),
          ),
          content:SizedBox(
            width:  MediaQuery.of(context).size.width ,
            height: MediaQuery.of(context).size.height *0.2,

            child: Column(
              children: [
                Text("Do delete"),
                SizedBox(height: 20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    squareButton(
                      text: "YES",
                      color: Colors.red,
                      onPressed: () {
                        _delData();
                        Navigator.pop(context);

                      },
                    ),
                    squareButton(
                      text: "No",
                      color: Colors.blue,
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                )

              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _delData() async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();


    allLists?.removeAt(pageNum);

    final jsonString = jsonEncode(
      allLists!.map((e) => e.toJson()).toList(),
    );

    await prefs.setString('user_data', jsonString);


    setState(() {
      pageNum = 0;
      _controller.clear();
    });
    FocusScope.of(context).unfocus();

  }




}
