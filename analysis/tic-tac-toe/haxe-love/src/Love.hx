@:native("love")
extern class Love {
	static var load:Void->Void;
	static var draw:Void->Void;
	static var textinput:String->Void;
	static var keypressed:String->Void;
	static var mousepressed:(Float, Float, Int)->Void;
}
