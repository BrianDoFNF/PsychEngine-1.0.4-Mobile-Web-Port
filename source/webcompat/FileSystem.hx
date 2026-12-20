package webcompat;

/** Subset of `sys.FileSystem` for the HTML5 build, backed by `VirtualFS`. */
class FileSystem
{
	public static function exists(path:String):Bool
		return VirtualFS.exists(path);

	public static function isDirectory(path:String):Bool
		return VirtualFS.isDirectory(path);

	public static function readDirectory(path:String):Array<String>
		return VirtualFS.readDirectory(path);

	public static function createDirectory(path:String):Void
		VirtualFS.createDirectory(path);

	public static function deleteFile(path:String):Void
		VirtualFS.deleteFile(path);

	public static function deleteDirectory(path:String):Void
		VirtualFS.deleteDirectory(path);

	public static function rename(path:String, newPath:String):Void
		VirtualFS.rename(path, newPath);

	public static function fullPath(relPath:String):String
		return VirtualFS.normalize(relPath);

	public static function absolutePath(relPath:String):String
		return VirtualFS.normalize(relPath);
}
