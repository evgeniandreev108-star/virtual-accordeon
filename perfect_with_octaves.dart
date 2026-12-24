import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


const List<List<String>> kLeftPanelLabels = [
  ['A7d', 'E7d', 'B7d', 'Gb7d', 'Db7d', 'Ab7d', 'Eb7d', 'Bb7d', 'F7d', 'C7d', 'G7d', 'D7d', 'A7d', 'E7d', 'B7d', 'F#7d', 'C#7d', 'G#7d', 'D#7d', 'A#7d'],
  ['A7', 'E7', 'B7', 'Gb7', 'Db7', 'Ab7', 'Eb7', 'Bb7', 'F7', 'C7', 'G7', 'D7', 'A7', 'E7', 'B7', 'F#7', 'C#7', 'G#7', 'D#7', 'A#7'],
  ['Am', 'Em', 'Bm', 'Gbm', 'Dbm', 'Abm', 'Ebm', 'Bbm', 'Fm', 'Cm', 'Gm', 'Dm', 'Am', 'Em', 'Bm', 'F#m', 'C#m', 'G#m', 'D#m', 'A#m'],
  ['AM', 'EM', 'BM', 'GbM', 'DbM', 'AbM', 'EbM', 'BbM', 'FM', 'CM', 'GM', 'DM', 'AM', 'EM', 'BM', 'F#M', 'C#M', 'G#M', 'D#M', 'A#M'],
  ['A', 'E', 'B', 'Gb', 'Db', 'Ab', 'Eb', 'Bb', 'F', 'C', 'G', 'D', 'A', 'E', 'B', 'F#', 'C#', 'G#', 'D#', 'A#'],
  ['Db', 'Ab', 'Eb', 'Bb', 'F', 'C', 'G', 'D', 'A', 'E', 'B', 'F#', 'C#', 'G#', 'D#', 'A#', 'F', 'C', 'G', 'D'],
];

const List<List<String>> kRightPanelLabels = [
  ['C#8', 'Bb7', 'G7', 'E7', 'C#7', 'Bb6', 'G6', 'E6', 'C#6', 'Bb5', 'G5', 'E5', 'C#5', 'Bb4', 'G4', 'E4', 'C#4', 'Bb3', 'G3', 'E3', 'C#3'],
  ['B7', 'G#7', 'F7', 'D7', 'B6', 'G#6', 'F6', 'D6', 'B5', 'G#5', 'F5', 'D5', 'B4', 'G#4', 'F4', 'D4', 'B3', 'G#3', 'F3', 'D3', 'B2'],
  ['C8', 'A7', 'F#7', 'Eb7', 'C7', 'A6', 'F#6', 'Eb6', 'C6', 'A5', 'F#5', 'Eb5', 'C5', 'A4', 'F#4', 'Eb4', 'C4', 'A3', 'F#3', 'Eb3', 'C3'],
  ['Bb7', 'G7', 'E7', 'C#7', 'Bb6', 'G6', 'E6', 'C#6', 'Bb5', 'G5', 'E5', 'C#5', 'Bb4', 'G4', 'E4', 'C#4', 'Bb3', 'G3', 'E3', 'C#3', 'Bb2'],
  ['B7', 'G#7', 'F7', 'D7', 'B6', 'G#6', 'F6', 'D6', 'B5', 'G#5', 'F5', 'D5', 'B4', 'G#4', 'F4', 'D4', 'B3', 'G#3', 'F3', 'D3', 'B2'],
];

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digital Accordion',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AccordionScreen(),
    );
  }
}

class AccordionScreen extends StatefulWidget {
  const AccordionScreen({super.key});

  @override
  State<AccordionScreen> createState() => _AccordionScreenState();
}

class _AccordionScreenState extends State<AccordionScreen> {
  // Constants for button sizes
  final double minButtonSizeDp = 32;
  final double maxButtonSizeDp = 126;

  // State variables for the left panel sliders
  double _leftInclinationFactor = 0.5;
  double _leftHorizontalSpacing = 2.0;
  double _leftVerticalSpacing = 2.0;

  // State variables for the right panel sliders
  double _rightHorizontalSpacing = 2.0;
  double _rightVerticalSpacing = 2.0;

  // State variables to control the ratio of the left/right panels
  // A value of 0.5 means they are equal size.
  double _panelSplitRatio = 0.5;

  // A state variable to manage whether the layout is locked or editable.
  bool _isLayoutLocked = true;

  // A state variable to prevent rendering until settings are loaded.
  bool _isSettingsLoaded = false;

