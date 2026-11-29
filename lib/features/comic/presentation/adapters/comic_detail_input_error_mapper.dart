import 'package:y300/features/comic/domain/services/comic_catalog_url_policy.dart';
import 'package:y300/features/comic/domain/services/comic_manual_episode_url_policy.dart';
import 'package:y300/features/library_shared/domain/contracts/detail_module_adapter.dart';

DetailCatalogInputErrorCode mapComicCatalogInputError(
  ComicCatalogUrlInputErrorCode code,
) {
  return switch (code) {
    ComicCatalogUrlInputErrorCode.invalidUrl =>
      DetailCatalogInputErrorCode.invalidUrl,
    ComicCatalogUrlInputErrorCode.incompleteUrl =>
      DetailCatalogInputErrorCode.incompleteUrl,
    ComicCatalogUrlInputErrorCode.unsupportedScheme =>
      DetailCatalogInputErrorCode.unsupportedScheme,
    ComicCatalogUrlInputErrorCode.unexpectedHost =>
      DetailCatalogInputErrorCode.unexpectedHost,
    ComicCatalogUrlInputErrorCode.notTagCatalog =>
      DetailCatalogInputErrorCode.notTagCatalog,
  };
}

DetailManualChapterInputErrorCode mapComicManualChapterInputError(
  ComicManualEpisodeInputErrorCode code,
) {
  return switch (code) {
    ComicManualEpisodeInputErrorCode.emptyInput =>
      DetailManualChapterInputErrorCode.emptyInput,
    ComicManualEpisodeInputErrorCode.invalidUrl =>
      DetailManualChapterInputErrorCode.invalidUrl,
    ComicManualEpisodeInputErrorCode.unsupportedScheme =>
      DetailManualChapterInputErrorCode.unsupportedScheme,
    ComicManualEpisodeInputErrorCode.unexpectedHost =>
      DetailManualChapterInputErrorCode.unexpectedHost,
    ComicManualEpisodeInputErrorCode.unsupportedThreadUrl =>
      DetailManualChapterInputErrorCode.unsupportedThreadUrl,
    ComicManualEpisodeInputErrorCode.missingTid =>
      DetailManualChapterInputErrorCode.missingTid,
  };
}
