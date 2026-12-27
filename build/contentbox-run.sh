#!/bin/bash
# Run time, shared by both images: pick the database, then start the server with the run script of the base image
# (the BoxLang MiniServer, or CommandBox running BoxLang).
#
# Settings (environment variables):
#   DB_DRIVER                the database: sqlite (default), mysql, postgresql, mssql or oracle
#   DB_CONNECTIONSTRING      the JDBC url. Not set with sqlite: the database is /data/contentbox.sqlite
#   DB_USER, DB_PASSWORD     the credentials, not used by sqlite
#   ORM_DIALECT              the Hibernate dialect, derived from DB_DRIVER when it is not set
#   CONTENTBOX_AUTO_MIGRATE  true (default) builds and updates the database on start
#   CONTENTBOX_ADMIN_USERNAME, CONTENTBOX_ADMIN_EMAIL, CONTENTBOX_ADMIN_PASSWORD
#                            the first administrator, needed to set up a new database
#   COLDBOX_REINITPASSWORD   the framework reinit password
#   plus the settings of the base image: PORT, MAX_MEMORY and DEBUG (MiniServer), BOX_SERVER_* (CommandBox) ...
set -e

cd "${APP_DIR}"

export DB_DRIVER="${DB_DRIVER:-sqlite}"
DEFAULT_DB=false

case "${DB_DRIVER,,}" in
	sqlite)
		if [[ -z "${DB_CONNECTIONSTRING}" ]]; then
			DEFAULT_DB=true
			mkdir -p /data
			DB_FILE=/data/contentbox.sqlite
			export DB_CONNECTIONSTRING="jdbc:sqlite:${DB_FILE}"
		fi
		: "${ORM_DIALECT:=org.hibernate.community.dialect.SQLiteDialect}"
		;;
	mysql)      : "${ORM_DIALECT:=org.hibernate.dialect.MySQLDialect}" ;;
	postgresql) : "${ORM_DIALECT:=org.hibernate.dialect.PostgreSQLDialect}" ;;
	mssql)      : "${ORM_DIALECT:=org.hibernate.dialect.SQLServerDialect}" ;;
	oracle)     : "${ORM_DIALECT:=org.hibernate.dialect.OracleDialect}" ;;
	*)
		echo "ERROR: DB_DRIVER must be sqlite, mysql, postgresql, mssql or oracle, not '${DB_DRIVER}'" >&2
		exit 1
		;;
esac
export ORM_DIALECT

if [[ "${DB_DRIVER,,}" != "sqlite" && -z "${DB_CONNECTIONSTRING}" ]]; then
	echo "ERROR: set DB_CONNECTIONSTRING, for example jdbc:postgresql://db:5432/contentbox" >&2
	exit 1
fi

# Build and update the database on start
export CONTENTBOX_AUTO_MIGRATE="${CONTENTBOX_AUTO_MIGRATE:-true}"

# A new default database needs its administrator: there is no first run page to ask for it
if [[ "${DEFAULT_DB}" == "true" && ! -f "${DB_FILE}" ]]; then
	if [[ -z "${CONTENTBOX_ADMIN_USERNAME}" || -z "${CONTENTBOX_ADMIN_EMAIL}" || -z "${CONTENTBOX_ADMIN_PASSWORD}" ]]; then
		echo "ERROR: first start. Set CONTENTBOX_ADMIN_USERNAME, CONTENTBOX_ADMIN_EMAIL and CONTENTBOX_ADMIN_PASSWORD, all three, to create the administrator." >&2
		exit 1
	fi
fi

echo ">INFO: ContentBox on ${DB_DRIVER}, auto migrate ${CONTENTBOX_AUTO_MIGRATE}"
exec "${BUILD_DIR}/run.sh"
