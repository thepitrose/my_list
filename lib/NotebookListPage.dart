import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:my_list/types.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotebookListPage extends StatefulWidget {
  final TaskList taskList;
  final VoidCallback onPressed;
  final List<TaskList> userData;
  final String nameTab;

  const NotebookListPage({
    super.key,
    required this.taskList,
    required this.onPressed,
    required this.userData,
    required this.nameTab,


  });

  @override
  State<NotebookListPage> createState() => _NotebookListPageState();
}

class _NotebookListPageState extends State<NotebookListPage> {
  bool showDivider = true;


  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: widget.taskList.color,
            width: 4,
          ),
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child:
        Column(
          children: [
            if(widget.taskList.list!=null)...[
              Expanded(
                child: ListView.builder(
                  itemCount: widget.taskList.list!.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        // Code to execute when the container is tapped
                        showConfirmationDialog(context, index);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.blueGrey,
                              width: 0.4,
                            ),
                          ),
                        ),
                        child: Text(
                          widget.taskList.list![index].name,
                          style:  TextStyle(
                            decoration:  widget.taskList.list![index].isDone ?  TextDecoration.lineThrough : null,
                            fontSize: 16,
                            height: 1.4,
                          ),
                        ),
                      ));


                  },
                ),
              ),
            ],


            ColoredBox(
              color: Colors.white,
              child: SizedBox(
                height: 60,
                child: TextField(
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
              ),
            ),
            Spacer(),
            if (showDivider)
              const Divider(
                thickness: 2,
                height: 2,
                color: Colors.black54,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmitted(String value) async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();


    widget.taskList.list!.add(TaskType(name: value, isDone: false));


    final jsonString = jsonEncode(
      widget.userData.map((e) => e.toJson()).toList(),
    );

    await prefs.setString('user_data', jsonString);


    setState(() {
      _controller.clear();
    });
    FocusScope.of(context).unfocus();
  }

  void showConfirmationDialog(BuildContext context, int index) {
    // Variable to track the selected value inside the dialog
    String? selectedValue = 'Option 1';

    showDialog(
      barrierColor: Colors.blueGrey.withOpacity(0.5),
      context: context,
      builder: (BuildContext context) {
        // StatefulBuilder allows the radio buttons to refresh the UI inside the dialog
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              elevation: 0,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.0),
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.25, // Increased height slightly for fit
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Radio Button 1
                    RadioListTile<String>(
                      title: const Text("Done/Undone"),
                      value: "Option 1",
                      groupValue: selectedValue,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedValue = value;
                        });
                      },
                    ),
                    // Radio Button 2
                    RadioListTile<String>(
                      title: const Text("Delete"),
                      value: "Option 2",
                      groupValue: selectedValue,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedValue = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("CANCEL"),
                ),
                TextButton(
                  onPressed: () {
                    print("Selected: $selectedValue");
                    if(selectedValue=="Option 1"){
                      _doneData(index);
                    }
                    else if(selectedValue=="Option 2"){
                      _delData(index);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text("CONFIRM"),
                ),
              ],
            );
          },
        );
      },
    );
  }


  Future<void> _doneData(int index) async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();



    widget.taskList.list![index].isDone =  widget.taskList.list![index].isDone ? false : true;
    final jsonString = jsonEncode(
      widget.userData.map((e) => e.toJson()).toList(),
    );

    await prefs.setString('user_data', jsonString);


    setState(() {
      _controller.clear();
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _delData(int index) async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();


    widget.taskList.list?.removeAt(index);
    final jsonString = jsonEncode(
      widget.userData.map((e) => e.toJson()).toList(),
    );

    await prefs.setString('user_data', jsonString);


    setState(() {
      _controller.clear();
    });
    FocusScope.of(context).unfocus();
  }

}
