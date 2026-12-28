# ContentBox Modular CMS - Container Edition

ContentBox is a professional open source (Apache 2 License) **modular** content engine for websites, blogs, wikis and applications with a built in RESTful API. These images run **ContentBox 7 on BoxLang**, in two flavors: the BoxLang **MiniServer** (small, the default) and **CommandBox** (for teams that already run CommandBox servers).

> **Tip:** ContentBox is powered by the ColdBox HMVC Framework and Hibernate ORM.

More about ContentBox: https://www.ortussolutions.com/products/contentbox

## What changed in ContentBox 7

* **BoxLang only.** The Lucee and Adobe images are gone.
* **No web installer.** Set up the first administrator with environment variables.
* **SQLite by default**, in the `/data` volume. MySQL, PostgreSQL, SQL Server and Oracle through `DB_DRIVER` and `DB_CONNECTIONSTRING`.
* **The database builds and updates itself** on start (`CONTENTBOX_AUTO_MIGRATE`, on by default in this image).
* The H2 and HSQLDB express database and the `INSTALL`, `EXPRESS`, `BE` and `REMOVE_CBADMIN` variables are removed.

## Images and tags

| | MiniServer (default) | CommandBox |
|---|---|---|
| Built from | [`ortussolutions/boxlang:miniserver`](https://hub.docker.com/r/ortussolutions/boxlang) | [`ortussolutions/commandbox:jdk21`](https://hub.docker.com/r/ortussolutions/commandbox) running the `boxlang` engine |
| Latest stable | `:latest` | `:commandbox-latest` |
| A version | `:7.0.0` | `:7.0.0-commandbox` |
| Development | `:snapshot` | `:commandbox-snapshot` |
| Dockerfile | `Dockerfile` | `Dockerfile.commandbox` |
| Extra settings | `PORT`, `MAX_MEMORY`, `DEBUG`, `BOXLANG_MODULES` ... of the MiniServer image | the [CommandBox image](https://hub.docker.com/r/ortussolutions/commandbox) settings: `PORT`, `BOX_SERVER_*` overrides, `cfconfig_*` ... |

`:latest` and `:commandbox-latest` move only for stable releases (`x.y.z`), never for a prerelease. `:snapshot` and `:commandbox-snapshot` are built from the ContentBox `development` branch, use them to try what is coming, not in production. In production, pin a version tag such as `:7.0.0`.

Both run the same ContentBox with the same settings below. The CommandBox image pins BoxLang 1.20.1, which is the version the release is tested on, and installs its modules into the image so a start never downloads anything.

## Quick start

```bash
docker run -d --name contentbox -p 8080:8080 \
  -e CONTENTBOX_ADMIN_USERNAME=admin \
  -e CONTENTBOX_ADMIN_EMAIL=admin@example.com \
  -e CONTENTBOX_ADMIN_PASSWORD='Change-Me-123' \
  -v contentbox-data:/data \
  ortussolutions/contentbox
```

The first start builds the database and takes about a minute. Then open http://localhost:8080 and the admin at http://localhost:8080/cbadmin.

The administrator password needs 8 or more characters with a digit, an uppercase letter, a lowercase letter and a special character. The administrator is only created on the first start, the variables are ignored afterwards.

## Settings

| Variable | Default | |
|---|---|---|
| `CONTENTBOX_ADMIN_USERNAME`, `_EMAIL`, `_PASSWORD` | | The first administrator. Required to set up a new database. |
| `CONTENTBOX_SITE_NAME`, `_TAGLINE`, `_DESCRIPTION`, `_KEYWORDS`, `_DOMAIN` | | Optional site details for the first start |
| `CONTENTBOX_MAIL_SERVER`, `_USERNAME`, `_PASSWORD`, `_SMTP`, `_TLS`, `_SSL` | | Optional mail settings for the first start |
| `DB_DRIVER` | `sqlite` | `sqlite`, `mysql`, `postgresql`, `mssql` or `oracle` |
| `DB_CONNECTIONSTRING` | | The JDBC url. Not needed for SQLite: the database is `/data/contentbox.sqlite`. |
| `DB_USER`, `DB_PASSWORD` | | The database credentials |
| `ORM_DIALECT` | from `DB_DRIVER` | The Hibernate dialect |
| `CONTENTBOX_AUTO_MIGRATE` | `true` | Build and update the database on start |
| `COLDBOX_REINITPASSWORD` | random | The framework reinit password. Set it to be able to reinit. |
| `PORT` and the others of the base image | `8080` | See the table above |

Anything starting with `CONTENTBOX_` that is not listed above overrides a ContentBox setting, see the [settings documentation](https://contentbox.ortusbooks.com).

## Databases

```yaml
environment:
  DB_DRIVER: postgresql
  DB_CONNECTIONSTRING: jdbc:postgresql://db:5432/contentbox
  DB_USER: contentbox
  DB_PASSWORD: contentbox
```

See [`examples/postgresql`](examples/postgresql/docker-compose.yml) for a complete compose file. A PostgreSQL database that ContentBox builds has every name in lowercase, keep it that way for the life of the database.

> **Oracle is not release ready yet.** The schema builds, but sign in fails while we finish the Oracle compatibility work. Use another database for now.

## Volumes

* `/data` - the SQLite database
* `/app/modules_app/contentbox-custom` - your themes, widgets, modules and media

## Building the image

```bash
# MiniServer
docker build --build-arg CONTENTBOX_VERSION=7.0.0 -t contentbox .
# CommandBox
docker build -f Dockerfile.commandbox --build-arg CONTENTBOX_VERSION=7.0.0 -t contentbox:commandbox .
# The snapshot of the development branch
docker build --build-arg CONTENTBOX_VERSION=7.0.0-snapshot -t contentbox:snapshot .
```

The build downloads `contentbox-app-{version}.zip` from `https://downloads.ortussolutions.com/ortussolutions/contentbox/{version}/` and checks its `.sha512`. A snapshot lives in its own `{version}-snapshot` folder, so a release is never overwritten. To build from another file, pass `--build-arg CONTENTBOX_APP_URL=https://.../contentbox-app-7.0.0.zip`, with its `.sha512` next to it. The moving names `contentbox-app-latest.zip` and `contentbox-app-snapshot.zip` at the root of that folder work too, but they change with every release, so pin a version for repeatable builds. The BoxLang modules come from [`resources/modules.txt`](resources/modules.txt) and the datasource from [`resources/boxlang.json`](resources/boxlang.json), keep them the same as the ones in the ContentBox `build` folder. The CommandBox image also takes `--build-arg BOXLANG_ENGINE=boxlang@1.20.1` and its `server.json` template is [`resources/server.json`](resources/server.json).

## Testing

`tests/smoke.js` is a Playwright test shared with the ContentBox CLI: home page, sign in, dashboard, authors, screenshots and a video.

```bash
docker run -d -p 8080:8080 -e CONTENTBOX_ADMIN_USERNAME=admin -e CONTENTBOX_ADMIN_EMAIL=a@example.com -e CONTENTBOX_ADMIN_PASSWORD='Change-Me-123' ortussolutions/contentbox
npm install playwright && BASE=http://127.0.0.1:8080 OUT=./out CB_USER=admin CB_PASS='Change-Me-123' node tests/smoke.js
```

## Support

Questions and bugs: https://www.ortussolutions.com/products/contentbox and https://github.com/Ortus-Solutions/docker-contentbox/issues
