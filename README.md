# dsClusterClient

Client-side package for cluster analysis in DataSHIELD.

<!-- badges: start -->
[![R-CMD-check](https://github.com/nfdi4health/dsClusterAnalysisClient/actions/workflows/r-cmd-check.yml/badge.svg)](https://github.com/nfdi4health/dsClusterAnalysisClient/actions/workflows/r-cmd-check.yml)
[![codecov](https://codecov.io/gh/nfdi4health/dsClusterAnalysisClient/graph/badge.svg)](https://codecov.io/gh/nfdi4health/dsClusterAnalysisClient)
<!-- badges: end -->

> **Renamed with release 2.0.0:** the package was called `dsClusterAnalysisClient` until then (its server-side package `dsClusterAnalysis`, now `dsCluster`). The function names are unchanged. Release 2.0.0 is a breaking release: the 1.x versions are no longer maintained. The repositories keep their former names until they are renamed, so the links and the install line below still use them.

## About DataSHIELD

DataSHIELD is a software package for non-disclosive federated data analysis using a client - server function architecture. For further information, visit https://www.datashield.org. The most comprehensive packages - dsBaseClient and dsBase - can be found at https://github.com/datashield/dsBaseClient and https://github.com/datashield/dsBase, respectively.
The dsClusterClient package together with the dsCluster package (https://github.com/nfdi4health/dsClusterAnalysis) provides additional functionality for DataSHIELD.

## What the package offers

| Function | What it does | Result |
|---|---|---|
| `ds.dist` | distance matrix of a data set | on the servers (`dist.newobj`) |
| `ds.hclust` | hierarchical clustering of a distance matrix | on the servers (`hclust.newobj`) |
| `ds.cutree` | cuts a tree into clusters | on the servers (`cutree.newobj`) |
| `ds.kmeans` | k-means clustering | on the servers (`kmeans.newobj`) |
| `ds.clusterPlot` | dendrogram of a tree, without labels | a plot per study |
| `ds.nbclust` | indices for the number of clusters and the number each index proposes | returned per study |
| `ds.varSelLcm` | model-based clustering of numeric and categorical variables, in one study or across studies with matched cluster numbers | on the servers (`ClusterFinal`), plus a summary per cluster |

All functions except `ds.varSelLcm` with several studies work study by study: each study is clustered on its own.

## Installation

```r
install.packages("remotes")
remotes::install_github("nfdi4health/dsClusterAnalysisClient")
```

The server-side package [dsCluster](https://github.com/nfdi4health/dsClusterAnalysis) has to be installed on every DataSHIELD server (Opal or Armadillo) of the analysis, by its administrator.

## Example

After logging in to the servers with `DSI::datashield.login()`, with the data assigned to `D`:

```r
library(dsClusterClient)

# hierarchical clustering
ds.dist(df.name = "D", method = "euclidean", newobj = "diss")
ds.hclust(diss = "diss", method = "ward.D2", newobj = "tree")
ds.clusterPlot(tree = "tree", k = 3)
ds.cutree(tree = "tree", k = 3, newobj = "clusters")

# k-means clustering
ds.kmeans(df.name = "D", clusters = 3, newobj = "clusters_kmeans")

# model-based clustering of numeric and categorical variables across the studies
ds.varSelLcm(df = "D", num.clust = 2)
```

The functions can be tried without a server with [DSLite](https://github.com/datashield/DSLite); the package's tests (`tests/testthat/setup.R`) show how.

## Help and feedback

Questions, problems and ideas are welcome as [issues](https://github.com/nfdi4health/dsClusterAnalysisClient/issues).

## Acknowledgements

I am thankful for the help and support of the DataSHIELD Developer Team.

## Contact

Florian.Schwarz@dife.de
