#!/usr/bin/env bash
# Tests the image devtools/java: the JDK compiles and runs a class, for root and for the user of a dev
# container. test/tools.Dockerfile runs this script in the image as root, with no network.
set -euo pipefail

# shellcheck source=test/lib.sh
. "$(dirname "$0")/lib.sh"

check_bytecode

# A login bash sets PATH again.
run bash -lc 'java -version'

# gradlew and mvnw read JAVA_HOME before PATH, so it would hide the JDK that a project installs with mise.
run test -z "${JAVA_HOME:-}"

# The build makes the certificate store in a step of its own. With an empty store, each HTTPS request of
# Gradle and Maven fails.
echo "+ count the certificates of the JDK"
certificates=$(keytool -list -cacerts -storepass changeit 2> /dev/null | grep -c trustedCertEntry || true)
run test "$certificates" -gt 0

# Compiles, packs and runs a class. $1 is the function that runs each command: `run` for root, and
# `as_user` for the user vscode.
check_project() {
  "$1" mkdir -p project/classes
  cat > /tmp/Main.java <<'EOF'
public class Main {
  public static void main(String[] args) {
    assert "é".length() == 1 : "javac did not read the source as UTF-8";
    System.out.println("Java " + Runtime.version().feature());
  }
}
EOF
  "$1" javac -Werror -Xlint:all -d project/classes /tmp/Main.java
  "$1" jar --create --file project/main.jar --main-class Main -C project/classes .
  "$1" java -enableassertions -jar project/main.jar
}
(cd /root && check_project run)
(cd /home/vscode && check_project as_user)
