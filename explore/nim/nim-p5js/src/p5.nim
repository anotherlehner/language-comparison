# p5.nim - Nim JavaScript backend bindings for p5.js (global mode)

type
  P5Color* = ref object
  P5Image* = ref object
  P5Font* = ref object
  P5Graphics* = ref object
  P5Shader* = ref object
  P5Geometry* = ref object
  P5Element* = ref object
  P5Vector* = ref object

# p5_constants_and_vars.nim - Nim JS backend bindings for p5.js constants & global variables

# --- Math & Angle Constants ---

var HALF_PI* {.importc.}: cfloat # Constant for half of pi (approximately 1.5708).
var PI* {.importc.}: cfloat # Constant for the mathematical ratio pi (approximately 3.1416).
var QUARTER_PI* {.importc.}: cfloat # Constant for one quarter of pi (approximately 0.7854).
var TAU* {.importc.}: cfloat # Constant for two times pi, a full circle in radians (approximately 6.2832).
var TWO_PI* {.importc.}: cfloat # Constant equal to two times pi, representing 360 degrees in radians.
var DEGREES* {.importc.}: cstring # Angle mode and conversion constant representing degrees.
var RADIANS* {.importc.}: cstring # Angle mode and conversion constant representing radians.

# --- Renderers, Modes & Alignment Constants ---

var P2D* {.importc.}: cstring # Constant selecting the default 2D canvas rendering context.
var WEBGL* {.importc.}: cstring # Constant selecting the 3D WebGL canvas rendering context.
var CORNER* {.importc.}: cstring # Mode constant treating coordinates as the top-left corner.
var CORNERS* {.importc.}: cstring # Mode constant treating coordinates as two opposite corners.
var CENTER* {.importc.}: cstring # Mode or alignment constant centering shapes, images, or text.
var RADIUS* {.importc.}: cstring # Mode constant interpreting size parameters as radii.
var LEFT* {.importc.}: cstring # Alignment or mouse button constant representing left.
var RIGHT* {.importc.}: cstring # Alignment or mouse button constant representing right.
var TOP* {.importc.}: cstring # Vertical text alignment constant aligning to the top.
var BOTTOM* {.importc.}: cstring # Vertical text alignment constant aligning to the bottom.
var BASELINE* {.importc.}: cstring # Vertical text alignment constant aligning to the text baseline.
var NORMAL* {.importc.}: cstring # Style or mode constant for normal text or normalized texture coordinates.
var ITALIC* {.importc.}: cstring # Text style constant for italic text.
var BOLD* {.importc.}: cstring # Text style constant for bold text.
var BOLDITALIC* {.importc.}: cstring # Text style constant for bold and italic text.

# --- Shape, Stroke & Blend Constants ---

var CHORD* {.importc.}: cstring # Arc mode constant drawing a closed chord between arc endpoints.
var PIE* {.importc.}: cstring # Arc mode constant drawing a closed pie slice to the center.
var OPEN* {.importc.}: cstring # Shape closing constant leaving a custom shape path open.
var CLOSE* {.importc.}: cstring # Shape closing constant connecting the last vertex back to the first.
var POINTS* {.importc.}: cstring # Custom shape mode drawing individual points at each vertex.
var LINES* {.importc.}: cstring # Custom shape mode drawing disconnected line segments between vertex pairs.
var TRIANGLES* {.importc.}: cstring # Custom shape mode drawing separate triangles from vertex triplets.
var TRIANGLE_STRIP* {.importc.}: cstring # Custom shape mode drawing connected strip triangles.
var TRIANGLE_FAN* {.importc.}: cstring # Custom shape mode drawing fan triangles around the first vertex.
var QUADS* {.importc.}: cstring # Custom shape mode drawing separate quadrilaterals.
var QUAD_STRIP* {.importc.}: cstring # Custom shape mode drawing connected strip quadrilaterals.
var PROJECT* {.importc.}: cstring # Stroke cap constant extending line ends past the endpoint.
var SQUARE* {.importc.}: cstring # Stroke cap constant ending strokes cleanly at the endpoint.
var ROUND* {.importc.}: cstring # Stroke cap or join constant rounding line ends or corners.
var MITER* {.importc.}: cstring # Stroke join constant forming sharp angled corners.
var BEVEL* {.importc.}: cstring # Stroke join constant flattening outer corners.
var BLEND* {.importc.}: cstring # Blend mode constant for standard alpha blending.
var ADD* {.importc.}: cstring # Blend mode constant adding color values for bright highlights.
var DARKEST* {.importc.}: cstring # Blend mode constant keeping the darkest color channel value.
var LIGHTEST* {.importc.}: cstring # Blend mode constant keeping the lightest color channel value.
var DIFFERENCE* {.importc.}: cstring # Blend mode constant subtracting darker colors from lighter ones.
var EXCLUSION* {.importc.}: cstring # Blend mode constant similar to difference with lower contrast.
var MULTIPLY* {.importc.}: cstring # Blend mode constant multiplying colors to darken the result.
var SCREEN* {.importc.}: cstring # Blend mode constant inverting, multiplying, and inverting to lighten.
var REPLACE* {.importc.}: cstring # Blend mode constant overwriting destination pixels completely.
var REMOVE* {.importc.}: cstring # Blend mode constant punching out alpha transparency.
var OVERLAY* {.importc.}: cstring # Blend mode constant combining multiply and screen based on base color.
var HARD_LIGHT* {.importc.}: cstring # Blend mode constant applying strong multiply or screen lighting.
var SOFT_LIGHT* {.importc.}: cstring # Blend mode constant applying softer multiply or screen lighting.
var DODGE* {.importc.}: cstring # Blend mode constant brightening base colors based on blend color.
var BURN* {.importc.}: cstring # Blend mode constant darkening base colors based on blend color.

