package webcompat;

/** Subset of the `Sys` class for the HTML5 build (there is no OS access in a browser). */
class Sys
{
	public static function getCwd():String
		return './';

	public static function setCwd(s:String):Void {}

	public static function systemName():String
		return 'Web';

	public static function time():Float
		return haxe.Timer.stamp();

	public static function cpuTime():Float
		return haxe.Timer.stamp();

	/** A browser tab cannot block; sleeping is a no-op. */
	public static function sleep(seconds:Float):Void {}

	public static function args():Array<String>
		return [];

	public static function getEnv(s:String):String
		return null;

	public static function putEnv(s:String, v:String):Void {}

	public static function programPath():String
		return './';

	public static function command(cmd:String, ?args:Array<String>):Int
		return 1;

	public static function exit(code:Int):Void
	{
		#if js
		js.Browser.window.location.reload();
		#end
	}

	public static function println(v:Dynamic):Void
		trace(v);

	public static function print(v:Dynamic):Void
		trace(v);
}
