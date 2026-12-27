#!/bin/bash
# Build time: install the ContentBox app and the BoxLang modules it needs.
set -e

RES=${BUILD_DIR}/contentbox/resources

# Where the app zip comes from
if [[ -z "${CONTENTBOX_APP_URL}" ]]; then
	if [[ -z "${CONTENTBOX_VERSION}" ]]; then
		echo "ERROR: set the CONTENTBOX_VERSION (or the CONTENTBOX_APP_URL) build argument" >&2
		exit 1
	fi
	CONTENTBOX_APP_URL="https://downloads.ortussolutions.com/ortussolutions/contentbox/${CONTENTBOX_VERSION}/contentbox-app-${CONTENTBOX_VERSION}.zip"
fi

echo ">INFO: Downloading ${CONTENTBOX_APP_URL}"
curl -fsSL --retry 3 -o /tmp/contentbox-app.zip "${CONTENTBOX_APP_URL}"

# Verify it when the release publishes a checksum next to it
if curl -fsSL --retry 3 -o /tmp/contentbox-app.zip.sha512 "${CONTENTBOX_APP_URL}.sha512" 2>/dev/null; then
	echo "$(tr -d '[:space:]' < /tmp/contentbox-app.zip.sha512)  /tmp/contentbox-app.zip" | sha512sum -c -
else
	echo ">WARN: no .sha512 published for this site zip, it was not verified"
fi

# Replace the placeholder app of the base image with ContentBox
echo ">INFO: Installing ContentBox in ${APP_DIR}"
rm -rf "${APP_DIR:?}"/* "${APP_DIR}"/.[!.]* 2>/dev/null || true
unzip -q /tmp/contentbox-app.zip -d "${APP_DIR}"
mkdir -p "${APP_DIR}/modules_app" /data

# BoxLang modules and the datasource configuration
echo ">INFO: Installing the BoxLang modules"
mkdir -p "${BOXLANG_HOME}/config"
while read -r module; do
	case "${module}" in ""|\#*) continue ;; esac
	install-bx-module "${module}"
done < "${RES}/modules.txt"
cp "${RES}/boxlang.json" "${BOXLANG_HOME}/config/boxlang.json"

# Image version file for debugging
echo "${TAGS} - ${IMAGE_VERSION} at $(date '+%Y-%m-%d %H:%M:%S')" > "${APP_DIR}/.image-version"

rm -rf /tmp/contentbox-app.zip /tmp/contentbox-app.zip.sha512
echo "==> ContentBox and the BoxLang modules are installed"
