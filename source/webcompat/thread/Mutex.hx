package webcompat.thread;

/** No-op stand-in for `sys.thread.Mutex` (single-threaded JS). */
class Mutex
{
	public function new() {}

	public function acquire():Void {}

	public function tryAcquire():Bool
		return true;

	public function release():Void {}
}
