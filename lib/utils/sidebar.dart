import 'package:flutter/material.dart';

import '../components/sidebaritems.dart';

class Sidebar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Text('Modista Wears', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 30),
          SidebarItem(icon: Icons.home, label: 'Home'),
          SidebarItem(icon: Icons.shopping_bag, label: 'Products'),
          SidebarItem(icon: Icons.people, label: 'Customers'),
          SidebarItem(icon: Icons.pie_chart, label: 'Income'),
          SidebarItem(icon: Icons.campaign, label: 'Promote'),
          Spacer(),
          ListTile(leading: Icon(Icons.help), title: Text('Help')),
          ListTile(leading: Icon(Icons.logout), title: Text('Logout')),
        ],
      ),
    );
  }
}