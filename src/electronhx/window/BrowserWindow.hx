package electronhx.window;

import js.lib.Promise;

typedef BrowserWindowWebPreferences = {
  final ?preload:String;
  final ?nodeIntegration:Bool;
  final ?nodeIntegrationInWorker:Bool;
  final ?nodeIntegrationInSubFrames:Bool;
  final ?contextIsolation:Bool;
  final ?sandbox:Bool;
  final ?webSecurity:Bool;
  final ?allowRunningInsecureContent:Bool;
  final ?experimentalFeatures:Bool;
  final ?webviewTag:Bool;
}

typedef BrowserWindowOptions = {
  final ?width:Int;
  final ?height:Int;
  final ?minWidth:Int;
  final ?minHeight:Int;
  final ?show:Bool;
  final ?backgroundColor:String;
  final ?webPreferences:BrowserWindowWebPreferences;
}

enum abstract BrowserWindowEventName(String) to String {
  final ReadyToShow = "ready-to-show";
}

enum abstract WebContentsNavigationEventName(String) to String {
  final WillNavigate = "will-navigate";
}

enum abstract WindowOpenAction(String) to String {
  final Deny = "deny";
}

typedef WindowOpenHandlerResponse = {
  final action:WindowOpenAction;
}

/** Exact Electron event operation needed to reject native navigation. */
@:ts.type("import('electron').Event")
extern class ElectronEvent {
  function preventDefault():Void;
}

/** Exact Electron facts supplied to a new-window policy callback. */
@:ts.type("import('electron').HandlerDetails")
extern class WindowOpenDetails {
  final url:String;
}

/** Bounded renderer-host operations used by application-owned window policy. */
@:ts.type("import('electron').WebContents")
extern class BrowserWebContents {
  function setWindowOpenHandler(
    handler:WindowOpenDetails->WindowOpenHandlerResponse
  ):Void;

  @:native("on") function onNavigation(
    event:WebContentsNavigationEventName,
    listener:(ElectronEvent, String)->Void
  ):BrowserWebContents;

  function getURL():String;
}

/**
  Exact binding for one Electron browser window.

  Consumers own all option values, files, navigation rules, lifecycle, and user
  experience. This binding does not create a reusable shell or policy layer.
**/
@:jsRequire("electron", "BrowserWindow")
extern class BrowserWindow {
  final webContents:BrowserWebContents;

  function new(options:BrowserWindowOptions);
  static function getAllWindows():Array<BrowserWindow>;

  function loadFile(filePath:String):Promise<Void>;
  function once(event:BrowserWindowEventName, listener:Void->Void):BrowserWindow;
  function show():Void;
  function destroy():Void;
  function isDestroyed():Bool;
}
