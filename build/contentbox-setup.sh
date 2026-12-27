#!/bin/bash
# Build time (MiniServer image): install the ContentBox app and the BoxLang modules it needs.
set -e

RES=${BUILD_DIR}/contentbox/resources

${BUILD_DIR}/contentbox/contentbox-install-app.sh

# BoxLang modules and the datasource configuration
echo ">INFO: Installing the BoxLang modules"
mkdir -p "${BOXLANG_HOME}/config"
while read -r module; do
	case "${module}" in ""|\#*) continue ;; esac
	install-bx-module "${module}"
done < "${RES}/modules.txt"
cp "${RES}/boxlang.json" "${BOXLANG_HOME}/config/boxlang.json"

echo "==> The BoxLang modules are installed"
