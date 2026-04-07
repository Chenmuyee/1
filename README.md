# DiffDock 运行环境配置

## 快速配置

```bash
./install_diffdock.sh --prepare-only
./install_diffdock.sh --check
```

以上命令会完成并验证：

1. 解压 `DiffDock-main.zip` 到 `DiffDock-main/`；
2. 创建虚拟环境（默认 `.venv-diffdock`）；
3. 生成 `diffdock.env`（包含 `DIFFDOCK_HOME`、`DIFFDOCK_VENV`、`PYTHONPATH`）。

## 安装依赖

### 在线安装（可访问 GitHub/PyPI）

```bash
./install_diffdock.sh
```

### 在线安装（需要显式代理/镜像）

```bash
./install_diffdock.sh \
  --proxy http://<proxy-host>:<proxy-port> \
  --index-url https://pypi.org/simple \
  --extra-index-url https://download.pytorch.org/whl/cu117
```

### 离线安装（本地 wheel 仓库）

```bash
./install_diffdock.sh --wheelhouse /path/to/wheels
```

## 激活环境并运行

```bash
source diffdock.env
source .venv-diffdock/bin/activate
python -m inference --config DiffDock-main/default_inference_args.yaml --protein_ligand_csv DiffDock-main/data/protein_ligand_example.csv --out_dir results/user_predictions_small
```

## 常用参数

```bash
./install_diffdock.sh --venv /path/to/.venv-diffdock --prepare-only
./install_diffdock.sh --check
./install_diffdock.sh --proxy http://127.0.0.1:7890
```

## 403 限制怎么解决

如果遇到 `CONNECT tunnel failed, response 403`，按顺序处理：

1. **先确认代理可用**：`curl -I https://pypi.org/simple/pip/`；
2. **把代理传给安装脚本**：使用 `--proxy`；
3. **显式指定包源**：使用 `--index-url` 和 `--extra-index-url`；
4. **仍失败就离线安装**：在可联网机器准备 wheel 仓库后，用 `--wheelhouse` 安装。

当前环境访问 GitHub/PyPI 返回 403：
- 运行环境配置（`--prepare-only`）可成功；
- 在线依赖安装会失败；
- 可改用 `--wheelhouse` 进行离线安装。
