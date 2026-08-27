package electronhx.app;

import js.lib.Promise;

/** Electron path names admitted by the proven application lifecycle surface. */
enum abstract AppPathName(String) to String {
  final UserData = "userData";
}

/** Exact application event with no native callback values. */
enum abstract AppNoArgEventName(String) to String {
  final WindowAllClosed = "window-all-closed";
}

/** Exact application event that reports activation visibility. */
enum abstract AppActivateEventName(String) to String {
  final Activate = "activate";
}

/** Exact Electron event value delivered during application activation. */
@:ts.type("import('electron').Event")
extern class AppEvent {}

/**
  Exact binding for Electron application lifecycle and private path selection.

  Consumers own every lifecycle decision and must not expose a native path to
  an untrusted renderer. This binding does not select storage or window policy.
**/
@:jsRequire("electron", "app")
extern class App {
  static function enableSandbox():Void;
  static function whenReady():Promise<Void>;
  static function getAppPath():String;
  static function getPath(name:AppPathName):String;
  static function requestSingleInstanceLock():Bool;
  @:native("on") static function onWindowAllClosed(
    event:AppNoArgEventName,
    listener:Void->Void
  ):App;
  @:native("on") static function onActivate(
    event:AppActivateEventName,
    listener:(AppEvent, Bool)->Void
  ):App;
  static function quit():Void;
  static function exit(exitCode:Int):Void;
}
