import 'package:flutter/material.dart';

import '../utils/colors.dart';

import '../utils/sound_manager.dart';

import '../utils/storage_manager.dart';

import '../game/difficulty.dart';



class SettingsScreen extends StatefulWidget {

  const SettingsScreen({super.key});



  @override

  State<SettingsScreen> createState() => _SettingsScreenState();

}



class _SettingsScreenState extends State<SettingsScreen> {

  @override

  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            begin: Alignment.topCenter,

            end: Alignment.bottomCenter,

            colors: [

              GameColors.skyTop,

              GameColors.skyMiddle,

            ],

          ),

        ),

        child: SafeArea(

          child: Column(

            children: [

              // Header

              Padding(

                padding: const EdgeInsets.all(16),

                child: Row(

                  children: [

                    IconButton(

                      onPressed: () => Navigator.pop(context),

                      icon: const Icon(

                        Icons.arrow_back_rounded,

                        color: Colors.white,

                        size: 28,

                      ),

                    ),

                    const SizedBox(width: 8),

                    const Text(

                      '⚙️ Settings',

                      style: TextStyle(

                        color: Colors.white,

                        fontSize: 24,

                        fontWeight: FontWeight.w700,

                      ),

                    ),

                  ],

                ),

              ),



              Expanded(

                child: ListView(

                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  children: [

                    const SizedBox(height: 10),



                    // Sound

                    _buildSettingTile(

                      icon: SoundManager.soundEnabled

                          ? Icons.volume_up_rounded

                          : Icons.volume_off_rounded,

                      title: 'Sound Effects',

                      subtitle: SoundManager.soundEnabled ? 'On' : 'Off',

                      trailing: Switch(

                        value: SoundManager.soundEnabled,

                        onChanged: (value) {

                          setState(() {

                            SoundManager.toggleSound();

                          });

                        },

                        activeColor: GameColors.buttonSuccess,

                      ),

                    ),



                    const SizedBox(height: 12),



                    // Vibration

                    _buildSettingTile(

                      icon: Icons.vibration,

                      title: 'Vibration',

                      subtitle: SoundManager.vibrationEnabled ? 'On' : 'Off',

                      trailing: Switch(

                        value: SoundManager.vibrationEnabled,

                        onChanged: (value) {

                          setState(() {

                            SoundManager.toggleVibration();

                          });

                        },

                        activeColor: GameColors.buttonSuccess,

                      ),

                    ),



                    const SizedBox(height: 24),



                    // High scores

                    const Text(

                      'HIGH SCORES',

                      style: TextStyle(

                        color: Colors.white54,

                        fontSize: 13,

                        fontWeight: FontWeight.w600,

                        letterSpacing: 2,

                      ),

                    ),



                    const SizedBox(height: 12),



                    ...DifficultyConfig.all.map((config) {

                      int highScore = StorageManager.getHighScore(

                        config.name.toLowerCase(),

                      );

                      return Padding(

                        padding: const EdgeInsets.only(bottom: 8),

                        child: _buildSettingTile(

                          icon: Icons.emoji_events_rounded,

                          iconColor: config.color,

                          title: '${config.emoji} ${config.name}',

                          subtitle: 'Best: $highScore',

                          trailing: Text(

                            '$highScore',

                            style: TextStyle(

                              color: config.color,

                              fontSize: 24,

                              fontWeight: FontWeight.w900,

                            ),

                          ),

                        ),

                      );

                    }),



                    const SizedBox(height: 24),



                    // Stats

                    _buildSettingTile(

                      icon: Icons.games_rounded,

                      title: 'Total Games Played',

                      subtitle: '${StorageManager.getTotalGames()} games',

                      trailing: Text(

                        '${StorageManager.getTotalGames()}',

                        style: const TextStyle(

                          color: Colors.white70,

                          fontSize: 20,

                          fontWeight: FontWeight.w700,

                        ),

                      ),

                    ),



                    const SizedBox(height: 24),



                    // About

                    Container(

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(

                        color: Colors.white.withOpacity(0.08),

                        borderRadius: BorderRadius.circular(16),

                        border: Border.all(color: Colors.white12),

                      ),

                      child: const Column(

                        children: [

                          Text(

                            '🐦 Flappy Bird',

                            style: TextStyle(

                              color: Colors.white,

                              fontSize: 18,

                              fontWeight: FontWeight.w700,

                            ),

                          ),

                          SizedBox(height: 4),

                          Text(

                            'Version 1.0.0',

                            style: TextStyle(

                              color: Colors.white54,

                              fontSize: 13,

                            ),

                          ),

                          SizedBox(height: 8),

                          Text(

                            'A next-gen interactive game\nwith multiple difficulty modes',

                            textAlign: TextAlign.center,

                            style: TextStyle(

                              color: Colors.white38,

                              fontSize: 12,

                            ),

                          ),

                        ],

                      ),

                    ),



                    const SizedBox(height: 30),

                  ],

                ),

              ),

            ],

          ),

        ),

      ),

    );

  }



  Widget _buildSettingTile({

    required IconData icon,

    Color? iconColor,

    required String title,

    required String subtitle,

    required Widget trailing,

  }) {

    return Container(

      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

      decoration: BoxDecoration(

        color: Colors.white.withOpacity(0.08),

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: Colors.white12),

      ),

      child: Row(

        children: [

          Icon(icon, color: iconColor ?? Colors.white70, size: 24),

          const SizedBox(width: 14),

          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(

                  title,

                  style: const TextStyle(

                    color: Colors.white,

                    fontSize: 15,

                    fontWeight: FontWeight.w600,

                  ),

                ),

                Text(

                  subtitle,

                  style: const TextStyle(

                    color: Colors.white38,

                    fontSize: 12,

                  ),

                ),

              ],

            ),

          ),

          trailing,

        ],

      ),

    );

  }

}