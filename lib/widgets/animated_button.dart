import 'package:flutter/material.dart';

import '../utils/sound_manager.dart';



class AnimatedButton extends StatefulWidget {

  final String text;

  final IconData? icon;

  final Color color;

  final VoidCallback onPressed;

  final double width;

  final double height;

  final double fontSize;



  const AnimatedButton({

    super.key,

    required this.text,

    this.icon,

    required this.color,

    required this.onPressed,

    this.width = 200,

    this.height = 55,

    this.fontSize = 18,

  });



  @override

  State<AnimatedButton> createState() => _AnimatedButtonState();

}



class _AnimatedButtonState extends State<AnimatedButton>

    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  late Animation<double> _scaleAnimation;

  bool _isPressed = false;



  @override

  void initState() {

    super.initState();

    _controller = AnimationController(

      duration: const Duration(milliseconds: 120),

      vsync: this,

    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(

      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),

    );

  }



  @override

  void dispose() {

    _controller.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    return GestureDetector(

      onTapDown: (_) {

        setState(() => _isPressed = true);

        _controller.forward();

      },

      onTapUp: (_) {

        setState(() => _isPressed = false);

        _controller.reverse();

        SoundManager.playButton();

        widget.onPressed();

      },

      onTapCancel: () {

        setState(() => _isPressed = false);

        _controller.reverse();

      },

      child: AnimatedBuilder(

        animation: _scaleAnimation,

        builder: (context, child) {

          return Transform.scale(

            scale: _scaleAnimation.value,

            child: Container(

              width: widget.width,

              height: widget.height,

              decoration: BoxDecoration(

                gradient: LinearGradient(

                  begin: Alignment.topLeft,

                  end: Alignment.bottomRight,

                  colors: [

                    widget.color,

                    widget.color.withOpacity(0.75),

                  ],

                ),

                borderRadius: BorderRadius.circular(16),

                boxShadow: [

                  BoxShadow(

                    color: widget.color.withOpacity(_isPressed ? 0.2 : 0.4),

                    blurRadius: _isPressed ? 4 : 12,

                    offset: Offset(0, _isPressed ? 2 : 4),

                  ),

                ],

                border: Border.all(

                  color: Colors.white.withOpacity(0.2),

                  width: 1,

                ),

              ),

              child: Row(

                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  if (widget.icon != null) ...[

                    Icon(widget.icon, color: Colors.white, size: 22),

                    const SizedBox(width: 8),

                  ],

                  Text(

                    widget.text,

                    style: TextStyle(

                      color: Colors.white,

                      fontSize: widget.fontSize,

                      fontWeight: FontWeight.w700,

                      letterSpacing: 1.2,

                    ),

                  ),

                ],

              ),

            ),

          );

        },

      ),

    );

  }

}



