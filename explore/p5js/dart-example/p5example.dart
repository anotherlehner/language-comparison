// main.dart
// This code needs to be compiled to JavaScript to run in a browser.

import 'dart:js_interop';

// External references allow Dart to call JS functions globally available from p5.js
@JS() external void createCanvas(int w, int h);
@JS() external void background(int c);
@JS() external bool get mouseIsPressed;
@JS() external int get mouseX;
@JS() external int get mouseY;
@JS() external void fill(int c);
@JS() external void ellipse(int x, int y, int w, int h);

// The main entry point of the Dart program
void main() {
  // Dart code would typically register these functions to the global JS window
  // object so p5.js can call them back as 'setup' and 'draw'.

  // This is the setup function for p5.js
  // (In a real compilation, this would become the global setup function)
  setup() {
    createCanvas(400, 400);
    background(20); // Dark background
  }

  // This is the draw loop function for p5.js
  // (In a real compilation, this would become the global draw function)
  draw() {
    // Set fill color based on mouse button state
    if (mouseIsPressed) {
      fill(255, 0, 0); // Red when pressed
    } else {
      fill(0, 255, 0); // Green otherwise
    }
    // Draw an ellipse at the mouse position
    ellipse(mouseX, mouseY, 40, 40);
  }

  // In a real scenario, you'd export these using JS interop like:
  // (window as JSObject)['setup'] = setup.toJS;
  // (window as JSObject)['draw'] = draw.toJS;
}

// To make this runnable in the HTML file below, we use the
// JavaScript equivalent of the compiled Dart logic.