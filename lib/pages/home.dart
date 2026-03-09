import 'package:flutter/material.dart';
import '../widgets/balloon_scene.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: BalloonScene(),
    );
  }
}