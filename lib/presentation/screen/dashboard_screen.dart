import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String getbackgroundImage(DateTime now) {
    int hour = now.hour;
    if (hour < 12) {
      return 'assets/images/bg_header_dashboard_morning.png';
    } else if (hour < 18) {
      return 'assets/images/bg_header_dasboard_afternoon.png';
    } else {
      return 'assets/images/bg_header_dasboard_night.png';
    }
  }

  @override
  Widget build(BuildContext context) { 
    return Scaffold(
      body : SafeArea(child: ListView(children: [header(),CardMenus(context), cardinspiration()])),
    );
  }

  Widget header() {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(getbackgroundImage(DateTime.now())),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white.withOpacity(0.8),
              ),
              child: const Text("Assalamualkum, Almer"),
            ),
          )
        ]
      ),
    ); // container
  }

  Widget CardMenus(BuildContext context){
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        color: Colors.orange
      ),

      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            
            GestureDetector(
              onTap: () {
                  Navigator.pushNamed(context, 'Doa');
              },

              child: Column(
                children: [
                  Image.asset('assets/images/ic_menu_doa.png'),
                  const Text(
                    "Doa-Doa",
                    style: TextStyle(
                      fontFamily: 'poppinssemibold',
                      color: Colors.white,
                  )
              )
              ]
              )
            ),
            const SizedBox(width: 16),
            GestureDetector(
              onTap: () {
                  Navigator.pushNamed(context, 'jadwal sholat');
              },

              child: Column(
                children: [
                  Image.asset('assets/images/ic_menu_jadwal_sholat.png'),
                  const Text(
                    "Jadwal Sholat",
                    style: TextStyle(
                      fontFamily: 'poppinssemibold',
                      color: Colors.white,
                  )
              )
              ]
              )
            ),
            const SizedBox(width: 16),
             GestureDetector(
              onTap: () { 
                  Navigator.pushNamed(context, 'vidio kajian');
              },

              child: Column(
                children: [
                  Image.asset('assets/images/ic_menu_video_kajian.png'),
                  const Text(
                    "Video Kajian",
                    style: TextStyle(
                      fontFamily: 'poppinssemibold',
                      color: Colors.white,
                  )
              )
              ]
              )
            ),
            const SizedBox(width: 16),
            GestureDetector(
              onTap: () {
                  Navigator.pushNamed(context, 'zakat');
              },

              child: Column(
                children: [
                  Image.asset('assets/images/ic_menu_zakat.png'),
                  const Text(
                    "Zakat",
                    style: TextStyle(
                      fontFamily: 'poppinssemibold',
                      color: Colors.white,
                  )
              )
              ]
              )
            )
          ],
        )
      )
    );
  }

   Widget cardinspiration(){
    return Container(
      margin: EdgeInsets.all(16),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.topLeft,
            child: Text(
              "inspirasi",
              style: TextStyle(fontFamily: 'poppinssemibold', fontSize: 16),
            ),
          ),
          const SizedBox(height: 8),
          Image .asset('assets/images/img_inspiration.png'),
          const SizedBox(height: 8),
          Image .asset('assets/images/img_inspiration.png'),
        ]
      ),
    );
  }


} 


