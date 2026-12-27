#!/bin/bash
# Build time, shared by both images: download, verify and unpack the ContentBox app into ${APP_DIR}.
set -e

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

# The checksum is required: a release publishes a .sha512 next to every archive, and so does a CONTENTBOX_APP_URL
curl -fsSL --retry 3 -o /tmp/contentbox-app.zip.sha512 "${CONTENTBOX_APP_URL}.sha512" \
	|| { echo "ERROR: could not download ${CONTENTBOX_APP_URL}.sha512, refusing to install an unverified archive" >&2; exit 1; }
echo "$(tr -d '[:space:]' < /tmp/contentbox-app.zip.sha512)  /tmp/contentbox-app.zip" | sha512sum -c -

# Replace the placeholder app of the base image with ContentBox
echo ">INFO: Installing ContentBox in ${APP_DIR}"
rm -rf "${APP_DIR:?}"/* "${APP_DIR}"/.[!.]* 2>/dev/null || true
unzip -q /tmp/contentbox-app.zip -d "${APP_DIR}"
mkdir -p "${APP_DIR}/modules_app" /data
# The default SQLite database lives here: let a non-root runtime user (the USER setting of the base images) write to it
chmod 0777 /data

# Image version file for debugging
echo "${TAGS} - ${IMAGE_VERSION} at $(date '+%Y-%m-%d %H:%M:%S')" > "${APP_DIR}/.image-version"

rm -rf /tmp/contentbox-app.zip /tmp/contentbox-app.zip.sha512
echo "==> ContentBox is installed in ${APP_DIR}"
