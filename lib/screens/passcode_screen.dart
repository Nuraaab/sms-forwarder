import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/app_security.dart';

class PasscodeScreen extends StatefulWidget {
  final Function(bool) onAuthenticationSuccess;

  const PasscodeScreen({Key? key, required this.onAuthenticationSuccess}) : super(key: key);

  @override
  _PasscodeScreenState createState() => _PasscodeScreenState();
}

class _PasscodeScreenState extends State<PasscodeScreen> {
  static const String _correctPasscode = "332312";
  final TextEditingController _passcodeController = TextEditingController();
  bool _isError = false;
  bool _isLoading = false;
  bool _obscurePasscode = true;

  @override
  void initState() {
    super.initState();
    // Prevent screenshot on passcode screen
    AppSecurity.preventScreenshot();
    
    // Lock orientation to portrait for security
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    // Allow screenshot after passcode screen
    AppSecurity.allowScreenshot();
    
    // Reset orientation preferences
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    _passcodeController.dispose();
    super.dispose();
  }

  void _verifyPasscode() {
    final enteredPasscode = _passcodeController.text.trim();
    
    if (enteredPasscode.isEmpty) {
      _showError("Please enter passcode");
      return;
    }

    if (enteredPasscode.length != 6) {
      _showError("Passcode must be 6 digits");
      return;
    }

    setState(() {
      _isLoading = true;
      _isError = false;
    });

    // Simulate verification process
    Future.delayed(const Duration(milliseconds: 500), () {
      if (enteredPasscode == _correctPasscode) {
        setState(() {
          _isLoading = false;
        });
        widget.onAuthenticationSuccess(true);
      } else {
        setState(() {
          _isError = true;
          _isLoading = false;
        });
        _showError("Invalid passcode. Please try again.");
        _passcodeController.clear();
        
        // Vibrate on wrong passcode
        HapticFeedback.heavyImpact();
      }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(6),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (_passcodeController.text.length < 6) {
                setState(() {
                  _passcodeController.text += number;
                });
                HapticFeedback.lightImpact();
              }
            },
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.blue.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  number,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceButton() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(6),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (_passcodeController.text.isNotEmpty) {
                setState(() {
                  _passcodeController.text = _passcodeController.text
                      .substring(0, _passcodeController.text.length - 1);
                });
                HapticFeedback.lightImpact();
              }
            },
            onLongPress: () {
              setState(() {
                _passcodeController.clear();
              });
              HapticFeedback.heavyImpact();
            },
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.backspace_outlined,
                  size: 24,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasscodeDots() {
    return Container(
      width: 240,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(
          color: _isError ? Colors.red.shade300 : Colors.grey.shade300,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(6, (index) {
          final hasDigit = index < _passcodeController.text.length;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hasDigit
                  ? (_isError ? Colors.red.shade600 : Colors.blue.shade600)
                  : Colors.transparent,
              border: Border.all(
                color: hasDigit
                    ? (_isError ? Colors.red.shade600 : Colors.blue.shade600)
                    : Colors.grey.shade400,
                width: hasDigit ? 0 : 2,
              ),
            ),
            child: hasDigit && !_obscurePasscode
                ? Center(
                    child: Text(
                      _passcodeController.text[index],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  )
                : null,
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // Prevent app from closing with back button
      onWillPop: () async {
        // Show dialog when back button is pressed
        final shouldExit = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Exit App?'),
            content: Text('Are you sure you want to exit the SMS Forwarder?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () => SystemNavigator.pop(),
                child: Text('Exit'),
              ),
            ],
          ),
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Icon/Logo
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.blue.shade100,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 50,
                      color: Colors.blue.shade600,
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Title
                  const Text(
                    'Enter Passcode',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Subtitle
                  Text(
                    _isError ? '❌ Invalid passcode' : 'Enter 6-digit passcode to continue',
                    style: TextStyle(
                      fontSize: 16,
                      color: _isError ? Colors.red.shade600 : Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Passcode dots
                  _buildPasscodeDots(),
                  
                  const SizedBox(height: 20),
                  
                  // Toggle visibility button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _obscurePasscode ? Icons.visibility_off : Icons.visibility,
                        size: 18,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _obscurePasscode = !_obscurePasscode;
                          });
                        },
                        child: Text(
                          _obscurePasscode ? 'Show digits' : 'Hide digits',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  if (_isLoading)
                    Column(
                      children: [
                        CircularProgressIndicator(
                          color: Colors.blue.shade600,
                          strokeWidth: 2,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Verifying...',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    )
                  else
                    Column(
                      children: [
                        // Number pad row 1
                        Row(
                          children: [
                            _buildNumberButton("1"),
                            _buildNumberButton("2"),
                            _buildNumberButton("3"),
                          ],
                        ),
                        const SizedBox(height: 10),
                        
                        // Number pad row 2
                        Row(
                          children: [
                            _buildNumberButton("4"),
                            _buildNumberButton("5"),
                            _buildNumberButton("6"),
                          ],
                        ),
                        const SizedBox(height: 10),
                        
                        // Number pad row 3
                        Row(
                          children: [
                            _buildNumberButton("7"),
                            _buildNumberButton("8"),
                            _buildNumberButton("9"),
                          ],
                        ),
                        const SizedBox(height: 10),
                        
                        // Number pad row 4
                        Row(
                          children: [
                            _buildBackspaceButton(),
                            _buildNumberButton("0"),
                            Container(
                              width: 70,
                              height: 70,
                              margin: const EdgeInsets.all(6),
                            ), // Empty space for alignment
                          ],
                        ),
                      ],
                    ),
                  
                  const SizedBox(height: 30),
                  
                  // Unlock button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _passcodeController.text.length == 6 ? _verifyPasscode : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _passcodeController.text.length == 6 
                            ? Colors.blue.shade600 
                            : Colors.grey.shade400,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        shadowColor: Colors.blue.shade200,
                      ),
                      child: const Text(
                        'UNLOCK APP',
                        style: TextStyle(
                          fontSize: 16, 
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Security notice
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.security_rounded,
                          size: 16,
                          color: Colors.green.shade600,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Screenshots are disabled on this screen for security',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}