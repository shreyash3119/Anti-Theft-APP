import 'package:flutter/material.dart';

class Devices extends StatelessWidget{
  const Devices({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("App Bar"),),
      body:Center(child: Text('Devices Page'),)
    );
  }
}