package webcompat.thread;

/**
 * Stand-in for `sys.thread.FixedThreadPool` on HTML5, where there are no threads.
 * Tasks run immediately on the (only) JS thread.
 */
class FixedThreadPool
{
	public var threadsCount(default, null):Int;

	public function new(threadsCount:Int)
	{
		this.threadsCount = threadsCount;
	}

	public function run(task:Void->Void):Void
	{
		try
			task()
		catch (e:Dynamic)
			trace('Task failed: $e');
	}

	public function shutdown():Void {}
}
