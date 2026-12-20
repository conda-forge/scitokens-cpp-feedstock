#!/bin/bash
set -euxo pipefail

mkdir _build
pushd _build

# configure
cmake \
	${SRC_DIR} \
	${CMAKE_ARGS} \
	-DCMAKE_BUILD_TYPE:STRING=Release \
	-DSCITOKENS_BUILD_UNITTESTS:BOOL=TRUE \
	-DSCITOKENS_EXTERNAL_GTEST:BOOL=TRUE \
;

# build
cmake --build . --verbose --parallel ${CPU_COUNT}

# test
if [[ "${CONDA_BUILD_CROSS_COMPILATION:-}" != "1" || "${CROSSCOMPILING_EMULATOR:-}" != "" ]]; then
	# These compare demo.scitokens.org's live JWKS with a copy in the tests,
	# which went stale when the server added an ML-DSA key; see also
	# https://github.com/scitokens/scitokens-cpp/issues/200
	GTEST_FILTER='-KeycacheTest.RefreshTest:KeycacheTest.LoadJwksTriggersRefreshWhenStale' \
		ctest --output-on-failure --no-tests=error --parallel ${CPU_COUNT}
fi

# install
cmake --build . --verbose --parallel ${CPU_COUNT} --target install
