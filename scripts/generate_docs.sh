#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "::group::Building Widoco"
START_TIME=$SECONDS
mvn -f Widoco/pom.xml package -DskipTests
ELAPSED=$((SECONDS - START_TIME))
echo "::endgroup::"
echo "✓ Building Widoco completed in ${ELAPSED}s"

WID_JAR=$(ls Widoco/JAR/widoco*.jar | head -n 1)
if [ -z "$WID_JAR" ]; then
  echo "Widoco jar not found in Widoco/JAR" >&2
  exit 1
fi

echo "Using Widoco jar: $WID_JAR"

echo "::group::Generating FDR documentation"
START_TIME=$SECONDS
java -jar "$WID_JAR" \
  -rewriteAll \
  -ontFile fdr.ttl \
  -outFolder site/fdr \
  -excludeProvenance \
  -webVowl \
  -getOntologyMetadata \
  -licensius \
  -noPlaceHolderText \
  -uniteSections
ELAPSED=$((SECONDS - START_TIME))
echo "::endgroup::"
echo "✓ Generating FDR documentation completed in ${ELAPSED}s"

echo "::group::Generating FDR vocabularies documentation"
START_TIME=$SECONDS
java -jar "$WID_JAR" \
  -rewriteAll \
  -ontFile fdr-vocab.ttl \
  -outFolder site/vocab \
  -excludeProvenance \
  -webVowl \
  -getOntologyMetadata \
  -licensius \
  -noPlaceHolderText \
  -uniteSections
ELAPSED=$((SECONDS - START_TIME))
echo "::endgroup::"
echo "✓ Generating FDR vocabularies documentation completed in ${ELAPSED}s"

echo "::group::Copying Turtle files"
cp fdr.ttl fdr-vocab.ttl fdr-shapes.ttl site/
echo "::endgroup::"

echo "Done. Site available in ./site"
