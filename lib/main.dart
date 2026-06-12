/*import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(SteeringApp());
}

class SteeringApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Steering Control',
      home: SteeringControlScreen(),
    );
  }
}

class SteeringControlScreen extends StatefulWidget {
  @override
  _SteeringControlScreenState createState() => _SteeringControlScreenState();
}

class _SteeringControlScreenState extends State<SteeringControlScreen>
    with SingleTickerProviderStateMixin {
  double _currentAngle = 0.0;
  double _targetAngle = 0.0;
  bool _isBrakePressed = false;
  bool _isAcceleratorPressed = false;

  late AnimationController _controller;
  late Animation<double> _angleAnimation;
  late StreamSubscription<AccelerometerEvent> _accelSub;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _accelSub = accelerometerEvents.listen((AccelerometerEvent event) {
      final double ax = event.x;
      final double ay = event.y;

      // Calculate the roll (tilt left-right)
      double angleRad = atan2(ay, ax); // -π to π
      double angleDeg = angleRad * 180 / pi;

      // Map horizontal view (180°) to 0°
      double correctedAngle = angleDeg - 180;

      // Normalize to -180° to +180°
      if (correctedAngle < -180) correctedAngle += 360;
      if (correctedAngle > 180) correctedAngle -= 360;

      // Apply low-pass filter for smooth transition
      const double alpha = 0.2;
      _targetAngle = _targetAngle * (1 - alpha) + correctedAngle * alpha;

      _startSmoothAnimation();
    });
  }

  void _startSmoothAnimation() {
    _angleAnimation = Tween<double>(
        begin: _currentAngle,
        end: _targetAngle,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut))
      ..addListener(() {
        setState(() {
          _currentAngle = _angleAnimation.value;
        });
      });
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _accelSub.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final steeringSize = screenSize.height * 0.6;
    final pedalSize = screenSize.height * 0.25;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Transform.rotate(
              angle: _currentAngle * pi / 180,
              child: Image.asset('assets/steering.png', width: steeringSize),
            ),
          ),
          Positioned(
            left: 20,
            bottom: 20,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isBrakePressed = true),
              onTapUp: (_) => setState(() => _isBrakePressed = false),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 100),
                width: pedalSize,
                height: pedalSize,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/brake.png'),
                    fit: BoxFit.contain,
                    colorFilter:
                        _isBrakePressed
                            ? ColorFilter.mode(
                              Colors.red.withOpacity(0.5),
                              BlendMode.srcATop,
                            )
                            : null,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isAcceleratorPressed = true),
              onTapUp: (_) => setState(() => _isAcceleratorPressed = false),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 100),
                width: pedalSize,
                height: pedalSize,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/accelerator.png'),
                    fit: BoxFit.contain,
                    colorFilter:
                        _isAcceleratorPressed
                            ? ColorFilter.mode(
                              Colors.green.withOpacity(0.5),
                              BlendMode.srcATop,
                            )
                            : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
*/
/*
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(SteeringApp());
}

class SteeringApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gyro Steering',
      debugShowCheckedModeBanner: false,
      home: SteeringControlScreen(),
    );
  }
}

class SteeringControlScreen extends StatefulWidget {
  @override
  _SteeringControlScreenState createState() => _SteeringControlScreenState();
}

class _SteeringControlScreenState extends State<SteeringControlScreen> {
  double _angle = 0.0;
  double _startAngle = 0.0;
  Offset _center = Offset.zero;
  bool _isBrakePressed = false;
  bool _isAcceleratorPressed = false;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  bool _useTilt = false; // true = tilt (gyroscope), false = touch

  @override
  void initState() {
    super.initState();

    // Step 1: Initialize angle from device tilt
    accelerometerEvents.first.then((event) {
      double initialRoll = atan2(event.y, event.z);

      setState(() {
        _angle = initialRoll;
        print("Initial device roll (°): ${_angle * 180 / pi}");
      });

      // Step 2: Start gyroscope if tilt is enabled
      if (_useTilt) _startGyro();
    });
  }

  void _startGyro() {
    _gyroSub = gyroscopeEvents.listen((GyroscopeEvent event) {
      double delta = -event.z * 0.05;
      setState(() {
        _angle += (delta);
        _angle = _angle.clamp(-4 * pi, 4 * pi);
      });
      print(
        "Gyro Z-axis: ${event.z.toStringAsFixed(3)}  → Angle: ${(_angle * 180 / pi).toStringAsFixed(2)}°",
      );
    });
  }

  void _stopGyro() {
    _gyroSub?.cancel();
    _gyroSub = null;
  }

  @override
  void dispose() {
    _stopGyro();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    if (!_useTilt) {
      final RenderBox box = context.findRenderObject() as RenderBox;
      _center = box.size.center(Offset.zero);
      final touch = details.localPosition;
      _startAngle = atan2(touch.dy - _center.dy, touch.dx - _center.dx);
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_useTilt) {
      final touch = details.localPosition;
      final currentAngle = atan2(touch.dy - _center.dy, touch.dx - _center.dx);
      double delta = currentAngle - _startAngle;

      if (delta > pi) delta -= 2 * pi;
      if (delta < -pi) delta += 2 * pi;

      setState(() {
        _angle += delta;
        _startAngle = currentAngle;
      });

      print("Touch angle (°): ${(_angle * 180 / pi).toStringAsFixed(1)}");
    }
  }

  void _toggleInputMode() {
    setState(() {
      _useTilt = !_useTilt;

      if (_useTilt) {
        _startGyro();
      } else {
        _stopGyro();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final pedalSize = screenSize.height * 0.25;
    final steeringSize =
        min(screenSize.width, screenSize.height) * 1.2; // 120% of shortest side

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  child: Center(
                    child: Transform.scale(
                      scale: 1.5,
                      child: Transform.rotate(
                        angle: _angle,
                        child: Image.asset(
                          'assets/steering.png',
                          width: steeringSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 30,
            left: 30,
            child: ElevatedButton(
              onPressed: _toggleInputMode,
              style: ElevatedButton.styleFrom(
                backgroundColor: _useTilt ? Colors.green : Colors.blue,
              ),
              child: Text(
                _useTilt ? 'Mode: Tilt' : 'Mode: Touch',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          Positioned(
            top: 30,
            right: 30,
            child: Column(
              children: [
                // LED circle
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: (_angle.abs() < 0.05) ? Colors.green : Colors.yellow,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
                SizedBox(height: 4),
                // Angle state text
                Text(
                  _angle.abs() < 0.05
                      ? 'Neutral'
                      : (_angle > 0 ? 'Positive' : 'Negative'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isAcceleratorPressed = true),
              onTapUp: (_) => setState(() => _isAcceleratorPressed = false),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 100),
                width: pedalSize,
                height: pedalSize,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/accelerator.png'),
                    fit: BoxFit.contain,
                    colorFilter:
                        _isAcceleratorPressed
                            ? ColorFilter.mode(
                              Colors.green.withOpacity(0.5),
                              BlendMode.srcATop,
                            )
                            : null,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            bottom: 20,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isBrakePressed = true),
              onTapUp: (_) => setState(() => _isBrakePressed = false),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 100),
                width: pedalSize,
                height: pedalSize,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/brake.png'),
                    fit: BoxFit.contain,
                    colorFilter:
                        _isBrakePressed
                            ? ColorFilter.mode(
                              Colors.red.withOpacity(0.5),
                              BlendMode.srcATop,
                            )
                            : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
 */

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:sensors_plus/sensors_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(SteeringApp());
}

class SteeringApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gyro Steering',
      debugShowCheckedModeBanner: false,
      home: SteeringControlScreen(),
    );
  }
}

Future<void> sendControlData(
  double angle,
  bool isAccelerator,
  bool isBrake,
) async {
  final url = Uri.parse(
    'https://smart-car-control-default-rtdb.firebaseio.com/control.json',
  );

  try {
    final response = await http.put(
      // ✅ use PUT to overwrite latest state
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'angle': (angle * 180 / pi).toStringAsFixed(2),
        'accelerator': isAccelerator,
        'brake': isBrake,
        'timestamp': DateTime.now().toIso8601String(),
      }),
    );

    if (response.statusCode == 200) {
      print('Data sent successfully to Firebase');
    } else {
      print('Failed to send data: ${response.statusCode}');
    }
  } catch (e) {
    print('Error sending data: $e');
  }
}

class SteeringControlScreen extends StatefulWidget {
  @override
  _SteeringControlScreenState createState() => _SteeringControlScreenState();
}

class _SteeringControlScreenState extends State<SteeringControlScreen> {
  double _angle = 0.0;
  double _prev = 0.0;
  double _startAngle = 0.0;
  Offset _center = Offset.zero;
  bool _isBrakePressed = false;
  bool _isAcceleratorPressed = false;
  late StreamSubscription<GyroscopeEvent> _gyroSub;
  bool isTouchMode = true;
  bool isManualMode = true;

