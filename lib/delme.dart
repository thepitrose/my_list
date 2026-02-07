//
// @override
// Widget build(BuildContext context) {
//
//
//
//   FutureBuilder(
//     future: getData(),
//     builder: (BuildContext context, AsyncSnapshot<ParkingData> parkingData) {
//       Widget widget;
//       if (parkingData.data!=null) {
//         widget = Material(
//             child: Container(
//                 decoration: BoxDecoration(
//
//
//                 ),
//             );
//
//       } else {
//         widget = Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   Platform.isIOS ? Constants.safeTopIos  :Constants.safeTopAndroid , // Start color
//                   Constants.backgroundColor, // End color
//                 ],
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//
//
//               ),
//
//             ),
//             child: SafeArea(
//                 left: false,
//                 top: true,
//                 right: false,
//                 bottom: true,
//                 child:  Container(
//                   decoration: const BoxDecoration(color: Constants.backgroundColor),
//                   child: Column(
//                     children: [
//                       Expanded(
//                         flex: isEnlarged? 45:32,
//                         child: _buildTopHeaderNull(),
//                       ),
//                       Expanded(
//                         flex: isEnlarged? 45:61,
//                         child: const Column(
//                           children: [
//                             Spacer(),
//                             CircularProgressIndicator(),
//                             Spacer(),
//                           ],
//                         ),
//                       ),
//
//                       //
//                       Expanded(
//                         flex: isEnlarged? 10:7,
//                         child:    BottomButtons(num: Constants.homeBtnNum,callbackFunction: updateView,),
//                       ),
//
//
//                     ],
//                   ),
//                 )
//             ));
//       }
//       return widget;
//     },
//   )
//
//
//
//
//
// }
//
//
// Future<ParkingData> getData() async {
//
//
//   if(parkingList==null){
//
//     await NetworkRequest().getParking();
//     userName= await CurrentData.getUserName();
//     parkingList = await CurrentData.getParkingList();
//     selectedParking =await CurrentData.getSelectedParkingData();
//     selectedParkingNum =await CurrentData.getParkingSpot();
//   }
//   return selectedParking;
//
// }