import 'package:flutter/material.dart';

import '../game/difficulty.dart';

import '../utils/sound_manager.dart';



class DifficultySelector extends StatelessWidget {

  final DifficultyConfig selected;

  final ValueChanged<DifficultyConfig> onChanged;



  const DifficultySelector({

    super.key,

    required this.selected,

    required this.onChanged,

  });



  @override

  Widget build(BuildContext context) {

    return Column(

      mainAxisSize: MainAxisSize.min,

      children: [

        const Text(

          'SELECT DIFFICULTY',

          style: TextStyle(

            color: Colors.white70,

            fontSize: 14,

            fontWeight: FontWeight.w600,

            letterSpacing: 3,

          ),

        ),

        const SizedBox(height: 16),

        Row(

          mainAxisAlignment: MainAxisAlignment.center,

          children: DifficultyConfig.all.map((config) {

            bool isSelected = config.level == selected.level;

            return Padding(

              padding: const EdgeInsets.symmetric(horizontal: 6),

              child: GestureDetector(

                onTap: () {

                  SoundManager.playButton();

                  onChanged(config);

                },

                child: AnimatedContainer(

                  duration: const Duration(milliseconds: 250),

                  curve: Curves.easeOutCubic,

                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),

                  decoration: BoxDecoration(

                    color: isSelected

                        ? config.color.withOpacity(0.25)

                        : Colors.white.withOpacity(0.08),

                    borderRadius: BorderRadius.circular(16),

                    border: Border.all(

                      color: isSelected

                          ? config.color

                          : Colors.white.withOpacity(0.15),

                      width: isSelected ? 2.5 : 1,

                    ),

                    boxShadow: isSelected

                        ? [

                            BoxShadow(

                              color: config.color.withOpacity(0.3),

                              blurRadius: 12,

                              spreadRadius: 1,

                            ),

                          ]

                        : [],

                  ),

                  child: Column(

                    mainAxisSize: MainAxisSize.min,

                    children: [

                      Text(

                        config.emoji,

                        style: const TextStyle(fontSize: 24),

                      ),

                      const SizedBox(height: 4),

                      Text(

                        config.name,

                        style: TextStyle(

                          color: isSelected ? config.color : Colors.white60,

                          fontSize: 13,

                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,

                        ),

                      ),

                    ],

                  ),

                ),

              ),

            );

          }).toList(),

        ),

        const SizedBox(height: 8),

        AnimatedSwitcher(

          duration: const Duration(milliseconds: 200),

          child: Text(

            selected.description,

            key: ValueKey(selected.name),

            style: TextStyle(

              color: selected.color.withOpacity(0.8),

              fontSize: 12,

              fontWeight: FontWeight.w500,

            ),

          ),

        ),

      ],

    );

  }

}