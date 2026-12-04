{{flutter_js}}
{{flutter_build_config}}

const swVersion = {{flutter_service_worker_version}};
const loadOptions = {
  config: {
    canvasKitBaseUrl: 'canvaskit/',
  },
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    if (typeof window.__onFlutterAppMounted === 'function') {
      window.__onFlutterAppMounted();
    }
  },
};

if (swVersion) {
  loadOptions.serviceWorkerSettings = {
    serviceWorkerVersion: swVersion,
  };
}

_flutter.loader.load(loadOptions).catch(function (err) {
  console.error('Flutter failed to bootstrap:', err);
  if (typeof window.__onFlutterBootError === 'function') {
    window.__onFlutterBootError();
  }
});
