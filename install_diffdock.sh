#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZIP_PATH="$ROOT_DIR/DiffDock-main.zip"
SRC_DIR="$ROOT_DIR/DiffDock-main"
VENV_DIR="$ROOT_DIR/.venv-diffdock"
PREPARE_ONLY=0
CHECK_ONLY=0
WHEELHOUSE=""
PIP_PROXY=""
PIP_INDEX_URL=""
PIP_EXTRA_INDEX_URL=""

usage() {
  cat <<USAGE
用法:
  ./install_diffdock.sh [--venv PATH] [--prepare-only] [--wheelhouse PATH] [--check]
                        [--proxy URL] [--index-url URL] [--extra-index-url URL]

参数:
  --venv PATH            指定虚拟环境目录 (默认: .venv-diffdock)
  --prepare-only         仅解压源码并创建虚拟环境，不安装 Python 依赖
  --wheelhouse PATH      使用离线 wheel 目录安装依赖（等价于 pip --no-index --find-links）
  --check                仅检查运行环境配置完整性
  --proxy URL            通过代理访问 Python 包源（等价 pip --proxy）
  --index-url URL        指定主 Python 包源（等价 pip --index-url）
  --extra-index-url URL  指定额外包源（等价 pip --extra-index-url）
USAGE
}

create_runtime_env_file() {
  local env_file="$ROOT_DIR/diffdock.env"
  cat > "$env_file" <<ENVVARS
export DIFFDOCK_HOME="$SRC_DIR"
export DIFFDOCK_VENV="$VENV_DIR"
export PYTHONPATH="$SRC_DIR${PYTHONPATH:+:$PYTHONPATH}"
ENVVARS
  echo "已生成运行环境文件: $env_file"
  echo "使用方式: source $env_file && source $VENV_DIR/bin/activate"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --venv)
      VENV_DIR="$2"
      shift 2
      ;;
    --prepare-only)
      PREPARE_ONLY=1
      shift
      ;;
    --wheelhouse)
      WHEELHOUSE="$2"
      shift 2
      ;;
    --check)
      CHECK_ONLY=1
      shift
      ;;
    --proxy)
      PIP_PROXY="$2"
      shift 2
      ;;
    --index-url)
      PIP_INDEX_URL="$2"
      shift 2
      ;;
    --extra-index-url)
      PIP_EXTRA_INDEX_URL="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "未知参数: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ "$CHECK_ONLY" -eq 1 ]]; then
  python3 "$ROOT_DIR/verify_diffdock_env.py"
  exit 0
fi

if [[ ! -f "$ZIP_PATH" ]]; then
  echo "未找到 $ZIP_PATH" >&2
  exit 1
fi

if [[ ! -d "$SRC_DIR" ]]; then
  unzip -q "$ZIP_PATH" -d "$ROOT_DIR"
fi

python3 -m venv "$VENV_DIR"
# shellcheck disable=SC1090
source "$VENV_DIR/bin/activate"
create_runtime_env_file

if [[ "$PREPARE_ONLY" -eq 1 ]]; then
  echo "已完成准备：源码目录 $SRC_DIR，虚拟环境 $VENV_DIR"
  echo "当前为 --prepare-only 模式，未安装依赖。"
  exit 0
fi

PIP_ARGS=()
[[ -n "$PIP_PROXY" ]] && PIP_ARGS+=(--proxy "$PIP_PROXY")
[[ -n "$PIP_INDEX_URL" ]] && PIP_ARGS+=(--index-url "$PIP_INDEX_URL")
[[ -n "$PIP_EXTRA_INDEX_URL" ]] && PIP_ARGS+=(--extra-index-url "$PIP_EXTRA_INDEX_URL")

python -m pip install "${PIP_ARGS[@]}" --upgrade pip

if [[ -n "$WHEELHOUSE" ]]; then
  if [[ ! -d "$WHEELHOUSE" ]]; then
    echo "离线 wheel 目录不存在: $WHEELHOUSE" >&2
    exit 1
  fi
  python -m pip install "${PIP_ARGS[@]}" --no-index --find-links "$WHEELHOUSE" -r "$SRC_DIR/requirements.txt"
else
  python -m pip install "${PIP_ARGS[@]}" -r "$SRC_DIR/requirements.txt"
fi

echo "DiffDock 依赖安装完成。"
echo "激活命令: source $ROOT_DIR/diffdock.env && source $VENV_DIR/bin/activate"
