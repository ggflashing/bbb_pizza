import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:bbb_pizza/robot.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  late Robot red1;
  late Robot yellow2;

  String winnerText = "Who will win ?";

  //States

  bool showLotties = false;
  bool showStaticImage = true;
  bool fireRed1 = false, fireRed2 = false;
  bool fireYellow1 = false, fireYellow2 = false;
  bool lotty1Visible = false, lotty2Visible = false;
  bool isGameStarted = false;
  bool isGameOver = false;

  @override
  void initState() {
    super.initState();

    setRandomValues();
    _audioPlayer.setVolume(1.0);
  }

  void setRandomValues() {
    Random random = Random();
    red1 = Robot(
      name: "OPTIMUS",
      energy: random.nextInt(7000) + 100,
      lasers: random.nextInt(50) + 1,
    );

    yellow2 = Robot(
      name: "Galactus",
      energy: random.nextInt(7000) + 100,
      lasers: random.nextInt(50) + 1,
    );
    winnerText = "Who will win?";
    isGameOver = false;
  }

  void _playSound(int type) async {
    String fileName = "";
    if (type == 1)
      fileName = 'attack_laser.mp3';
    else if (type == 2)
      fileName = 'laser_shot.mp3';
    else
      fileName = 'explosion_yellow.mp3';

    try {
      await _audioPlayer.play(AssetSource('sounds/$fileName'));
    } catch (e) {
      print("Error playing sound: $e");
    }
  }

  bool _checkGaming() {
    if (red1.energy <= 0 || yellow2.energy <= 0) {
      _stopping();
      return false;
    }
    return true;
  }

  void _stopping() {
    setState(() {
      isGameOver = true;
      winnerText = red1.energy <= 0 ? "Galactus won!" : "Optimus won";
      showLotties = false;
    });
  }

  void _onFight(int type) {
    if (!_checkGaming()) return;
    _playSound(type);

    setState(() {
      if (type == 1) {
        //Red1 UpFight
        fireRed1 = true;
        yellow2.minusEnergy(200);
        red1.minusEnergy(red1.lasers);
        Future.delayed(
          Duration(seconds: 1),
          () => setState(() => fireRed1 = false),
        );
      } else if (type == 2) {
        //Red1 DownFight
        fireRed2 = true;
        yellow2.minusEnergy(200);
        red1.minusEnergy(red1.lasers);
        Future.delayed(
          Duration(seconds: 1),
          () => setState(() => fireRed2 = false),
        );
      } else if (type == 3) {
        //Yellow UpFight
        fireYellow1 = true;
        red1.minusEnergy(200);
        yellow2.minusEnergy(yellow2.lasers);
        Future.delayed(
          Duration(milliseconds: 1600),
          () => setState(() => fireYellow1 = false),
        );
      } else if (type == 4) {
        //Yellow2 DownFight
        fireYellow2 = true;
        red1.minusEnergy(200);
        yellow2.minusEnergy(yellow2.lasers);
        Future.delayed(
          Duration(milliseconds: 1600),
          () => setState(() => fireYellow2 = false),
        );
      }
    });
    _checkGaming();
  }

  @override
  void dispose() {
    _audioPlayer.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/cosmos_compositing16.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            //Layout для анимаций
            if (showLotties) ...[
              Positioned(
                left: -38,
                top: -50,
                child: Lottie.asset(
                  'assets/lottie/red_robot.json',
                  width: 340,
                  height: 340,
                ),
              ),
              if (lotty2Visible)
                Positioned(
                  left: 198,
                  top: 82,
                  child: Lottie.asset(
                    'assets/lottie/y_robot.json',
                    width: 178,
                    height: 180,
                  ),
                ),
              if (lotty2Visible)
                Positioned(
                  right: -38,
                  top: 130,
                  child: Lottie.asset('assets/lottie/y_robot.json'),
                  width: 178,
                  height: 180,
                ),
            ],

            if (showStaticImage)
              Positioned(
                top: 42,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Image.asset(
                        "assets/lottie/red_robot100.png",
                        fit: BoxFit.contain,
                        height: 220,
                      ),
                    ),

                    Expanded(
                      child: Image.asset(
                        "assets/lottie/red_robot100.png",
                        fit: BoxFit.contain,
                        height: 220,
                      ),
                    ),
                  ],
                ),
              ),
            // Эффекты выстрелов
            if (fireRed1)
              Positioned(
                left: 40,
                top: 90,
                child: Image.asset(
                  "assets/images/fire_laser_up_to_right.png",
                  width: 220,
                ),
              ),
            if (fireRed2)
              Positioned(
                left: 40,
                top: 154,
                child: Image.asset(
                  "assets/images/fire_laser_down_to_right.png",
                  width: 220,
                ),
              ),
            if (fireYellow1)
              Positioned(
                right: 70,
                top: 170,
                child: Image.asset(
                  "assets/images/image_explosion_yellow.png",
                  width: 120,
                  height: 100,
                ),
              ),

            //Имена роботов
            Positioned(
              top: 280,
              left: 10,
              right: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Flexible(
                    child: Text(
                      "Optimus",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFF3B44D),
                        fontSize: 35,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      "Galactus",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFF3B44D),
                        fontSize: 35,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                ],
              ),

            ),

            //Who Win Text
            Positioned(
              top: 426,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  winnerText,
                  style: TextStyle(
                    color: Color(0xffecf4b4),
                    fontSize: 38,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),

            //Energy States Layout
            Positioned(
              top: 426,
              left: 14,
              right: 14,
              child: _buildStatsRow(
                "Energy1:",
                red1.energy.toString(),
                "Energy2:",
                yellow2.energy.toString(),
              ),
            ),

            Positioned(
              top: 468,
              left: 14,
              right: 14,
              child: _buildStatsRow(
                "Lasers1:",
                red1.lasers.toString(),
                "Lasers2:",
                yellow2.lasers.toString(),

              ),

            ),


            //Start Button
            if(!isGameStarted)
              Positioned(
                top: 500,
                left: 0,
                right: 0,
                child: Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff650216),
                      minimumSize: Size(110,60)
                    ),

                    onPressed:
                    () => setState(() {
                      isGameStarted = true;
                      showStaticImage = false;
                      showLotties = true;
                      lotty2Visible = true;

                    }),
                    child: Text("Start", style: TextStyle(color: Colors.white)),

                  ),
                ),
              ),

            if (isGameStarted && !isGameOver) ...[
              Positioned(
                top: 525,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _fightBtn("Fight Up!", () => _onFight(1)),
                    if (lotty2Visible)
                      _fightBtn("Fight Up!", () => _onFight(3))
                    else
                      const SizedBox(width: 110,)
                  ],
                ),
              ),

              Positioned(
                top: 605,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                ),
              ),

              //Hide one of Robots:
              Positioned(
                bottom: 80,
                right: 40,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xffc0aef3)
                  ),

                  onPressed: (){
                    if (!_checkGaming()) return
                        setState(() {
                          lotty2Visible = false;
                          lotty1Visible = true;

                        });
                    Future.delayed(
                      Duration(seconds: 3),
                        () => setState(() => lotty1Visible = false),
                    );
                    Future.delayed(
                      Duration(seconds: 4),
                          () => setState(() => lotty2Visible = true),
                    );

                  },

                  child: Text(
                    "Hide \nRight Robot",
                    style: TextStyle(color: Colors.black),
                  ),

                ),
              ),
            ],

            if(isGameOver)
              Positioned(
                bottom: 90,
                left: 0,
                right: 0,
                child: Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      minimumSize: Size(240,90)
                    ),

                    onPressed:
                    () => setState(() {
                      setRandomValues();
                      isGameStarted = true;
                      showLotties = true;

                    }),
                    child: Text(
                      "Game Over \n Start Again",
                      style: TextStyle(fontSize: 22, color: Colors.black),
                    ),

                  ),
                ),
              ),




          ],

        ),
      ),
    );
  }

  Widget _buildStatsRow(
      String energy1,
      String laser1,
      String energy2,
      String laser2,
      ) {
    final labelStyle = TextStyle(color: Color(0xffffc107), fontSize: 18);
    final valStyle = TextStyle(color: Color(0xffffc107),fontSize: 22, fontWeight:FontWeight.bold,);
    return Row(
      children: [
        // Начальное состояние первого робота
        Text(energy1, style: labelStyle),
        const SizedBox(width: 5),
        Expanded(child: Text("$laser1",style: valStyle,
          overflow:
          TextOverflow.ellipsis, // Превращает сбой если число слишком велико
        ),
        ),
        // Начальное состояние второго робота
        Text(energy2, style: labelStyle),
        const SizedBox(width: 5),
        Expanded(child: Text("$laser2",style: valStyle,
          overflow:
          TextOverflow.ellipsis,
        ),
        ),
      ],
    );

  }
  Widget _fightBtn(String text, VoidCallback onPressed){
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xff650216),
        minimumSize: Size(110, 60),
      ),
      onPressed: onPressed,
      child: Text(text,style: TextStyle(fontSize: 14, color: Colors.white)
      ),
    );
  }





}