  // TransformationControllers for InteractiveViewers to control zoom/pan
  final TransformationController _leftPanelController = TransformationController();
  final TransformationController _rightPanelController = TransformationController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // Asynchronous function to load settings from SharedPreferences
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _leftInclinationFactor = prefs.getDouble('leftInclinationFactor') ?? 0.5;
      _leftHorizontalSpacing = prefs.getDouble('leftHorizontalSpacing') ?? 2.0;
      _leftVerticalSpacing = prefs.getDouble('leftVerticalSpacing') ?? 2.0;
      _rightHorizontalSpacing = prefs.getDouble('rightHorizontalSpacing') ?? 2.0;
      _rightVerticalSpacing = prefs.getDouble('rightVerticalSpacing') ?? 2.0;
      _panelSplitRatio = prefs.getDouble('panelSplitRatio') ?? 0.5;

      // Load the lock state from SharedPreferences, defaulting to true if not found
      _isLayoutLocked = prefs.getBool('isLayoutLocked') ?? true;

      // Load the zoom and pan state for the InteractiveViewers
      final leftScale = prefs.getDouble('leftPanelScale');
      final leftOffsetX = prefs.getDouble('leftPanelOffsetX');
      final leftOffsetY = prefs.getDouble('leftPanelOffsetY');
      if (leftScale != null && leftOffsetX != null && leftOffsetY != null) {
        _leftPanelController.value = Matrix4.identity()
          ..scale(leftScale)
          ..translate(leftOffsetX, leftOffsetY);
      }

      final rightScale = prefs.getDouble('rightPanelScale');
      final rightOffsetX = prefs.getDouble('rightPanelOffsetX');
      final rightOffsetY = prefs.getDouble('rightPanelOffsetY');
      if (rightScale != null && rightOffsetX != null && rightOffsetY != null) {
        _rightPanelController.value = Matrix4.identity()
          ..scale(rightScale)
          ..translate(rightOffsetX, rightOffsetY);
      }

