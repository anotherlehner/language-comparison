val scala3Version = "3.7.4"

lazy val root = project
  .in(file("."))
  .settings(
    name := "adventure-scala",
    version := "0.1.0-SNAPSHOT",

    scalaVersion := scala3Version,

    libraryDependencies ++= Seq(
      "com.lihaoyi" %% "upickle" % "4.4.1",
      "org.scalameta" %% "munit" % "1.0.0" % Test
    )
  )
