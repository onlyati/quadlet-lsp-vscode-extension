#!/usr/bin/env bash
set -euo pipefail

# ------------------------------------------------------------------------------
# Configuration
# ------------------------------------------------------------------------------
target_version="0.9.0"
target_architectures=("darwin-amd64" "darwin-arm64" "linux-amd64" "linux-arm64" "windows-amd64" "windows-arm64")
target_url="https://github.com/onlyati/quadlet-lsp/releases/download/v${target_version}"

# SHA256 of the release archives for target_version. Update together with it,
# the values are listed in quadlet-lsp_<version>_checksums.txt of the release.
declare -A target_checksums=(
  ["darwin-amd64"]="fefb1e59eff8566eeda30cce7c6daf1527a943b1e3d5bb29eb53dd846346563e"
  ["darwin-arm64"]="fdffb89cfa1af69f7fb2eb0d143f705eef0524885039e3759bf4c3f358fd5515"
  ["linux-amd64"]="deefd4b987811c24215d6f632ca869e2d47e8fb1052a242ea075d3f9470db4ba"
  ["linux-arm64"]="19e7b236d22e45990c1acdb516d4d9c6a00f051f1374920e4edbf240f9e0f627"
  ["windows-amd64"]="bf10e1663c39a955ea6d31253556e43989f98a9bed5f2373dcee002183efff59"
  ["windows-arm64"]="c7dc4fd8cc8f012b49e906c24f56c793c679dc3954c669bbbaf0572c1b39ee89"
)

# ------------------------------------------------------------------------------
# Checking prerequisite tools
# ------------------------------------------------------------------------------
required_tools=("wget" "tar" "unzip" "sha256sum")
for tool in "${required_tools[@]}"; do
  if ! command -v "$tool" &> /dev/null; then
    echo "Error: $tool is not installed. Please install it and try again."
    exit 1
  fi
done

# ------------------------------------------------------------------------------
# Downloading and extracting the files fore each architecture
# ------------------------------------------------------------------------------
for arch in "${target_architectures[@]}"; do
  # If the directory does not exist, we create it
  if [ ! -d "./bin/${arch}" ]; then
    mkdir "./bin/${arch}"
  fi

  # We use a sub-shell to change the directory context for each architecture
  (
    cd "./bin/${arch}" || {
      # We handle the case where changing directory fails to prevent issues.
      echo "Failed to change directory to ./bin/${arch}"
      exit 1
    }

    # We wipe any pre-existing artifacts in the folder
    rm -f ./*

    # We handle the different archive formats based on the architecture
    case "${arch}" in
    windows-*)
      file_extension=".zip"
    ;;
    *)
      file_extension=".tar.gz"
    ;;
    esac

    target_file="quadlet-lsp-${target_version}-${arch}${file_extension}"

    # Download the appropriate file
    wget "${target_url}/${target_file}" || exit 1

    # Verify the archive before anything is extracted
    echo "${target_checksums[${arch}]}  ${target_file}" | sha256sum -c - || exit 1

    # Extract the downloaded file based on the file extension
    case "${file_extension}" in
    ".zip")
      unzip "${target_file}" || exit 1
    ;;
    ".tar.gz")
      tar -xzf "${target_file}" || exit 1
    ;;
    esac

    # We remove the downloaded archive
    rm -f "${target_file}"
  )
done
