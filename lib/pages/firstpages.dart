import 'package:agent_app/constants.dart';
import 'package:agent_app/pages/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart';

class Firstpages extends StatefulWidget {
  const Firstpages({super.key});

  @override
  State<Firstpages> createState() => _FirstpagesState();
}

class _FirstpagesState extends State<Firstpages> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _goToNextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  late final List<Widget> _pages = [
    // Page 1
    Container(
      color: lightcolor,
      child: Center(
        child: Column(
          children: <Widget>[
            
            Image.asset('assets/images/home2.png', height: 300, width: 400),
            Text(
              "تطبيق المندوب",
              style: TextStyle(
                  fontFamily: 'Readexpro',
                  fontSize: 30,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            const Text(
              'مرحبًا بك في تطبيق ادارة المبيعات ',
              style: TextStyle(
                fontFamily: 'Readexpro',
                color: Colors.white,
                fontSize: 17,
              ),
              textAlign: TextAlign.center,
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: const Text(
                'هذا التطبيق لاي شخص لديه مبيعات من المتاجر الخارجية',
                style: TextStyle(
                  fontFamily: 'Readexpro',
                  color: Colors.white,
                  fontSize: 17,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _goToNextPage, 
              child: const Text(
                'متابعة',
                style: TextStyle(
                    color:darkcolor, fontFamily: 'Readexpro', fontSize: 20,fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
            ),
          ],
        ),
      ),
    ),

    // Page 2
    Container(
      color: lightcolor,
      child: Center(
        child: Column(
          children: [
             const SizedBox(height: 150),
            const Text(
              'عن التطبيق',
              style: TextStyle(
                fontFamily: 'Readexpro',
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 30,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            const Text(
              ':تطبيق لتسهيل العمليات التالية\n  ترتيب العملاء \nمعرفة الاحصائيات الكلية من خلال التقارير\n حصر العملاء وطلباتهم من خلال السلات ',
              style: TextStyle(
                fontFamily: 'Readexpro',
                color: Colors.white,
                fontSize: 17,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var image in [
                  'amazon.png',
                  'shein.jpg',
                  'noon.jpg',
                  'booktime.jpg'
                ])
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey[200],
                    child: ClipOval(
                      child: SizedBox(
                        width: 70,
                        height: 70,
                        child: Image.asset(
                          'assets/images/$image',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
           
          ],
        ),
      ),
    ),
  ];

  void _goToPreviousPageOrExit() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context as BuildContext);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget move_cilricl() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: _currentPage == index ? Colors.black : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back,
                color: Color.fromARGB(255, 22, 157, 235)),
            onPressed: _goToPreviousPageOrExit,
          ),
           SizedBox(width: 260),
          Tooltip(
            textStyle:
                const TextStyle(fontFamily: 'Readexpro', color: Colors.white,fontWeight: FontWeight.bold),
            message: 'تسجيل الدخول',
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(100),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.person,
                  color: Color.fromARGB(255, 22, 157, 235),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterPage()),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: _pages,
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const SizedBox(height: 16),
                move_cilricl(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
