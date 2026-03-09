#!/usr/bin/env bash
set -euo pipefail

node_modules_dir="${1:-/app/node_modules}"
target_os="${2:-linux}"
target_arch="${3:-amd64}"
target_variant="${4:-}"
install_gpu="${5:-}"

pnpm_dir="${node_modules_dir}/.pnpm"
link_dir="${pnpm_dir}/node_modules/@node-llama-cpp"

if [[ ! -d "${pnpm_dir}" ]]; then
  exit 0
fi

is_truthy() {
  case "${1,,}" in
    1|true|yes|on)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

keep_packages=()
case "${target_os}/${target_arch}" in
  linux/amd64)
    keep_packages=(linux-x64)
    if is_truthy "${install_gpu}"; then
      keep_packages+=(linux-x64-cuda linux-x64-cuda-ext linux-x64-vulkan)
    fi
    ;;
  linux/arm64)
    keep_packages=(linux-arm64)
    ;;
  linux/arm)
    case "${target_variant}" in
      ""|v7)
        keep_packages=(linux-armv7l)
        ;;
      *)
        keep_packages=(linux-armv7l)
        ;;
    esac
    ;;
  *)
    exit 0
    ;;
esac

should_keep() {
  local package_name="$1"
  local candidate
  for candidate in "${keep_packages[@]}"; do
    if [[ "${candidate}" == "${package_name}" ]]; then
      return 0
    fi
  done
  return 1
}

# node-llama-cpp ships optional packages for multiple targets, including GPU
# variants that are not needed in the default CPU-focused image.
for package_dir in "${pnpm_dir}"/@node-llama-cpp+*@*; do
  if [[ ! -e "${package_dir}" ]]; then
    continue
  fi

  package_name="$(basename "${package_dir}")"
  package_name="${package_name#@node-llama-cpp+}"
  package_name="${package_name%@*}"

  if ! should_keep "${package_name}"; then
    rm -rf "${package_dir}"
  fi
done

if [[ -d "${link_dir}" ]]; then
  for package_link in "${link_dir}"/*; do
    if [[ ! -e "${package_link}" && ! -L "${package_link}" ]]; then
      continue
    fi

    package_name="$(basename "${package_link}")"
    if ! should_keep "${package_name}"; then
      rm -f "${package_link}"
    fi
  done

  find "${link_dir}" -xtype l -delete
fi