# --- Color Mode & Filter Constants ---

var RGB* {.importc.}: cstring # Color mode constant interpreting channels as red, green, and blue.
var HSB* {.importc.}: cstring # Color mode constant interpreting channels as hue, saturation, and brightness.
var HSL* {.importc.}: cstring # Color mode constant interpreting channels as hue, saturation, and lightness.
var THRESHOLD* {.importc.}: cstring # Image filter constant converting pixels to black or white by threshold.
var GRAY* {.importc.}: cstring # Image filter constant converting the image to grayscale.
var OPAQUE* {.importc.}: cstring # Image filter constant setting full alpha opacity across pixels.
var INVERT* {.importc.}: cstring # Image filter constant inverting RGB color channels.
var POSTERIZE* {.importc.}: cstring # Image filter constant limiting each channel to a number of levels.
var BLUR* {.importc.}: cstring # Image filter constant applying a Gaussian blur to the image.
var ERODE* {.importc.}: cstring # Image filter constant expanding darker regions in the image.
var DILATE* {.importc.}: cstring # Image filter constant expanding lighter regions in the image.

# --- Key & Mouse Constants ---

var BACKSPACE* {.importc.}: cint # Key code constant for the Backspace key.
var DELETE* {.importc.}: cint # Key code constant for the Delete key.
var ENTER* {.importc.}: cint # Key code constant for the Enter or Return key.
var RETURN* {.importc.}: cint # Key code constant for the Return key.
var TAB* {.importc.}: cint # Key code constant for the Tab key.
var ESCAPE* {.importc.}: cint # Key code constant for the Escape key.
var SHIFT* {.importc.}: cint # Key code constant for the Shift modifier key.
var CONTROL* {.importc.}: cint # Key code constant for the Control modifier key.
var OPTION* {.importc.}: cint # Key code constant for the Option or Alt key.
var ALT* {.importc.}: cint # Key code constant for the Alt key.
var UP_ARROW* {.importc.}: cint # Key code constant for the Up arrow key.
var DOWN_ARROW* {.importc.}: cint # Key code constant for the Down arrow key.
var LEFT_ARROW* {.importc.}: cint # Key code constant for the Left arrow key.
var RIGHT_ARROW* {.importc.}: cint # Key code constant for the Right arrow key.
var ARROW* {.importc.}: cstring # Cursor constant displaying the default pointer arrow.
var CROSS* {.importc.}: cstring # Cursor constant displaying a crosshair cursor.
var HAND* {.importc.}: cstring # Cursor constant displaying a pointer hand cursor.
var MOVE* {.importc.}: cstring # Cursor constant displaying a four-way move cursor.
var TEXT* {.importc.}: cstring # Cursor constant displaying an I-beam text selection cursor.
var WAIT* {.importc.}: cstring # Cursor constant displaying a busy or wait cursor.

# --- Built-in Global Variables ---

var width* {.importc.}: cint # Current width of the p5.js canvas in pixels.
var height* {.importc.}: cint # Current height of the p5.js canvas in pixels.
var windowWidth* {.importc.}: cint # Current width of the browser window in pixels.
var windowHeight* {.importc.}: cint # Current height of the browser window in pixels.
var displayWidth* {.importc.}: cint # Full width of the user's display screen in pixels.
var displayHeight* {.importc.}: cint # Full height of the user's display screen in pixels.
var frameCount* {.importc.}: cint # Number of frames rendered since the sketch started.
var deltaTime* {.importc.}: cfloat # Time elapsed in milliseconds between the previous and current frame.
var focused* {.importc.}: bool # Boolean indicating whether the browser window or canvas has focus.
var mouseX* {.importc.}: cfloat # Current horizontal position of the mouse pointer on the canvas.
var mouseY* {.importc.}: cfloat # Current vertical position of the mouse pointer on the canvas.
var pmouseX* {.importc.}: cfloat # Horizontal position of the mouse pointer in the previous frame.
var pmouseY* {.importc.}: cfloat # Vertical position of the mouse pointer in the previous frame.
var movedX* {.importc.}: cfloat # Horizontal mouse movement delta since the previous mouse event.
var movedY* {.importc.}: cfloat # Vertical mouse movement delta since the previous mouse event.
var mouseButton* {.importc.}: cstring # Currently pressed mouse button constant (LEFT, RIGHT, or CENTER).
var mouseIsPressed* {.importc.}: bool # Boolean indicating whether any mouse button is currently pressed.
var key* {.importc.}: cstring # Character or key name of the most recently pressed key.
var keyCode* {.importc.}: cint # Numeric key code of the most recently pressed key.
var keyIsPressed* {.importc.}: bool # Boolean indicating whether any key is currently held down.
var pixels* {.importc.}: seq[cint] # Flat array of RGBA pixel values populated after calling loadPixels.
var touches* {.importc.}: seq[cfloat] # Array of active touch point objects or coordinates on touch devices.
var deviceOrientation* {.importc.}: cstring # Current orientation of a mobile device, such as landscape or portrait.
var accelerationX* {.importc.}: cfloat # Device acceleration along the X axis excluding gravity.
var accelerationY* {.importc.}: cfloat # Device acceleration along the Y axis excluding gravity.
var accelerationZ* {.importc.}: cfloat # Device acceleration along the Z axis excluding gravity.
var pAccelerationX* {.importc.}: cfloat # Previous frame's device acceleration along the X axis.
var pAccelerationY* {.importc.}: cfloat # Previous frame's device acceleration along the Y axis.
var pAccelerationZ* {.importc.}: cfloat # Previous frame's device acceleration along the Z axis.
var rotationX* {.importc.}: cfloat # Device rotation angle around the X axis.
var rotationY* {.importc.}: cfloat # Device rotation angle around the Y axis.
var rotationZ* {.importc.}: cfloat # Device rotation angle around the Z axis.
var pRotationX* {.importc.}: cfloat # Previous frame's device rotation angle around the X axis.
var pRotationY* {.importc.}: cfloat # Previous frame's device rotation angle around the Y axis.
var pRotationZ* {.importc.}: cfloat # Previous frame's device rotation angle around the Z axis.

