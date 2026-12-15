## [2.0.0](https://github.com/nfdi4health/dsClusterAnalysisClient/compare/1.0.1...2.0.0) (2026-12-15)

### ⚠ BREAKING CHANGES

* the package is renamed from dsClusterAnalysisClient to dsClusterClient: library(dsClusterClient) replaces library(dsClusterAnalysisClient). The function names (ds.kmeans, ds.hclust, ds.nbclust, ...) are unchanged. The servers need the server-side package under its new name, dsCluster 2.0.0. Also changed since 1.0.1: ds.nbclust no longer returns Best.partition, the cluster number of every individual (the indices, their critical values and the proposed numbers of clusters are still returned); ds.varSelLcm checks its input and stops with a clear error when the clusters of the studies can't be matched; the pinned versions of dsBaseClient and dsBase are gone. The 1.x versions get no further fixes.

### Features

* rename the package to dsClusterClient ([e16decd](https://github.com/nfdi4health/dsClusterAnalysisClient/commit/e16decdf2d6076e9281b5e32e7fd76de3218bb1d))

### Bug Fixes

* dependencies, own input checks and DSLite tests for a green check ([128012a](https://github.com/nfdi4health/dsClusterAnalysisClient/commit/128012aa3207dd15ca85b372a6ee4d3b8f1184a0))
* name the server package in the Remotes line ([3997d9a](https://github.com/nfdi4health/dsClusterAnalysisClient/commit/3997d9ad4e3ae0f9db960f309b1e81013ee210ce))