  @override
  void initState() {
    super.initState();

    _gyroSub = gyroscopeEvents.listen((GyroscopeEvent event) {
      if (!isTouchMode) {
        double delta = -event.z * 0.05;
        setState(() {
          _angle += delta;
          _angle = _angle.clamp(-4 * pi, 4 * pi);
        });
        if (((_angle - _prev) * 180 / pi).abs() > 10) {
          sendControlData(_angle, _isAcceleratorPressed, _isBrakePressed);
          setState(() {
            _prev = _angle;
          });
          print("Angle: ${(_angle * 180 / pi).toStringAsFixed(1)}°");
        }
      }
    });
  }

  @override
  void dispose() {
    _gyroSub.cancel();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    if (!isTouchMode) return;
    final RenderBox box = context.findRenderObject() as RenderBox;
    _center = box.size.center(Offset.zero);
    final touch = details.localPosition;
    _startAngle = atan2(touch.dy - _center.dy, touch.dx - _center.dx);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!isTouchMode) return;
    final touch = details.localPosition;
    final currentAngle = atan2(touch.dy - _center.dy, touch.dx - _center.dx);
    double delta = currentAngle - _startAngle;

    if (delta > pi) delta -= 2 * pi;
    if (delta < -pi) delta += 2 * pi;

    setState(() {
      _angle += delta;
      _startAngle = currentAngle;
    });

    if (((_angle - _prev) * 180 / pi).abs() > 10) {
      sendControlData(_angle, _isAcceleratorPressed, _isBrakePressed);
      setState(() {
        _prev = _angle;
      });
      print("Angle: ${(_angle * 180 / pi).toStringAsFixed(1)}°");
    }
  }

  String getSteeringStatus() {
    if (_angle.abs() < 0.08) return "Neutral";
    return _angle > 0 ? "Right" : "Left";
  }

  Color getIndicatorColor() {
    return _angle.abs() < 0.08 ? Colors.green : Colors.yellow;
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final steeringSize = screen.height * 1.2;
    final pedalSize = screen.height * 0.35;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset('assets/car_background.png', fit: BoxFit.cover),
          ),

          // Steering Wheel
          Positioned.fill(
            child: GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              child: Align(
                alignment: Alignment(
                  -0.2,
                  0.0,
                ), // ← X shifted left (from 0.0 to -1.0)
                child: Transform.scale(
                  scale: 1.5,
                  child: Transform.rotate(
                    angle: _angle,
                    child: Image.asset(
                      'assets/steering.png',
                      width: steeringSize,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 100,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  isManualMode = !isManualMode;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                shape: StadiumBorder(),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                "Mode: ${isManualMode ? 'Manual' : 'Auto'}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Mode Button (Top Left)
          Positioned(
            top: 40,
            left: 20,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  isTouchMode = !isTouchMode;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                shape: StadiumBorder(),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                "Mode: ${isTouchMode ? 'Touch' : 'Tilt'}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Indicator (Top Right)
          Positioned(
            top: 40,
            right: 30,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: getIndicatorColor(),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  getSteeringStatus(),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: GestureDetector(
              onTapDown: (_) {
                setState(() => _isAcceleratorPressed = true);
                sendControlData(_angle, true, _isBrakePressed);
              },
              onTapUp: (_) {
                setState(() => _isAcceleratorPressed = false);
                sendControlData(_angle, false, _isBrakePressed);
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 100),
                width: pedalSize,
                height: pedalSize,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/accelerator.png'),
                    fit: BoxFit.contain,
                    colorFilter:
                        _isAcceleratorPressed
                            ? ColorFilter.mode(
                              Colors.green.withOpacity(0.5),
                              BlendMode.srcATop,
                            )
                            : null,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            bottom: 20,
            child: GestureDetector(
              onTapDown: (_) {
                setState(() => _isBrakePressed = true);
                sendControlData(_angle, _isAcceleratorPressed, true);
              },
              onTapUp: (_) {
                setState(() => _isBrakePressed = false);
                sendControlData(_angle, _isAcceleratorPressed, false);
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 100),
                width: pedalSize,
                height: pedalSize,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/brake.png'),
                    fit: BoxFit.contain,
                    colorFilter:
                        _isBrakePressed
                            ? ColorFilter.mode(
                              Colors.red.withOpacity(0.5),
                              BlendMode.srcATop,
                            )
                            : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