# --- Structure & Environment ---

proc createCanvas*(w, h: cint) {.importc.} # Creates a drawing canvas element on the web page.
proc createCanvas*(w, h: cint; renderer: cstring) {.importc.} # Creates a canvas using a specific renderer such as WEBGL.
proc resizeCanvas*(w, h: cint) {.importc.} # Resizes the canvas to the given width and height.
proc noCanvas*() {.importc.} # Prevents the default canvas from being created.
proc createGraphics*(w, h: cint): P5Graphics {.importc.} # Creates an offscreen graphics buffer for drawing.
proc createGraphics*(w, h: cint; renderer: cstring): P5Graphics {.importc.} # Creates an offscreen graphics buffer with a specified renderer.
proc remove*() {.importc.} # Removes the canvas and cleans up p5 event listeners.
proc loop*() {.importc.} # Starts or resumes continuous execution of the draw loop.
proc noLoop*() {.importc.} # Stops p5 from continuously executing code within draw.
proc isLooping*(): bool {.importc.} # Returns true if the draw loop is currently running.
proc redraw*() {.importc.} # Executes the code inside draw once when not looping.
proc frameRate*(): cfloat {.importc.} # Returns the current or target frame rate of the sketch.
proc frameRate*(fps: cfloat) {.importc.} # Sets the target frame rate in frames per second.
proc getTargetFrameRate*(): cfloat {.importc.} # Returns the target frame rate set for the sketch.
proc getDeltaTime*(): cfloat {.importc.} # Returns time in milliseconds since the previous frame.
proc pixelDensity*(): cfloat {.importc.} # Returns the pixel density scaling factor of the canvas.
proc pixelDensity*(val: cfloat) {.importc.} # Sets the pixel scaling factor for high-DPI displays.
proc displayDensity*(): cfloat {.importc.} # Returns the pixel density of the user's display.
proc fullscreen*(): bool {.importc.} # Returns whether the canvas is currently in fullscreen mode.
proc fullscreen*(val: bool) {.importc.} # Toggles fullscreen mode for the canvas.
proc getWindowWidth*(): cint {.importc.} # Returns the inner width of the browser window.
proc getWindowHeight*(): cint {.importc.} # Returns the inner height of the browser window.
proc getWidth*(): cint {.importc.} # Returns the width of the current canvas.
proc getHeight*(): cint {.importc.} # Returns the height of the current canvas.
proc cursor*(kind: cstring) {.importc.} # Changes the mouse cursor appearance using a CSS cursor name.
proc noCursor*() {.importc.} # Hides the mouse cursor over the canvas.
proc isFocused*(): bool {.importc.} # Returns true if the browser window or canvas has focus.
proc print*(msg: cstring) {.importc.} # Logs a message to the browser console.
proc describe*(text: cstring) {.importc.} # Provides an accessible text description of the canvas for screen readers.
proc describeElement*(name, text: cstring) {.importc.} # Provides an accessible description for a specific canvas region or element.

# --- Color ---

