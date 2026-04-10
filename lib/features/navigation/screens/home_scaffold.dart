import 'package:flutter/material.dart';

import '../../../common/widgets/appbar/home_appbar.dart';
import 'product_screen.dart';

class HomeScaffold extends StatelessWidget {
  const HomeScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: HomeAppBar(),
      body: ProductScreen(),
    );
  }
}

