package webcompat;

import haxe.io.Bytes;
import openfl.utils.Assets;

/**
 * In-memory virtual file system used by the HTML5 build.
 *
 * - Reads fall back to the assets embedded/bundled in the build (openfl.utils.Assets).
 * - Writes (chart backups, saves, logs, ...) go to memory and text files are mirrored
 *   to the browser's localStorage so they survive a page reload.
 */
class VirtualFS
{
	static inline var STORAGE_KEY:String = 'psych_vfs_v1';

	static var files:Map<String, Bytes> = new Map();
	static var dirs:Map<String, Bool> = new Map();
	static var deleted:Map<String, Bool> = new Map();
	static var assetIds:Array<String> = null;
	static var assetDirs:Map<String, Bool> = null;
	static var loaded:Bool = false;

	public static function normalize(path:String):String
	{
		if (path == null) return '';
		var p:String = path.split('\\').join('/');
		while (p.indexOf('//') >= 0) p = p.split('//').join('/');
		while (StringTools.startsWith(p, './')) p = p.substr(2);
		while (p.length > 1 && StringTools.endsWith(p, '/')) p = p.substr(0, p.length - 1);
		return p;
	}

	static function init():Void
	{
		if (loaded) return;
		loaded = true;
		#if js
		try
		{
			var raw:String = js.Browser.getLocalStorage().getItem(STORAGE_KEY);
			if (raw != null)
			{
				var data:Dynamic = haxe.Json.parse(raw);
				for (key in Reflect.fields(data))
					files.set(key, Bytes.ofString(Reflect.field(data, key)));
			}
		}
		catch (e:Dynamic) {}
		#end
	}

	static function buildAssetIndex():Void
	{
		if (assetIds != null) return;
		assetIds = [];
		assetDirs = new Map();
		try
		{
			for (id in Assets.list())
			{
				var n:String = normalize(id);
				assetIds.push(n);
				var parts:Array<String> = n.split('/');
				var acc:String = '';
				for (i in 0...parts.length - 1)
				{
					acc = (i == 0) ? parts[0] : acc + '/' + parts[i];
					assetDirs.set(acc, true);
				}
			}
		}
		catch (e:Dynamic) {}
	}

	static function persist():Void
	{
		#if js
		try
		{
			var out:Dynamic = {};
			for (key => bytes in files)
			{
				// only small text-like files are mirrored to localStorage
				if (bytes.length <= 262144 && isProbablyText(key))
					Reflect.setField(out, key, bytes.toString());
			}
			js.Browser.getLocalStorage().setItem(STORAGE_KEY, haxe.Json.stringify(out));
		}
		catch (e:Dynamic) {}
		#end
	}

	static function isProbablyText(path:String):Bool
	{
		var lower:String = path.toLowerCase();
		for (ext in ['.json', '.txt', '.lua', '.hx', '.hscript', '.xml', '.csv', '.log', '.scoreboard', '.chart', '.bak', '.backup'])
			if (StringTools.endsWith(lower, ext)) return true;
		return false;
	}

	public static function exists(path:String):Bool
	{
		init();
		var p:String = normalize(path);
		if (p == '' || p == '.') return true;
		if (files.exists(p) || dirs.exists(p)) return true;
		if (deleted.exists(p)) return false;
		buildAssetIndex();
		return assetDirs.exists(p) || assetIds.indexOf(p) >= 0 || Assets.exists(p);
	}

	public static function isDirectory(path:String):Bool
	{
		init();
		var p:String = normalize(path);
		if (p == '' || p == '.') return true;
		if (dirs.exists(p)) return true;
		if (files.exists(p)) return false;
		buildAssetIndex();
		return assetDirs.exists(p);
	}

	public static function createDirectory(path:String):Void
	{
		init();
		var p:String = normalize(path);
		var acc:String = '';
		for (part in p.split('/'))
		{
			if (part == '') continue;
			acc = (acc == '') ? part : acc + '/' + part;
			dirs.set(acc, true);
		}
	}

	public static function readDirectory(path:String):Array<String>
	{
		init();
		buildAssetIndex();
		var p:String = normalize(path);
		var prefix:String = (p == '' || p == '.') ? '' : p + '/';
		var found:Map<String, Bool> = new Map();

		function addFrom(full:String):Void
		{
			if (prefix != '' && !StringTools.startsWith(full, prefix)) return;
			var rest:String = full.substr(prefix.length);
			if (rest == '') return;
			var slash:Int = rest.indexOf('/');
			found.set(slash < 0 ? rest : rest.substr(0, slash), true);
		}

		for (id in assetIds) if (!deleted.exists(id)) addFrom(id);
		for (k in files.keys()) addFrom(k);
		for (k in dirs.keys()) addFrom(k);

		var list:Array<String> = [for (k in found.keys()) k];
		list.sort((a, b) -> a < b ? -1 : (a > b ? 1 : 0));
		return list;
	}

	public static function readBytes(path:String):Bytes
	{
		init();
		var p:String = normalize(path);
		if (files.exists(p)) return files.get(p);
		if (!deleted.exists(p))
		{
			var asset:Bytes = null;
			try { asset = Assets.getBytes(p); } catch (e:Dynamic) {}
			if (asset != null) return asset;
		}
		throw 'File not found: $path';
	}

	public static function readText(path:String):String
	{
		init();
		var p:String = normalize(path);
		if (files.exists(p)) return files.get(p).toString();
		if (!deleted.exists(p))
		{
			var text:String = null;
			try { text = Assets.getText(p); } catch (e:Dynamic) {}
			if (text != null) return text;
		}
		throw 'File not found: $path';
	}

	public static function writeBytes(path:String, bytes:Bytes):Void
	{
		init();
		var p:String = normalize(path);
		var slash:Int = p.lastIndexOf('/');
		if (slash > 0) createDirectory(p.substr(0, slash));
		files.set(p, bytes);
		deleted.remove(p);
		persist();
	}

	public static function writeText(path:String, content:String):Void
		writeBytes(path, Bytes.ofString(content));

	public static function deleteFile(path:String):Void
	{
		init();
		var p:String = normalize(path);
		files.remove(p);
		deleted.set(p, true);
		persist();
	}

	public static function deleteDirectory(path:String):Void
	{
		init();
		var p:String = normalize(path);
		dirs.remove(p);
		var prefix:String = p + '/';
		for (k in [for (k in files.keys()) k])
			if (StringTools.startsWith(k, prefix)) files.remove(k);
		persist();
	}

	public static function rename(from:String, to:String):Void
	{
		var bytes:Bytes = readBytes(from);
		writeBytes(to, bytes);
		deleteFile(from);
	}
}