proc background*(gray: cint) {.importc.} # Sets the background color using a grayscale value.
proc background*(gray, alpha: cfloat) {.importc.} # Sets the background color using grayscale and alpha values.
proc background*(r, g, b: cint) {.importc.} # Sets the background color using red, green, and blue values.
proc background*(r, g, b, a: cfloat) {.importc.} # Sets the background color using RGBA values.
proc background*(hexOrName: cstring) {.importc.} # Sets the background color using a CSS color string or hex code.
proc background*(col: P5Color) {.importc.} # Sets the background color using a p5.Color object.
proc clear*() {.importc.} # Clears all pixels on the canvas to transparent.
proc color*(gray: cint): P5Color {.importc.} # Creates a grayscale p5.Color object.
proc color*(gray, alpha: cfloat): P5Color {.importc.} # Creates a grayscale p5.Color object with alpha.
proc color*(r, g, b: cint): P5Color {.importc.} # Creates an RGB p5.Color object.
proc color*(r, g, b, a: cfloat): P5Color {.importc.} # Creates an RGBA p5.Color object.
proc color*(hexOrName: cstring): P5Color {.importc.} # Creates a p5.Color object from a CSS string or hex code.
proc colorMode*(mode: cstring) {.importc.} # Changes how color values are interpreted, such as RGB or HSB.
proc colorMode*(mode: cstring; max1: cfloat) {.importc.} # Sets the color mode and a uniform maximum value for channels.
proc colorMode*(mode: cstring; max1, max2, max3: cfloat) {.importc.} # Sets the color mode and individual maxima for three channels.
proc colorMode*(mode: cstring; max1, max2, max3, maxA: cfloat) {.importc.} # Sets the color mode and maxima for three channels plus alpha.
proc fill*(gray: cint) {.importc.} # Sets the fill color for shapes using a grayscale value.
proc fill*(gray, alpha: cfloat) {.importc.} # Sets the fill color using grayscale and alpha values.
proc fill*(r, g, b: cint) {.importc.} # Sets the fill color for shapes using RGB values.
proc fill*(r, g, b, a: cfloat) {.importc.} # Sets the fill color using RGBA values.
proc fill*(hexOrName: cstring) {.importc.} # Sets the fill color using a CSS color string or hex code.
proc fill*(col: P5Color) {.importc.} # Sets the fill color using a p5.Color object.
proc noFill*() {.importc.} # Disables filling shapes with color.
proc stroke*(gray: cint) {.importc.} # Sets the outline and stroke color using a grayscale value.
proc stroke*(gray, alpha: cfloat) {.importc.} # Sets the stroke color using grayscale and alpha values.
proc stroke*(r, g, b: cint) {.importc.} # Sets the stroke color using RGB values.
proc stroke*(r, g, b, a: cfloat) {.importc.} # Sets the stroke color using RGBA values.
proc stroke*(hexOrName: cstring) {.importc.} # Sets the stroke color using a CSS color string or hex code.
proc stroke*(col: P5Color) {.importc.} # Sets the stroke color using a p5.Color object.
proc noStroke*() {.importc.} # Disables drawing outlines and strokes around shapes.
proc strokeWeight*(w: cfloat) {.importc.} # Sets the width of strokes and outlines in pixels.
proc strokeCap*(cap: cstring) {.importc.} # Sets the style used for rendering line endings.
proc strokeJoin*(join: cstring) {.importc.} # Sets the style used for rendering corners where line segments meet.
proc blendMode*(mode: cstring) {.importc.} # Sets how new colors blend with existing canvas pixels.
proc erase*() {.importc.} # Switches drawing commands to erase existing canvas content.
proc erase*(strengthFill, strengthStroke: cfloat) {.importc.} # Sets erase strength for fill and stroke operations.
proc noErase*() {.importc.} # Restores normal non-erasing drawing mode.
proc red*(col: P5Color): cfloat {.importc.} # Extracts the red component from a color.
proc green*(col: P5Color): cfloat {.importc.} # Extracts the green component from a color.
proc blue*(col: P5Color): cfloat {.importc.} # Extracts the blue component from a color.
proc alpha*(col: P5Color): cfloat {.importc.} # Extracts the alpha transparency component from a color.
proc hue*(col: P5Color): cfloat {.importc.} # Extracts the hue component from a color.
proc saturation*(col: P5Color): cfloat {.importc.} # Extracts the saturation component from a color.
proc brightness*(col: P5Color): cfloat {.importc.} # Extracts the brightness component from a color.
proc lightness*(col: P5Color): cfloat {.importc.} # Extracts the lightness component from a color.
proc lerpColor*(c1, c2: P5Color; amt: cfloat): P5Color {.importc.} # Interpolates between two colors by an amount between 0.0 and 1.0.

# --- 2D Primitives & Shapes ---

