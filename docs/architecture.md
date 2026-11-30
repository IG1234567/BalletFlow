# Architecture

Stage 01 establishes a layered desktop application. Only the user-interface layer has code. The other layers are reserved as packages so later work has an obvious place to go.

## Layers

```text
welcome-view.fxml + app.css
        |
        v
WelcomeController
        |
        v
service          (no classes in Stage 01)
        |
        v
repository       (no classes in Stage 01)
        |
        v
MySQL 8 through JDBC   (not connected in Stage 01)
```

`model` holds the objects the other layers pass around. `validation` checks input before a service changes data. `exception` holds failures that are specific to BalletFlow. `config` holds settings such as a future database URL. `util` is only for a helper that more than one layer needs.

The dependency direction is downward. A controller may call a service. A service may call a repository. A repository does not call a controller, and a model class does not call JavaFX.

## Why the welcome screen is split into three files

| File | Responsibility |
| --- | --- |
| `welcome-view.fxml` | Which controls exist and how they are nested |
| `app.css` | Colors, fonts, and spacing |
| `WelcomeController` | Values that Java must supply when the view opens |

`BalletFlowApplication.start` loads the FXML file, puts the result in a `Scene`, and shows the `Stage`. The FXML file names `WelcomeController`. JavaFX constructs the controller, assigns the label with `fx:id="titleLabel"`, and calls `initialize`, which sets the title text to `BalletFlow`.

## JavaFX native libraries

JavaFX ships a different native jar for each operating system. The published OpenJFX POM selects that jar with the classifier `${javafx.platform}`, and it sets the property from an OS profile in `org.openjfx:javafx`. JavaFX 21.0.13 has a Windows x64 profile and no Windows ARM64 profile. Maven Central has no `win-aarch64` jar for that version. On an ARM64 JDK the classifier therefore stays the literal text `${javafx.platform}`, and the IDE reports the four platform jars as missing.

BalletFlow sets `javafx.platform` with its own OS profiles and depends on the classified jars directly. Linux x64 uses `linux`, Linux ARM64 uses `linux-aarch64`, Windows x64 and Windows ARM64 use `win`, and macOS uses `mac` or `mac-aarch64`. The `win` jar contains x64 libraries. A Windows on ARM64 machine must launch the application with a Java 21 x64 JDK. An ARM64 JVM cannot load those DLLs.

The profiles contain no absolute paths. A Linux continuous-integration build activates the Linux profile and does not download the Windows jars.

## Startup

`mvn javafx:run` starts `com.balletflow.BalletFlowApplication`. The JavaFX Maven plugin puts the JavaFX modules on the module path.

The project does not have a `module-info.java`. Application classes stay in the unnamed module. That keeps Stage 01 focused on packages, FXML, and the Maven layout. The separate `Launcher` class exists for an IDE that places JavaFX on the classpath and then refuses to start a main class that extends `Application`.

## Persistence decision

The course stack is JDBC and MySQL 8. Stage 02 adds the official MySQL Connector/J driver and opens a connection from `com.balletflow.config`. The settings come from environment variables. The password is not stored in Git.

The application database is `balletflow`. Its tables follow the final shape of the original assignment, which is documented in `docs/database-design.md`. The original SQL files are not executed. There is no Spring Boot, Hibernate, or JPA. Repositories and `PreparedStatement` queries for school records belong to a later stage. The welcome window still does not open a connection.

Create the database with the five scripts in `database/README.md`. The first script must run before `balletflow` exists. The seed scripts insert missing primary keys and do not update rows that are already stored.

## What is not in the running application

- No service is called when the window opens.
- No configuration file is read.
- No password or connection string is stored in the repository.
