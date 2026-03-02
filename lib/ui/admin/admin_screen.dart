import 'package:flutter/material.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          bottom: const TabBar(
            tabs: [
               Tab(text: 'Branches'),
               Tab(text: 'Users'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Branches Management')),
            Center(child: Text('Users & RBAC Management')),
          ],
        ),
      ),
    );
  }
}
