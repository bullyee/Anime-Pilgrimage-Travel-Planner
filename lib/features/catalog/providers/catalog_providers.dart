import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_planner/features/poi/services/anitabi_api_service.dart';
import 'package:trip_planner/features/poi/services/anitabi_static_data.dart';
import 'package:trip_planner/features/routes/providers/example_routes_providers.dart';

import '../services/anitabi_catalog_source.dart';
import '../services/catalog_mirror_config.dart';
import '../services/curated_routes_catalog_source.dart';
import '../services/pilgrimage_catalog.dart';
import '../services/spatial_grid_client.dart';

/// Curated first-party pilgrimage routes catalog source.
final curatedRoutesCatalogSourceProvider =
    Provider<CuratedRoutesCatalogSource>((ref) {
  return CuratedRoutesCatalogSource(ref.watch(exampleRoutesSourceProvider));
});

/// Anitabi static-index + Bangumi search catalog source.
final anitabiCatalogSourceProvider = Provider<AnitabiCatalogSource>((ref) {
  final client = AnitabiApiService.identifiedClient();
  ref.onDispose(client.close);
  final mirrorRoot = CatalogMirrorConfig.resolveMirrorRoot();
  const cacheDir = kIsWeb ? null : AnitabiApiService.staticDataCacheDir;
  return AnitabiCatalogSource(
    staticData: AnitabiStaticData(
      client: client,
      cacheDir: AnitabiApiService.staticDataCacheDir,
      baseUrls: CatalogMirrorConfig.resolveAnitabiBaseUrls(),
    ),
    spatialGridClient: mirrorRoot == null
        ? null
        : SpatialGridClient(
            client: client,
            mirrorRoot: mirrorRoot,
            cacheDir: cacheDir,
          ),
    client: client,
  );
});

/// Unified pilgrimage catalog combining curated first-party routes and
/// community Anitabi/Bangumi datasets with graceful partial-outage fallback.
final pilgrimageCatalogProvider = Provider<PilgrimageCatalogSource>((ref) {
  return CompositePilgrimageCatalog([
    ref.watch(curatedRoutesCatalogSourceProvider),
    ref.watch(anitabiCatalogSourceProvider),
  ]);
});
