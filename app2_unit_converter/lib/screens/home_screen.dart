import 'package:material_ui/material_ui.dart';
import 'unit_converter_tab.dart';
import 'cgpa_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Unit & CGPA Calculator'),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.swap_horiz), text: 'Converter'),
              Tab(icon: Icon(Icons.calculate_outlined), text: 'CGPA'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              UnitConverterTab(),
              CgpaTab(),
            ],
          ),
        ),
      ),
    );
  }
}