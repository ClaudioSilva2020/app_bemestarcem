import 'package:bemestarcem/screens/category/category_list_page.dart';
import 'package:bemestarcem/screens/profile_page.dart';
import 'package:bemestarcem/screens/shop/check_out_page.dart';
import 'package:flutter/material.dart';

import 'components/custom_bottom_bar.dart';
import 'components/home_view.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage>
    with SingleTickerProviderStateMixin<MainPage> {
  late final TabController bottomTabController;

  @override
  void initState() {
    super.initState();
    bottomTabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    bottomTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CustomBottomBar(controller: bottomTabController),
      body: TabBarView(
        controller: bottomTabController,
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          const HomeView(),
          CategoryListPage(),
          CheckOutPage(),
          ProfilePage(),
        ],
      ),
    );
  }
}
