# check=error=true

# Runs the test script of an image in the image with no network: each tool prints its version once.
# TEST_SCRIPT names the script: tools.sh for devtools, and <image>.sh for each other image. The
# CI sets DEVTOOLS to the image that it built, and on main to the digest that it pushed. The default
# is scratch, not an image: scratch has no shell, so the build fails when DEVTOOLS is not set, and
# Renovate does not pin the image under test. The build check InvalidDefaultArgInFrom refuses an
# ARG of FROM with no default.
ARG DEVTOOLS=scratch
FROM ${DEVTOOLS}
ARG TEST_SCRIPT=tools.sh
RUN --network=none --mount=type=bind,target=/test bash "/test/$TEST_SCRIPT"
