# image-java Specification

## Purpose

The image devtools/java: the base image with the JDK of the current LTS version from Debian sid, for the dev
container and the CI jobs of a Java or Kotlin project.

## Requirements

### Requirement: A Java project builds with the JDK of the image

The package `ghcr.io/dan-petty/devtools/java` SHALL hold the tools of `devtools/base` and the JDK of the
current LTS version from Debian sid, with the certificate store of the JDK. It SHALL hold no Maven and no
Gradle.

#### Scenario: The JDK compiles and runs a class with no network

- **WHEN** `test/tools.Dockerfile` runs `test/java.sh` in the image with no network, and the script runs
  `javac`, `jar` and `java` for one class, as root and as `vscode`
- **THEN** each command exits 0

#### Scenario: The certificate store is not empty

- **WHEN** `test/java.sh` counts the certificates that `keytool -list -cacerts` prints
- **THEN** the count is more than 0

### Requirement: A project can use a different JDK

The image SHALL set no `JAVA_HOME`.

#### Scenario: The variable is not set

- **WHEN** `test/java.sh` reads `JAVA_HOME` in the image
- **THEN** the variable has no value
