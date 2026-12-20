package webcompat;

import haxe.io.Bytes;

/** Subset of `sys.io.File` for the HTML5 build, backed by `VirtualFS`. */
class File
{
	public static function getContent(path:String):String
		return VirtualFS.readText(path);

	public static function getBytes(path:String):Bytes
		return VirtualFS.readBytes(path);

	public static function saveContent(path:String, content:String):Void
		VirtualFS.writeText(path, content);

	public static function saveBytes(path:String, bytes:Bytes):Void
		VirtualFS.writeBytes(path, bytes);

	public static function copy(srcPath:String, dstPath:String):Void
		VirtualFS.writeBytes(dstPath, VirtualFS.readBytes(srcPath));
}