proc point*(x, y: cfloat) {.importc.} # Draws a single point at the given 2D coordinates.
proc point*(x, y, z: cfloat) {.importc.} # Draws a single point at the given 3D coordinates.
proc line*(x1, y1, x2, y2: cfloat) {.importc.} # Draws a straight line segment between two 2D points.
proc line*(x1, y1, z1, x2, y2, z2: cfloat) {.importc.} # Draws a straight line segment between two 3D points.
proc circle*(x, y, d: cfloat) {.importc.} # Draws a circle given center coordinates and diameter.
proc ellipse*(x, y, w, h: cfloat) {.importc.} # Draws an ellipse at (x, y) with the given width and height.
proc ellipse*(x, y, w, h: cfloat; detail: cint) {.importc.} # Draws an ellipse with a specified number of curve segments.
proc ellipseMode*(mode: cstring) {.importc.} # Changes how ellipse and circle coordinates and sizes are interpreted.
proc rect*(x, y, w, h: cfloat) {.importc.} # Draws a rectangle at (x, y) with the given width and height.
proc rect*(x, y, w, h, tl: cfloat) {.importc.} # Draws a rectangle with uniform rounded corner radius.
proc rect*(x, y, w, h, tl, tr, br, bl: cfloat) {.importc.} # Draws a rectangle with individual corner radii.
proc rectMode*(mode: cstring) {.importc.} # Changes how rectangle coordinates and dimensions are interpreted.
proc square*(x, y, s: cfloat) {.importc.} # Draws a square at (x, y) with side length s.
proc square*(x, y, s, tl: cfloat) {.importc.} # Draws a square with rounded corners.
proc triangle*(x1, y1, x2, y2, x3, y3: cfloat) {.importc.} # Draws a triangle from three 2D vertices.
proc quad*(x1, y1, x2, y2, x3, y3, x4, y4: cfloat) {.importc.} # Draws a quadrilateral from four 2D vertices.
proc arc*(x, y, w, h, startAngle, stopAngle: cfloat) {.importc.} # Draws an elliptical arc between start and stop angles.
proc arc*(x, y, w, h, startAngle, stopAngle: cfloat; mode: cstring) {.importc.} # Draws an arc with a fill mode such as CHORD or PIE.
proc bezier*(x1, y1, x2, y2, x3, y3, x4, y4: cfloat) {.importc.} # Draws a cubic Bezier curve through four control points.
proc bezierDetail*(detail: cint) {.importc.} # Sets the number of segments used to draw Bezier curves.
proc bezierPoint*(a, b, c, d, t: cfloat): cfloat {.importc.} # Evaluates a cubic Bezier coordinate at normalized parameter t.
proc bezierTangent*(a, b, c, d, t: cfloat): cfloat {.importc.} # Evaluates the tangent to a cubic Bezier curve at parameter t.
proc curve*(x1, y1, x2, y2, x3, y3, x4, y4: cfloat) {.importc.} # Draws a Catmull-Rom spline segment through four points.
proc curveDetail*(detail: cint) {.importc.} # Sets the resolution used to render spline curves.
proc curveTightness*(tightness: cfloat) {.importc.} # Adjusts how tightly spline curves bend through control points.
proc curvePoint*(a, b, c, d, t: cfloat): cfloat {.importc.} # Evaluates a spline coordinate at normalized parameter t.
proc curveTangent*(a, b, c, d, t: cfloat): cfloat {.importc.} # Evaluates the tangent to a spline curve at parameter t.
proc beginShape*() {.importc.} # Begins recording vertices for a custom polygon or path.
proc beginShape*(kind: cstring) {.importc.} # Begins recording a custom shape of a specific vertex mode.
proc endShape*() {.importc.} # Finishes recording a custom shape without closing the path.
proc endShape*(mode: cstring) {.importc.} # Finishes recording a custom shape and optionally closes it.
proc vertex*(x, y: cfloat) {.importc.} # Adds a 2D vertex to the current custom shape.
proc vertex*(x, y, z: cfloat) {.importc.} # Adds a 3D vertex to the current custom shape.
proc bezierVertex*(x2, y2, x3, y3, x4, y4: cfloat) {.importc.} # Adds a cubic Bezier curve segment to a custom shape.
proc quadraticVertex*(cx, cy, x3, y3: cfloat) {.importc.} # Adds a quadratic Bezier curve segment to a custom shape.
proc curveVertex*(x, y: cfloat) {.importc.} # Adds a spline control vertex to a custom shape.
proc beginContour*() {.importc.} # Begins a cutout contour inside a custom shape.
proc endContour*() {.importc.} # Ends a cutout contour inside a custom shape.
proc smooth*() {.importc.} # Enables anti-aliased smoothing on shapes and lines.
proc noSmooth*() {.importc.} # Disables anti-aliased smoothing on shapes and lines.

# --- 3D Primitives & WebGL ---

