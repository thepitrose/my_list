import 'package:flutter/material.dart';
import 'package:my_list/types.dart';

class CustomDivider extends StatefulWidget {

  final List<TaskList> taskList ;

  const CustomDivider({
    super.key,
    required this.taskList,

  });


  @override
  State<CustomDivider> createState() => _CustomDividerState();
}

class _CustomDividerState extends State<CustomDivider> {
  bool showDivider = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60, // ✅ gives it visible height
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          for (int i = 0; i <  widget.taskList.length; i++) ...[
            squareButton(text: widget.taskList[i].name, color :widget.taskList[i].color, onPressed:  (){})

          ],
        ],
      )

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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

}
