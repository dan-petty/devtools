# Design

## Context

See the proposal's Why. The matrix of the image jobs takes one more image as one more entry.

## Goals / Non-Goals

Goals: a JDK with the newest security release; a project can use a different JDK.

Non-Goals:

- No Maven and no Gradle. The wrapper of a project (`mvnw`, `gradlew`) gets the version that the project pins.
- No Android SDK.

## Decisions

1. **The JDK comes from apt.** The rule of the README is to use apt where sid is current. The changelog of
   Debian and the history of docker-library/official-images give these dates for 2026:

   | Release | sid | Docker official image `eclipse-temurin` |
   | --- | --- | --- |
   | 25.0.2 | 22 January | 5 February |
   | 25.0.3 | 24 April | 30 April |
   | 25.0.4 | 22 July | 21 August |
   | 25.0.4.1 | 19 August | 25 September |
   | 25.0.5 | 22 October | 29 October |
   | 25.0.5.0.3 | 29 October | no release |
   | 25.0.5.1 | 18 November | 20 November |

   - The Grype scan reads the packages of Debian, so it finds each open CVE of this JDK with no new step.
   - Cost: between two releases, sid has a pre-release, and no file pins the version.
   - Rejected: `COPY --from=eclipse-temurin`. Each release came later, and no scan of the CI reads that JDK.
   - Rejected: Temurin with mise. Renovate cannot update a version with four parts, such as 25.0.5.1.
2. **The image sets no `JAVA_HOME`.** `gradlew` and `mvnw` read `JAVA_HOME` before `PATH`, so the variable
   would hide a JDK that a project installs with mise and finds with the shims of mise.
3. **The certificate store has a layer of its own.** The store is different in each build. In the layer of the
   JDK, it would make each consumer download the JDK again for each release.
4. **The JDK has no graphics libraries (`-headless`).** A project that needs them installs `openjdk-25-jdk`.