proc plane*(w, h: cfloat) {.importc.} # Draws a 3D plane with the given width and height.
proc plane*(w, h: cfloat; detailX, detailY: cint) {.importc.} # Draws a 3D plane with subdivisions along X and Y.
proc box*(size: cfloat) {.importc.} # Draws a 3D cube with equal side length.
proc box*(w, h, d: cfloat) {.importc.} # Draws a 3D box with width, height, and depth.
proc sphere*(radius: cfloat) {.importc.} # Draws a 3D sphere with the given radius.
proc sphere*(radius: cfloat; detailX, detailY: cint) {.importc.} # Draws a 3D sphere with specified longitude and latitude detail.
proc cylinder*(radius, height: cfloat) {.importc.} # Draws a 3D cylinder with the given radius and height.
proc cone*(radius, height: cfloat) {.importc.} # Draws a 3D cone with the given base radius and height.
proc ellipsoid*(rx, ry, rz: cfloat) {.importc.} # Draws a 3D ellipsoid with radii along X, Y, and Z.
proc torus*(radius, tubeRadius: cfloat) {.importc.} # Draws a 3D torus with major and tube radii.
proc model*(geom: P5Geometry) {.importc.} # Renders a 3D p5.Geometry object in WebGL mode.
proc buildGeometry*(fn: proc()): P5Geometry {.importc.} # Compiles 3D shapes drawn inside a callback into reusable geometry.
proc orbitControl*() {.importc.} # Enables dragging and zooming the 3D camera with the mouse or touch.
proc camera*(x, y, z: cfloat) {.importc.} # Sets the 3D camera position looking at the origin.
proc camera*(x, y, z, centerX, centerY, centerZ, upX, upY, upZ: cfloat) {.importc.} # Sets 3D camera position, target point, and up vector.
proc perspective*() {.importc.} # Sets a default perspective projection in WebGL mode.
proc perspective*(fovy, aspect, near, far: cfloat) {.importc.} # Sets a custom perspective frustum in WebGL mode.
proc ortho*() {.importc.} # Sets an orthographic projection in WebGL mode.
proc ortho*(left, right, bottom, top, near, far: cfloat) {.importc.} # Sets custom orthographic clipping planes in WebGL mode.
proc frustum*(left, right, bottom, top, near, far: cfloat) {.importc.} # Sets a custom perspective viewing frustum.
proc lights*() {.importc.} # Enables default ambient and directional lighting in WebGL mode.
proc noLights*() {.importc.} # Disables all lights in WebGL mode.
proc ambientLight*(gray: cfloat) {.importc.} # Adds uniform ambient light from a grayscale value.
proc ambientLight*(r, g, b: cfloat) {.importc.} # Adds uniform ambient light from RGB values.
proc directionalLight*(r, g, b, nx, ny, nz: cfloat) {.importc.} # Adds directional light shining along a normalized direction vector.
proc pointLight*(r, g, b, x, y, z: cfloat) {.importc.} # Adds point light radiating outward from a 3D position.
proc spotLight*(r, g, b, x, y, z, nx, ny, nz: cfloat) {.importc.} # Adds a focused cone of light from a 3D position and direction.
proc specularColor*(r, g, b: cfloat) {.importc.} # Sets the color of specular light highlights.
proc ambientMaterial*(r, g, b: cfloat) {.importc.} # Sets how a material reflects ambient light.
proc emissiveMaterial*(r, g, b: cfloat) {.importc.} # Sets light emitted directly by a material regardless of scene lights.
proc specularMaterial*(r, g, b: cfloat) {.importc.} # Sets the color of specular reflections on a material.
proc shininess*(shine: cfloat) {.importc.} # Sets the sharpness of specular highlights on materials.
proc normalMaterial*() {.importc.} # Colors surfaces based on their surface normal vectors.
proc texture*(imgOrGraphics: P5Image) {.importc.} # Applies an image as a texture onto subsequent 3D shapes.
proc texture*(graphics: P5Graphics) {.importc.} # Applies an offscreen graphics buffer as a 3D texture.
proc textureMode*(mode: cstring) {.importc.} # Sets whether texture coordinates use normalized or pixel units.
proc shader*(sh: P5Shader) {.importc.} # Activates a custom shader program in WebGL mode.
proc resetShader*() {.importc.} # Restores the default built-in WebGL shader.
proc createShader*(vertSrc, fragSrc: cstring): P5Shader {.importc.} # Compiles a custom vertex and fragment shader from GLSL strings.
proc loadShader*(vertPath, fragPath: cstring): P5Shader {.importc.} # Loads vertex and fragment shader files to create a p5.Shader.

# --- Transforms ---

proc push*() {.importc.} # Saves the current drawing style and transformation matrix stack.
proc pop*() {.importc.} # Restores the previous drawing style and transformation matrix stack.
proc resetMatrix*() {.importc.} # Resets the current transformation matrix to the identity matrix.
proc translate*(x, y: cfloat) {.importc.} # Translates the coordinate origin by (x, y).
proc translate*(x, y, z: cfloat) {.importc.} # Translates the coordinate origin by (x, y, z).
proc rotate*(angle: cfloat) {.importc.} # Rotates the 2D coordinate system by the given angle.
proc rotateX*(angle: cfloat) {.importc.} # Rotates the 3D coordinate system around the X axis.
proc rotateY*(angle: cfloat) {.importc.} # Rotates the 3D coordinate system around the Y axis.
proc rotateZ*(angle: cfloat) {.importc.} # Rotates the 3D coordinate system around the Z axis.
proc scale*(s: cfloat) {.importc.} # Uniformly scales coordinates by factor s.
proc scale*(x, y: cfloat) {.importc.} # Non-uniformly scales 2D coordinates along X and Y.
proc scale*(x, y, z: cfloat) {.importc.} # Non-uniformly scales 3D coordinates along X, Y, and Z.
proc shearX*(angle: cfloat) {.importc.} # Shears coordinates horizontally by the given angle.
proc shearY*(angle: cfloat) {.importc.} # Shears coordinates vertically by the given angle.
proc applyMatrix*(a, b, c, d, e, f: cfloat) {.importc.} # Multiplies the current 2D transformation matrix by six values.

# --- Typography ---

proc loadFont*(path: cstring): P5Font {.importc.} # Loads an OpenType or TrueType font file as a p5.Font.
proc textFont*(font: P5Font) {.importc.} # Sets the active font used by text drawing functions.
proc textFont*(fontName: cstring) {.importc.} # Sets the active font family name used for drawing text.
proc textSize*(size: cfloat) {.importc.} # Sets the font size in pixels for subsequent text calls.
proc textLeading*(leading: cfloat) {.importc.} # Sets the vertical line spacing in pixels between lines of text.
proc textStyle*(style: cstring) {.importc.} # Sets text style such as NORMAL, ITALIC, or BOLD.
proc textAlign*(horizAlign: cstring) {.importc.} # Sets horizontal text alignment such as LEFT, CENTER, or RIGHT.
proc textAlign*(horizAlign, vertAlign: cstring) {.importc.} # Sets both horizontal and vertical text alignment.
proc text*(str: cstring; x, y: cfloat) {.importc.} # Draws a string of text at position (x, y).
proc text*(str: cstring; x, y, boxW, boxH: cfloat) {.importc.} # Draws text wrapped within a bounding box at (x, y).
proc textWidth*(str: cstring): cfloat {.importc.} # Calculates the rendered pixel width of a string at current settings.
proc textAscent*(): cfloat {.importc.} # Returns the ascent height of the current font at its current size.
proc textDescent*(): cfloat {.importc.} # Returns the descent depth of the current font at its current size.

