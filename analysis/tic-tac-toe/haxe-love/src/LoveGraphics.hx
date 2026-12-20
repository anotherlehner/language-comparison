@:native("love.graphics")
extern class LoveGraphics {
	static function newFont(size:Int):Dynamic;
	static function setColor(red:Float, green:Float, blue:Float, alpha:Float):Void;
	static function setFont(font:Dynamic):Void;
	static function printf(text:String, x:Float, y:Float, width:Float, ?align:String):Void;
	static function clear(red:Float, green:Float, blue:Float, alpha:Float):Void;
	static function rectangle(mode:String, x:Float, y:Float, width:Float, height:Float, ?rx:Float, ?ry:Float):Void;
	static function setScissor(?x:Int, ?y:Int, ?width:Int, ?height:Int):Void;
}