      // Set the flag to true to allow the UI to render
      _isSettingsLoaded = true;
      print('Settings loaded. _isLayoutLocked: $_isLayoutLocked');
    });
  }

  // Asynchronous function to save ALL settings to SharedPreferences
  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('leftInclinationFactor', _leftInclinationFactor);
    await prefs.setDouble('leftHorizontalSpacing', _leftHorizontalSpacing);
    await prefs.setDouble('leftVerticalSpacing', _leftVerticalSpacing);
    await prefs.setDouble('rightHorizontalSpacing', _rightHorizontalSpacing);
    await prefs.setDouble('rightVerticalSpacing', _rightVerticalSpacing);
    await prefs.setDouble('panelSplitRatio', _panelSplitRatio);

    // Save the lock state
    await prefs.setBool('isLayoutLocked', _isLayoutLocked);

    // Save the zoom and pan state for the left panel
    await prefs.setDouble('leftPanelScale', _leftPanelController.value.getMaxScaleOnAxis());
    await prefs.setDouble('leftPanelOffsetX', _leftPanelController.value.getTranslation().x);
    await prefs.setDouble('leftPanelOffsetY', _leftPanelController.value.getTranslation().y);

    // Save the zoom and pan state for the right panel
    await prefs.setDouble('rightPanelScale', _rightPanelController.value.getMaxScaleOnAxis());
    await prefs.setDouble('rightPanelOffsetX', _rightPanelController.value.getTranslation().x);
    await prefs.setDouble('rightPanelOffsetY', _rightPanelController.value.getTranslation().y);

    print('Settings saved. _isLayoutLocked: $_isLayoutLocked');
  }

  // Helper widget for a labeled slider
  Widget _buildSliderWithLabel({
    required String label,
    required double value,
    double min = 0.0,
    double max = 1.0,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          SizedBox(
            width: 100, // Fixed width for the slider
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
              activeColor: Colors.deepPurple,
              inactiveColor: Colors.deepPurple.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  /// Correct note mapping helper
  String _mapNote(bool isRightPanel, int col, int row, String buttonText) {
    if (isRightPanel) {
      // Right panel mapping: Use the button's text directly.
      return buttonText;
    } else {
      // Left panel mapping (Stradella)
      // Use the button's text directly for mapping as it's the most reliable source.
      if (buttonText.isEmpty) {
        return 'Empty Button';
      }

      String rootNote;
      String chordType;

      // Extract root note and chord type from the button's text
      if (buttonText.contains('7d')) {
        rootNote = buttonText.replaceAll('7d', '');
        chordType = 'Diminished 7th';
      } else if (buttonText.contains('7')) {
        rootNote = buttonText.replaceAll('7', '');
        chordType = '7th Chord';
      } else if (buttonText.contains('m')) {
        rootNote = buttonText.replaceAll('m', '');
        chordType = 'minor Triad';
      } else if (buttonText.contains('M')) {
        rootNote = buttonText.replaceAll('M', '');
        chordType = 'Major Triad';
      } else {
        rootNote = buttonText;
        chordType = 'Bass';
      }
      return '$rootNote $chordType';
    }
  }


  @override
  Widget build(BuildContext context) {
    // Show a loading indicator until settings are loaded
    if (!_isSettingsLoaded) {
      return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final baseLeftButtonSize = screenWidth * 0.055;
    final baseRightButtonSize = screenWidth * 0.065;
    final leftButtonSize = baseLeftButtonSize;
    final rightButtonSize = baseRightButtonSize;

    // Define the fixed width of the control panel
    const double controlPanelWidth = 40.0;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: Stack(
          children: [
            Row(
              children: [
                // The left panel's width is determined by the panel split ratio
                Expanded(
                  flex: (_panelSplitRatio * 100).toInt(),
                  child: buildPanel(
                    color: const Color(0xFF4A4A4A),
                    rows: kLeftPanelLabels.first.length,
                    columns: kLeftPanelLabels.length,
                    buttonSize: leftButtonSize,
                    verticalOffset: _leftVerticalSpacing,
                    horizontalOffset: _leftHorizontalSpacing,
                    inclinationFactor: _leftInclinationFactor,
                    panelName: 'L',
                    isRightPanel: false,
                    controller: _leftPanelController,
                    // The pan and scale are enabled only when the layout is unlocked
                    canInteract: !_isLayoutLocked,
                  ),
                ),
                // The movable control panel is now a fixed-width widget
                GestureDetector(
                  // The user can only drag this panel to adjust the split ratio when unlocked
                  onPanUpdate: (details) {
                    if (!_isLayoutLocked) {
                      setState(() {
                        _panelSplitRatio += details.delta.dx / screenWidth;
                        _panelSplitRatio = _panelSplitRatio.clamp(0.0, 1.0);
                      });
                    }
                  },
                  child: Container(
                    width: controlPanelWidth,
                    height: screenHeight,
                    color: const Color(0xFF888888),
                    child: Center(
                      child: ControlPanelButton(
                        onPressed: () async {
                          // Toggles the locked state
                          setState(() {
                            _isLayoutLocked = !_isLayoutLocked;
                          });
                          await _saveSettings(); // Save the new lock state
                          print('Control Panel button pressed. _isLayoutLocked: $_isLayoutLocked');
                        },
                        isLocked: _isLayoutLocked,
                      ),
                    ),
                  ),
                ),
                // The right panel's width is determined by the remaining space
                Expanded(
                  flex: ((1 - _panelSplitRatio) * 100).toInt(),
                  child: buildPanel(
                    color: const Color(0xFF2A2A2A),
                    rows: kRightPanelLabels.first.length,
                    columns: kRightPanelLabels.length,
                    buttonSize: rightButtonSize,
                    verticalOffset: _rightVerticalSpacing,
                    horizontalOffset: _rightHorizontalSpacing,
                    panelName: 'R',
                    isRightPanel: true,
                    controller: _rightPanelController,
                    // The pan and scale are enabled only when the layout is unlocked
                    canInteract: !_isLayoutLocked,
                  ),
                ),
              ],
            ),
            // The new horizontal settings panel, only visible when unlocked
            if (!_isLayoutLocked)
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: 120, // Adjust height as needed
                  width: screenWidth,
                  color: Colors.black.withOpacity(0.8),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildSliderWithLabel(
                            label: 'L. Inclination',
                            value: _leftInclinationFactor,
                            min: 0.0,
                            max: 2.0,
                            onChanged: (newValue) {
                              setState(() {
                                _leftInclinationFactor = newValue;
                              });
                            },
                          ),
                          _buildSliderWithLabel(
                            label: 'L. Horiz. Spacing',
                            value: _leftHorizontalSpacing,
                            min: 0.0,
                            max: 30.0,
                            onChanged: (newValue) {
                              setState(() {
                                _leftHorizontalSpacing = newValue;
                              });
                            },
                          ),
                          _buildSliderWithLabel(
                            label: 'L. Vert. Spacing',
                            value: _leftVerticalSpacing,
                            min: 0.0,
                            max: 30.0,
                            onChanged: (newValue) {
                              setState(() {
                                _leftVerticalSpacing = newValue;
                              });
                            },
                          ),
                          _buildSliderWithLabel(
                            label: 'R. Horiz. Spacing',
                            value: _rightHorizontalSpacing,
                            min: 0.0,
                            max: 30.0,
                            onChanged: (newValue) {
                              setState(() {
                                _rightHorizontalSpacing = newValue;
                              });
                            },
                          ),
                          _buildSliderWithLabel(
                            label: 'R. Vert. Spacing',
                            value: _rightVerticalSpacing,
                            min: 0.0,
                            max: 30.0,
                            onChanged: (newValue) {
                              setState(() {
                                _rightVerticalSpacing = newValue;
                              });
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: FloatingActionButton(
                              onPressed: () async {
                                // This button explicitly sets the state to locked and saves all changes
                                setState(() {
                                  _isLayoutLocked = true;
                                });
                                await _saveSettings();
                                print('Cancel button pressed. _isLayoutLocked: $_isLayoutLocked');
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Adjustments made and layout fixed.'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                    ),
                                    margin: const EdgeInsets.all(10.0),
                                  ),
                                );
                              },
                              backgroundColor: Colors.red,
                              mini: true,
                              child: const Icon(
                                Icons.cancel,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildPanel({
    required Color color,
    required int rows,
    required int columns,
    required double buttonSize,
    required double verticalOffset,
    required double horizontalOffset,
    required TransformationController controller,
    double inclinationFactor = 0.0,
    required String panelName,
    required bool isRightPanel,
    required bool canInteract,
  }) {
    // The InteractiveViewer handles all the scaling and offsetting automatically.
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      height: MediaQuery.of(context).size.height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: InteractiveViewer(
        boundaryMargin: const EdgeInsets.all(double.infinity),
        minScale: 0.1,
        maxScale: 4.0,
        transformationController: controller,
        // The pan and scale are enabled only when the layout is unlocked.
        panEnabled: canInteract,
        scaleEnabled: canInteract,
        onInteractionEnd: canInteract ? (details) async { await _saveSettings(); } : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int col = 0; col < columns; col++)
              Row(
                children: [
                  if (col != 0) SizedBox(width: horizontalOffset),
                  Transform.translate(
                    offset: Offset(
                      0,
                      isRightPanel
                          ? (col % 2 != 0 ? (buttonSize / 2) + (verticalOffset / 2) : 0)
                          : col * -buttonSize * inclinationFactor,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        for (int row = 0; row < rows; row++)
                          Column(
                            children: [
                              AccordionButton(
                                text: ((panelName == 'L') &&
                                    (col >= 0 && col < kLeftPanelLabels.length) &&
                                    (row >= 0 && row < kLeftPanelLabels[col].length) &&
                                    (kLeftPanelLabels[col][row].isNotEmpty))
                                    ? kLeftPanelLabels[col][row]
                                    : ((panelName == 'R') &&
                                    (col >= 0 && col < kRightPanelLabels.length) &&
                                    (row >= 0 && row < kRightPanelLabels[col].length) &&
                                    (kRightPanelLabels[col][row].isNotEmpty))
                                    ? kRightPanelLabels[col][row]
                                    : '$panelName$col.$row',
                                size: buttonSize,
                                col: col,
                                row: row,
                                isRightPanel: isRightPanel,
                                onPressed: (bool isRightPanel, int col, int row, String buttonText) {
                                  String mappedNote = _mapNote(isRightPanel, col, row, buttonText);
                                  print('Button at ($col, $row) pressed! Mapped note: $mappedNote');
                                },
                              ),
                              SizedBox(height: verticalOffset),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class AccordionButton extends StatelessWidget {
  final String text;
  final double size;
  final Function(bool, int, int, String) onPressed;
  final bool isRightPanel;
  final int col;
  final int row;

  const AccordionButton({
    super.key,
    required this.text,
    required this.size,
    required this.onPressed,
    required this.isRightPanel,
    required this.col,
    required this.row,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF666666),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            offset: const Offset(2, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            onPressed(isRightPanel, col, row, text);
          },
          borderRadius: BorderRadius.circular(size / 2),
          child: Center(
            child: Text(
              text,
              style: TextStyle(color: Colors.white, fontSize: size * 0.25),
            ),
          ),
        ),
      ),
    );
  }
}

class ControlPanelButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLocked;

  const ControlPanelButton({
    super.key,
    required this.onPressed,
    required this.isLocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF555555),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Center(
            // Change the icon based on the lock state
            child: isLocked
                ? const Icon(Icons.lock, color: Colors.white, size: 24)
                : const Icon(Icons.tune, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}