# --- Image & Pixels ---

proc loadImage*(path: cstring): P5Image {.importc.} # Loads an image from a file path or URL into a p5.Image.
proc createImage*(w, h: cint): P5Image {.importc.} # Creates a blank p5.Image with the given width and height.
proc image*(img: P5Image; x, y: cfloat) {.importc.} # Draws a p5.Image onto the canvas at (x, y).
proc image*(img: P5Image; x, y, w, h: cfloat) {.importc.} # Draws a p5.Image scaled to width w and height h.
proc image*(graphics: P5Graphics; x, y: cfloat) {.importc.} # Draws an offscreen graphics buffer onto the canvas at (x, y).
proc image*(graphics: P5Graphics; x, y, w, h: cfloat) {.importc.} # Draws an offscreen graphics buffer scaled to (w, h).
proc imageMode*(mode: cstring) {.importc.} # Changes how image coordinates and sizes are interpreted.
proc tint*(gray: cint) {.importc.} # Applies a grayscale tint to subsequent image drawing calls.
proc tint*(r, g, b: cint) {.importc.} # Applies an RGB color tint to subsequent image drawing calls.
proc tint*(r, g, b, a: cfloat) {.importc.} # Applies an RGBA tint and transparency to drawn images.
proc noTint*() {.importc.} # Removes any active image tint.
proc filter*(kind: cstring) {.importc.} # Applies an image filter such as GRAY, INVERT, or BLUR to the canvas.
proc filter*(kind: cstring; param: cfloat) {.importc.} # Applies a parameterized image filter such as BLUR or POSTERIZE.
proc copy*(x, y, w, h, dx, dy, dw, dh: cfloat) {.importc.} # Copies a region of pixels from the canvas to another region.
proc get*(): P5Image {.importc.} # Captures and returns a copy of the entire canvas as a p5.Image.
proc get*(x, y: cint): P5Color {.importc.} # Returns the color of the single canvas pixel at (x, y).
proc get*(x, y, w, h: cint): P5Image {.importc.} # Returns a rectangular region of the canvas as a p5.Image.
proc set*(x, y: cint; col: P5Color) {.importc.} # Sets the color of a single pixel in the pixels array or canvas.
proc loadPixels*() {.importc.} # Loads canvas pixel data into the global pixels array.
proc updatePixels*() {.importc.} # Applies changes made to the pixels array back onto the canvas.
proc saveCanvas*(filename: cstring) {.importc.} # Downloads the current canvas as an image file.

# --- Input: Mouse, Keyboard & Touch ---

proc getMouseX*(): cfloat {.importc.} # Returns the current horizontal mouse coordinate on the canvas.
proc getMouseY*(): cfloat {.importc.} # Returns the current vertical mouse coordinate on the canvas.
proc getPmouseX*(): cfloat {.importc.} # Returns the previous frame's horizontal mouse coordinate.
proc getPmouseY*(): cfloat {.importc.} # Returns the previous frame's vertical mouse coordinate.
proc getMovedX*(): cfloat {.importc.} # Returns the horizontal change in mouse position since the last event.
proc getMovedY*(): cfloat {.importc.} # Returns the vertical change in mouse position since the last event.
proc getMouseButton*(): cstring {.importc.} # Returns which mouse button is pressed, such as LEFT, RIGHT, or CENTER.
proc getMouseIsPressed*(): bool {.importc.} # Returns true while any mouse button is held down.
proc getKey*(): cstring {.importc.} # Returns the most recently pressed key as a character string.
proc getKeyCode*(): cint {.importc.} # Returns the numeric key code for the most recently pressed key.
proc getKeyIsPressed*(): bool {.importc.} # Returns true while any keyboard key is held down.
proc keyIsDown*(code: cint): bool {.importc.} # Returns true if the key with the given keyCode is currently held down.
proc getTouches*(): seq[cfloat] {.importc.} # Returns touch point data for active touch interactions.

# --- Math, Random & Noise ---

