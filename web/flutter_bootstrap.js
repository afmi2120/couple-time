{{flutter_js}}
{{flutter_build_config}}

// 未収録の文字でも外部のフォント配信サービスには接続しない。
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href,
    fontFallbackBaseUrl: new URL('assets/fonts/fallback/', document.baseURI).href
  }
});
