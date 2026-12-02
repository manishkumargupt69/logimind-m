import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserMasterScreen extends StatelessWidget {
  const UserMasterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('user_master'.tr),
        centerTitle: true,
      ),
      body: Center(
        child: Text('user_master_under_construction'.tr),
      ),
    );
  }
}