proc abs*(n: cfloat): cfloat {.importc.} # Returns the absolute value of a floating-point number.
proc ceil*(n: cfloat): cfloat {.importc.} # Rounds a number up to the nearest integer value.
proc floor*(n: cfloat): cfloat {.importc.} # Rounds a number down to the nearest integer value.
proc round*(n: cfloat): cint {.importc.} # Rounds a number to the nearest integer.
proc constrain*(n, low, high: cfloat): cfloat {.importc.} # Clamps a value to stay within a minimum and maximum range.
proc dist*(x1, y1, x2, y2: cfloat): cfloat {.importc.} # Calculates the 2D Euclidean distance between two points.
proc dist*(x1, y1, z1, x2, y2, z2: cfloat): cfloat {.importc.} # Calculates the 3D Euclidean distance between two points.
proc mag*(x, y: cfloat): cfloat {.importc.} # Calculates the magnitude of a 2D vector (x, y).
proc lerp*(start, stop, amt: cfloat): cfloat {.importc.} # Linearly interpolates between start and stop by amt.
proc map*(value, start1, stop1, start2, stop2: cfloat): cfloat {.importc.} # Re-maps a number from one range to another range.
proc norm*(value, start, stop: cfloat): cfloat {.importc.} # Normalizes a number from a range into a value between 0.0 and 1.0.
proc sq*(n: cfloat): cfloat {.importc.} # Squares a number and returns the result.
proc sqrt*(n: cfloat): cfloat {.importc.} # Returns the square root of a number.
proc pow*(base, exp: cfloat): cfloat {.importc.} # Raises a base number to an exponent.
proc exp*(n: cfloat): cfloat {.importc.} # Returns Euler's number e raised to the given power.
proc log*(n: cfloat): cfloat {.importc.} # Returns the natural logarithm of a number.
proc min*(a, b: cfloat): cfloat {.importc.} # Returns the smaller of two numbers.
proc max*(a, b: cfloat): cfloat {.importc.} # Returns the larger of two numbers.
proc sin*(angle: cfloat): cfloat {.importc.} # Returns the sine of an angle in radians or degrees.
proc cos*(angle: cfloat): cfloat {.importc.} # Returns the cosine of an angle in radians or degrees.
proc tan*(angle: cfloat): cfloat {.importc.} # Returns the tangent of an angle in radians or degrees.
proc asin*(val: cfloat): cfloat {.importc.} # Returns the arc sine of a value.
proc acos*(val: cfloat): cfloat {.importc.} # Returns the arc cosine of a value.
proc atan*(val: cfloat): cfloat {.importc.} # Returns the arc tangent of a value.
proc atan2*(y, x: cfloat): cfloat {.importc.} # Returns the angle in radians from the positive X axis to point (x, y).
proc degrees*(radians: cfloat): cfloat {.importc.} # Converts an angle measurement from radians to degrees.
proc radians*(degrees: cfloat): cfloat {.importc.} # Converts an angle measurement from degrees to radians.
proc angleMode*(mode: cstring) {.importc.} # Sets whether angle functions expect RADIANS or DEGREES.
proc random*(): cfloat {.importc.} # Returns a random floating-point number between 0.0 and 1.0.
proc random*(high: cfloat): cfloat {.importc.} # Returns a random floating-point number between 0.0 and high.
proc random*(low, high: cfloat): cfloat {.importc.} # Returns a random floating-point number between low and high.
proc randomSeed*(seed: cint) {.importc.} # Sets the seed value for p5's random number generator.
proc randomGaussian*(): cfloat {.importc.} # Returns a normally distributed random number with mean 0 and std dev 1.
proc randomGaussian*(mean, sd: cfloat): cfloat {.importc.} # Returns a normally distributed random number with given mean and std dev.
proc noise*(x: cfloat): cfloat {.importc.} # Returns 1D Perlin noise value at coordinate x.
proc noise*(x, y: cfloat): cfloat {.importc.} # Returns 2D Perlin noise value at coordinates (x, y).
proc noise*(x, y, z: cfloat): cfloat {.importc.} # Returns 3D Perlin noise value at coordinates (x, y, z).
proc noiseSeed*(seed: cint) {.importc.} # Sets the seed value for the Perlin noise generator.
proc noiseDetail*(lod: cint; falloff: cfloat) {.importc.} # Adjusts the octave count and falloff factor of Perlin noise.

# --- Time & Date ---

proc millis*(): cfloat {.importc.} # Returns milliseconds elapsed since the sketch started.
proc second*(): cint {.importc.} # Returns the current second (0 through 59) from the system clock.
proc minute*(): cint {.importc.} # Returns the current minute (0 through 59) from the system clock.
proc hour*(): cint {.importc.} # Returns the current hour (0 through 23) from the system clock.
proc day*(): cint {.importc.} # Returns the current day of the month (1 through 31).
proc month*(): cint {.importc.} # Returns the current month (1 through 12).
proc year*(): cint {.importc.} # Returns the current full four-digit year.

# --- DOM & Data ---

proc select*(selector: cstring): P5Element {.importc.} # Selects the first matching DOM element using a CSS selector.
proc selectAll*(selector: cstring): seq[P5Element] {.importc.} # Selects all matching DOM elements as a sequence.
proc createDiv*(html: cstring): P5Element {.importc.} # Creates a new `<div>` element in the DOM.
proc createP*(html: cstring): P5Element {.importc.} # Creates a new `<p>` paragraph element in the DOM.
proc createSpan*(html: cstring): P5Element {.importc.} # Creates a new `<span>` element in the DOM.
proc createButton*(label: cstring): P5Element {.importc.} # Creates a clickable `<button>` element with the given label.
proc createInput*(value: cstring): P5Element {.importc.} # Creates a text `<input>` field element.
proc createSlider*(minVal, maxVal, value, step: cfloat): P5Element {.importc.} # Creates an HTML range slider element.
proc createCheckbox*(label: cstring; checked: bool): P5Element {.importc.} # Creates a checkbox input element with an optional label.
proc createSelect*(): P5Element {.importc.} # Creates a dropdown `<select>` menu element.
proc httpGet*(path: cstring) {.importc.} # Sends an HTTP GET request to the specified URL or path.
proc httpPost*(path: cstring) {.importc.} # Sends an HTTP POST request to the specified URL or path.
proc saveJSON*(data: cstring; filename: cstring) {.importc.} # Saves JSON data to a file download.
proc saveStrings*(list: seq[cstring]; filename: cstring) {.importc.} # Saves an array of strings to a downloaded text file.
proc saveTable*(table: cstring; filename: cstring) {.importc.} # Saves tabular data to a downloaded file.
