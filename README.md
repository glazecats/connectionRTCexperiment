# AlphaRTC 实验目录说明

这个目录不是 AlphaRTC 原始源码仓库本体，而是基于 AlphaRTC 做带宽控制、单机/双机传输、VMAF 评估和参数对比实验的工作目录。

这里面既有：

- 原始输入视频和转换后的测试素材
- AlphaRTC 运行配置
- 本地 / 双机实验输出
- 日志
- 对齐与 VMAF 结果
- 为了批量实验写的脚本

如果只是想快速看结果，优先看：

- `results/`
- `outputs/`
- `tools/`
- `configs/`

## 1. 顶层文件

### `BandwidthEstimator.py`
自定义带宽估计器。

当前版本的作用是：

- 从环境变量 `BANDWIDTH_ESTIMATOR_BPS` 读取目标带宽
- 每次 AlphaRTC 请求估计带宽时，返回一个固定值
- 把调用过程写进日志，方便排查

也就是说，这个文件决定了实验里的“300k / 1M / 10M”目标带宽。

### `EXPERIMENT_NOTES.md`
早期实验过程中的简短笔记，内容比较旧，适合作为辅助参考，不适合作为最终说明文档。

### `README.md`
当前这份说明文档。

## 2. 关键目录

### `configs/`
实验配置文件目录。每个子目录对应一类实验。

主要子目录如下：

#### `configs/baseline/`
早期本地基线实验配置。

- 主要对应最初的单机 static / dynamic 测试
- 其中 `baseline` 里的 `300k dynamic` 是一组较早结果
- 后面为了统一口径，`300k / 1M / 10M` 的本机 dynmaic 版本又在 `local_rerun_*` 里重跑过
- 注意本机 static 版本没有重跑

#### `configs/local_rerun_300k/`
本地单机 `300k dynamic` 重跑配置。

用途：

- 和 `local_rerun_1m`、`local_rerun_10m` 保持同一流程
- 用来做本地 dynamic 三档公平比较

注意：

- `local_rerun_*` **只重跑了 dynamic**
- 没有对应的本地 static 重跑版本

文件：

- `sender_dynamic.json`
- `receiver_dynamic.json`

#### `configs/local_rerun_1m/`
本地单机 `1M dynamic` 重跑配置。

#### `configs/local_rerun_10m/`
本地单机 `10M dynamic` 重跑配置。

#### `configs/dual_machine_300k/`
双机 `300k` 配置。

包含：

- `sender_static.json`
- `sender_dynamic.json`
- `receiver_static.json`
- `receiver_dynamic.json`

#### `configs/dual_machine_1m/`
双机 `1M` 配置。

#### `configs/dual_machine_10m/`
双机 `10M` 配置。

#### `configs/pyinfer_1m/`
旧版本本地 `1M` 实验配置，包含了你要用的本机 static `1M`

这是较早一轮本地实验留下来的配置，对应目录 `outputs/pyinfer_1m/`、`logs/pyinfer_1m/`、`results/vmaf/pyinfer_1m/`。

#### `configs/pyinfer_fix/`
旧版本本地 `10M` 实验配置，包含了你要用的本机 static `10M`

对应目录：

- `outputs/pyinfer_fix/`
- `logs/pyinfer_fix/`
- `results/vmaf/pyinfer_fix/`

#### `configs/10m/`
更早的一组“名义上 10M”的本地 static / dynamic 配置。

这组实验**不推荐再引用**，原因是：

- 它不是 `pyinfer-fix` 版本
- 当时带宽设置没有正确传进 AlphaRTC
- 因此虽然目录名叫 `10m`，但实验并不能视为真正有效的 `10M` 实验

现在如果需要看有效的本地 `10M` 结果，应优先看：

- `configs/local_rerun_10m/`
- `outputs/local_rerun_10m/`
- `logs/local_rerun_10m/`
- `results/alignment/local_rerun/summary_table.csv`

#### `configs/debug/`
排查网络、Radmin、Ubuntu 双机、发送端 / 接收端问题时用的调试配置。

不是最终实验结果的主要来源，但排错时很有用。

### `inputs/`
输入素材目录。

#### `inputs/audio/`
- `silent.wav`

静音音频输入，用来满足 AlphaRTC 配置里对音频输入的要求。

#### `inputs/sources/`
原始下载视频。

当前主要有两条：

- 足球视频：动态内容
- 新闻视频：相对静态内容

在后面的全因子实验里：

- 足球用于 `dynamic`
- 新闻用于 `static`

#### `inputs/yuv/`
转换好的裸 YUV 输入。

- `dynamic.yuv`
- `static.yuv`

早期很多实验就是基于这两个文件跑的。

### `outputs/`
AlphaRTC 接收端实际保存出来的音视频结果。

注意：

- 这里很多视频文件扩展名叫 `.yuv`
- **但文件内容实际是 `YUV4MPEG2`，也就是 Y4M**

这点很重要，因为后续做 VMAF 时必须按 Y4M 读取，不能直接按裸 `yuv420p` 读取。

主要子目录如下：

#### `outputs/baseline/`
早期本地基线实验输出。

#### `outputs/local_rerun_300k/`
本地重跑 `300k dynamic` 输出。

常见文件：

- `received/out_dynamic.yuv`
- `received/out_dynamic.wav`
- `preview/out_dynamic_preview.mp4`

#### `outputs/local_rerun_1m/`
本地重跑 `1M dynamic` 输出。

#### `outputs/local_rerun_10m/`
本地重跑 `10M dynamic` 输出。

#### `outputs/dual_machine_300k/`
双机 `300k` 输出。

#### `outputs/dual_machine_1m/`
双机 `1M` 输出。

#### `outputs/dual_machine_10m/`
双机 `10M` 输出。

#### `outputs/pyinfer_1m/`
旧版本地 `1M` 输出。

#### `outputs/pyinfer_fix/`
旧版 fixed build `10M` 本地输出。

#### `outputs/factor_experiments/`
分辨率 / 清晰度 / 帧率全因子实验输出目录。

每个子目录代表一组实验，例如：

- `football_dynamic_r1080p_cnormal_f30`
- `news_static_r480p_cblur_light_f20`

目录内部一般有：

- `received/out.yuv`
- `received/out.wav`
- `preview/out_preview.mp4`

### `logs/`
AlphaRTC 运行日志。

每组实验通常会有：

- sender 日志
- receiver 日志
- 带宽估计器 probe 日志

常见作用：

- 看是否真的建立连接
- 看 BWE 是否被设置成 300k / 1M / 10M
- 看接收端最终统计到的码率、分辨率、freeze、harmonic fps

主要子目录：

- `logs/baseline/`
- `logs/local_rerun_300k/`
- `logs/local_rerun_1m/`
- `logs/local_rerun_10m/`
- `logs/dual_machine_300k/`
- `logs/dual_machine_1m/`
- `logs/dual_machine_10m/`
- `logs/pyinfer_1m/`
- `logs/pyinfer_fix/`
- `logs/factor_experiments/`

#### `logs/factor_experiments/`
全因子实验日志目录。

每一组实验一个子目录，例如：

- `football_dynamic_r720p_cblur_strong_f10`

目录内常见文件：

- `sender.log`
- `receiver.log`
- `bandwidth_estimator_probe.log`

### `results/`
分析结果目录。这里是最终论文/报告最值得看的部分。

主要分三类：

#### `results/alignment/`
帧对齐搜索结果。

作用：

- 枚举多个 `offset`
- 在短窗口上计算 VMAF
- 找出最佳帧偏移

注意：

- 这里的 `frame_align_*.csv` 是“短窗口搜索结果”
- 不是整段最终 VMAF

#### `results/vmaf/`
最终 VMAF 结果。

命名通常类似：

- `vmaf_1m_dynamic_aligned_offset3.json`
- `vmaf_football_dynamic_r1080p_cnormal_f30_aligned_offset1.json`

含义：

- 先用 `frame_align_*.csv` 找最佳 offset
- 再用该 offset 对整段视频计算最终 VMAF

##### `results/vmaf/` 子目录说明

###### `results/vmaf/10m/`
这是较早一组“名义上 10M”的本地结果。

注意：

- 这一组不是 `pyinfer-fix`
- 带宽设置没有正确传入
- 因此应视为**错误实验**

不建议引用。

###### `results/vmaf/all_rates/`
这是双机 `1M` 和 `10M` 的主结果目录。

主要包含：

- `1m_static`
- `1m_dynamic`
- `10m_static`
- `10m_dynamic`

###### `results/vmaf/dual_machine/`
这是双机 `300k` 的主结果目录。

主要包含：

- `300k_static`
- `300k_dynamic`

###### `results/vmaf/baseline/`
这是本地 `300k` 的结果目录。

内部应这样理解：

- `aligned_y4m/`
  - 正确按 `Y4M` 读取
  - 并且做了帧对齐
  - 这是本地 `300k` 最推荐引用的一组

- `correct_y4m/`
  - 正确按 `Y4M` 读取
  - 但没有做帧对齐
  - 可作为辅助参考

- `incorrect_raw_read/`
  - 错误地把输出文件当成裸 `yuv420p` 读取
  - 这组结果已经废弃
  - 不应再引用

###### `results/vmaf/dual_recheck/`
这不是新实验，而是**双机结果复核目录**。

用途：

- 重新按正确 `Y4M` 口径复算双机结果
- 验证 `dual_machine/` 和 `all_rates/` 的结果是否算错

结论上，它更像一个“校验目录”，不是主结果目录。

###### `results/vmaf/factor_experiments/`
这是分辨率 / 清晰度 / 帧率矩阵实验目录。

对应的就是后面批量生成的：

- 足球 dynamic
- 新闻 static

多组组合实验。

###### `results/vmaf/local_rerun/`
这是本地 `dynamic` 统一口径重跑后的主结果目录。

包含：

- `300k dynamic`
- `1M dynamic`
- `10M dynamic`

当前如果要比较本地 dynamic 三档，优先看这里。

###### `results/vmaf/pyinfer_1m/`
这是较早一轮本地 `1M` 结果目录。

当前应这样理解：

- `static 1M`：**有用**
- `dynamic 1M`：旧结果，不作为当前主引用

也就是说，它主要保留作：

- 本地 `1M static` 的参考目录

###### `results/vmaf/pyinfer_fix/`
这是较早一轮 fixed build 本地结果目录。

当前应这样理解：

- `static 10M`：**有用**
- `dynamic 10M`：旧结果，不作为当前主引用

也就是说，它主要保留作：

- 本地 `10M static` 的参考目录

###### `results/vmaf/pyinfer_fix_noaudio/`
这是 no-audio 排查时留下的 debug 目录。

没有正式实验意义，不建议引用。

#### `results/factor_experiments/`
分辨率 / 清晰度 / 帧率全因子实验的总结果。

重点文件：

- `factorial_72_summary.csv`
- `summaries/*.json`

其中：

- `factorial_72_summary.csv` 是总表
- `summaries/*.json` 是单组实验摘要

### `tmp/`
中间文件目录。

主要放：

- 临时生成的 sender / receiver 配置
- ffmpeg 转换出来的临时输入
- 每组实验对应的 reference y4m

这个目录主要是脚本运行时使用的，不是最终成果目录。

### `tools/`
实验辅助脚本目录。

#### `tools/build_pyinfer_fixed_image.ps1`
从 `_src/AlphaRTC` 编译 patched 版本，并重新打包 `alphartc:pyinfer-fix` Docker 镜像。

这是 fixed build 相关实验的基础脚本。

#### `tools/run_local_factor_experiment.ps1`
单条本地参数实验运行脚本。

作用：

- 根据输入视频、起始时间、分辨率、帧率、清晰度生成一组实验输入
- 自动生成 sender / receiver 配置
- 自动运行 AlphaRTC
- 自动做对齐
- 自动计算 VMAF
- 自动输出预览和 summary json

这个脚本是后面全因子实验的核心。

#### `tools/run_factorial_72_experiments.ps1`
72 组全因子实验批处理脚本。

实验维度：

- 4 个分辨率：1080p / 720p / 480p / 240p
- 3 个清晰度：normal / blur_light / blur_strong
- 3 个帧率：30 / 20 / 10
- 2 个内容：football_dynamic / news_static

总计：

- `4 * 3 * 3 * 2 = 72` 组

特性：

- 支持断点续跑
- 已完成的 case 会从 `results/factor_experiments/summaries/*.json` 读取并跳过

#### `tools/run_peerconnection_wsl.ps1`
#### `tools/run_peerconnection_wsl.sh`
在 WSL 中运行本地编译二进制时使用的辅助脚本。

### `_src/`
AlphaRTC 原始源码与编译产物目录。

这是“上游工程”，主要在需要：

- 编译新版本
- 查看底层 WebRTC / AlphaRTC 代码
- 修改 peerconnection_serverless 相关逻辑

时才需要深入。

当前实验里最常用的是：

- `_src/AlphaRTC/target/bin/`
- `_src/AlphaRTC/target/lib/`
- `_src/AlphaRTC/modules/`

## 3. 目前推荐优先看的结果

### 本地 dynamic 三档重跑

目录：

- `outputs/local_rerun_300k/`
- `outputs/local_rerun_1m/`
- `outputs/local_rerun_10m/`

总表：

- `results/alignment/local_rerun/summary_table.csv`

说明：

- 这套 `local_rerun` 只覆盖了本地 `dynamic`
- 因此本地 dynamic 的推荐比较口径是：
  - `300k` -> `local_rerun_300k`
  - `1M` -> `local_rerun_1m`
  - `10M` -> `local_rerun_10m`

### 本地 static 历史结果

本地 `static` 没有做对应的 `rerun`，因此目前仍然使用历史三档结果：

- `300k static` -> `baseline`
- `1M static` -> `pyinfer_1m`
- `10M static` -> `pyinfer_fix`

也就是说：

- 本地 static 的有效参考目录仍然是：
  - `configs/baseline/`
  - `configs/pyinfer_1m/`
  - `configs/pyinfer_fix/`
  - 以及对应的 `outputs/`、`logs/`、`results/`

### 双机三档结果

总表：

- `results/alignment/all_rates/summary_table.csv`

相关输出目录：

- `outputs/dual_machine_300k/`
- `outputs/dual_machine_1m/`
- `outputs/dual_machine_10m/`

### 全因子实验

总表：

- `results/factor_experiments/factorial_72_summary.csv`

单组摘要：

- `results/factor_experiments/summaries/*.json`

## 4. 命名规则

### 目录命名

- `local_rerun_*`：本地重跑、统一口径后的结果
- `dual_machine_*`：双机结果
- `pyinfer_*`：早期旧实验
- `factor_experiments/*`：分辨率/清晰度/帧率对比实验

### 实验 case 命名

例如：

`football_dynamic_r1080p_cnormal_f30`

含义：

- `football_dynamic`：足球动态视频
- `r1080p`：分辨率 1080p
- `cnormal`：正常清晰度
- `f30`：30 fps

## 5. 重要注意事项

### 1. `.yuv` 不一定真的是裸 YUV
很多接收端输出文件虽然扩展名是 `.yuv`，但内容其实是：

- `YUV4MPEG2`

也就是 Y4M。

做 VMAF、转 MP4、统计帧数时一定要按真实格式读。

### 2. `frame_align_*.csv` 不是最终 VMAF
它只是：

- 固定窗口
- 搜索 offset
- 选最佳对齐偏移

真正的整段结果要看对应的：

- `vmaf_*_aligned_offset*.json`

### 3. 目标带宽不等于实际接收视频码率
例如实验里设置 `10M`，只表示：

- 带宽估计器向系统报告 `10 Mbps`

但接收端实际视频码率可能远低于这个值。

真正解释画质时应优先看：

- `MediaBitrateReceivedInKbps.S0`
- `VideoBitrateReceivedInBps`
- `BitrateReceivedInBps`

### 4. 高分辨率高动态内容会触发自适应降级
例如 1080p 足球视频在当前代码路径下，发送端可能主动降分辨率、降时间质量，因此：

- 输入分辨率
- 接收分辨率
- 最终 VMAF

不一定线性对应。

## 6. 一句话总结

如果只想知道这个目录里什么最重要：

- 看 `tools/` 知道怎么跑实验
- 看 `configs/` 知道实验参数怎么设
- 看 `outputs/` 知道实际收到了什么
- 看 `logs/` 知道 AlphaRTC 内部发生了什么
- 看 `results/` 拿最终对齐和 VMAF 数据

## 7. 已知结论

下面这些结论是基于当前目录中的实验结果整理出来的，后续如果重跑实验或修改 AlphaRTC 代码，结论可能需要更新。

### 7.1 本地 dynamic 三档重跑结论

本地 `dynamic` 在统一口径下重跑后的结果表明：

- `300k dynamic` 明显最差
- `1M dynamic` 明显好于 `300k`
- `10M dynamic` 明显好于 `1M`

也就是说，在本地 `dynamic` 重跑结果中，趋势是：

- `300k < 1M < 10M`

推荐引用文件：

- `results/alignment/local_rerun/summary_table.csv`

### 7.2 双机三档结果是有效的

双机实验的最终结果已经重新按正确口径复核过，当前可认为有效。

双机实验的关键结论包括：

- `static` 在同档带宽下一般优于 `dynamic`
- 带宽从 `300k -> 1M -> 10M` 提升后，画质整体明显改善
- `300k dynamic` 是当前双机实验里最差的一组

推荐引用文件：

- `results/alignment/all_rates/summary_table.csv`

### 7.3 输出文件很多虽然叫 `.yuv`，但内容实际是 `Y4M`

这是当前目录里最容易踩坑的一点。

结论：

- 很多接收端输出视频虽然扩展名叫 `.yuv`
- 但文件头实际是 `YUV4MPEG2`
- 因此这些文件在分析时必须按 `Y4M` 读取

如果错误地按裸 `yuv420p` 读取，会导致：

- 帧数判断错误
- 预览错误
- VMAF 计算错误

### 7.4 `frame_align_*.csv` 不是最终 VMAF

这些文件的作用只是：

- 在一个短窗口上搜索最佳 `offset`
- 选出最合适的帧偏移

最终应引用的是对应的：

- `vmaf_*_aligned_offset*.json`

因此：

- `frame_align_*.csv` 用来说明“怎么对齐”
- `vmaf_*.json` 用来说明“最终质量”

### 7.5 目标带宽不等于实际接收视频码率

当前实验中，即使把 `BandwidthEstimator.py` 设为 `10M`，也不代表接收端最终会拿到 `10 Mbps` 的视频流。

从已有实验看：

- `10M` 更多代表“带宽估计器给出的目标”
- sender 侧还能看到更高的控制层速率
- 但 receiver 侧真正统计到的视频媒体码率往往只有几百 kbps 到约 1 Mbps 左右

在当前这批实验里，一个非常常见的现象是：

- receiver 侧视频媒体码率大约只有 `0.7 Mbps`

也就是说：

- “配置里设成 10M” 和 “接收端真正收到约 0.7M 视频” 可以同时成立
- 后者更能直接解释为什么某些高分辨率 / 高动态内容的画质仍然很差

因此后续解释画质时，优先看：

- `MediaBitrateReceivedInKbps.S0`
- `VideoBitrateReceivedInBps`
- `BitrateReceivedInBps`

### 7.6 当前代码路径下，`10M` 没有真正被视频流“吃满”

从当前代码和日志来看：

- BWE 目标可以被设置成 `10M`
- 但 sender 侧实际估计发送速率大约在 `5 Mbps` 左右
- receiver 侧视频媒体码率通常更低

结合代码和日志，目前较可信的解释是：

- 应用层没有显式把视频最大码率配置到足够高
- WebRTC probing 默认存在大约 `5 Mbps` 的限制
- 高复杂度内容会触发质量自适应，主动降分辨率或降时间质量

### 7.7 1080p 足球动态内容会触发明显降级

在 `football_dynamic_r1080p_cnormal_f30` 这类实验里，sender 日志已经显示：

- 输入是 `1920x1080`
- 发送端会主动缩到更低分辨率

这说明当前实现下：

- `1080p30` 高动态足球对系统压力很大
- 即使目标带宽设成 `10M`，最终仍可能出现掉帧、降分辨率、较低实际视频码率

### 7.8 降帧率有帮助，但不是万能的

以 `football_dynamic_r1080p_cnormal_f30 / f20 / f10` 为例：

- 从 `30fps` 降到 `20fps`，改善有限
- 降到 `10fps` 后，单帧质量会明显上升，VMAF 可能提升很多

但要注意：

- `10fps` 的高 VMAF 不等于主观体验一定最好
- 它往往意味着“每帧更清楚，但整体更不流畅”

因此解释帧率实验时，不应只看 VMAF，还要同时看：

- `decoded_frames`
- `harmonic_fps`
- `freeze_per_min`

### 7.9 本地 static 和 dynamic 的推荐引用口径不同

当前目录中：

- `local_rerun_*` 只重跑了 `dynamic`
- 本地 `static` 没有对应的 rerun

因此目前推荐引用方式是：

本地 `dynamic`：

- `local_rerun_300k`
- `local_rerun_1m`
- `local_rerun_10m`

本地 `static`：

- `baseline`
- `pyinfer_1m`
- `pyinfer_fix`

其中：

- `pyinfer_fix` 对应本地 `10M static`

### 7.10 `configs/10m/` 不是有效的最终 10M 实验

这组实验虽然名字叫 `10m`，但它不是 `pyinfer-fix` 版本，带宽设置没有正确传进去，因此不应作为最终结论引用。

如果需要引用本地 `10M` 的有效结果，应优先使用：

- `local_rerun_10m`
- 或本地 static 的 `pyinfer_fix`

### 7.11 双机与单机比较结论

在相同目标带宽条件下，对单机与双机实验结果进行比较后可以发现，动态视频场景下双机传输的整体质量略低于单机传输。

以统一口径重跑后的本地 dynamic 结果和双机 dynamic 结果为例：

- `300k`：单机 `12.433`，双机 `10.474`
- `1M`：单机 `56.291`，双机 `52.544`
- `10M`：单机 `84.826`，双机 `79.010`

也就是说，在当前实验中，dynamic 三档带宽下都表现为：

- `single-machine > dual-machine`

这说明在动态内容传输中，双机链路相较于单机本地链路会带来额外的质量损失。

不过，这种差异并不意味着双机实验在所有指标上都更差。部分双机实验中，接收端统计到的分辨率、接收视频码率甚至 freeze 指标反而优于单机实验，但其最终 VMAF 仍略低。这表明双机链路带来的影响并不只体现在单一指标上，而是综合反映在时空质量、帧对齐和整体画质稳定性上。因此，从最终视频质量的角度看，当前实验可以认为双机 dynamic 场景整体略逊于单机 dynamic 场景。

对于 static 场景，则暂时不能简单得出“双机一定比单机差”的结论。由于本地 static 结果仍主要来自历史实验目录，而不是与 dynamic 相同口径的 rerun 结果，不同带宽档位下的单机与双机比较呈现出有高有低的情况。因此，static 场景目前更适合作为辅助参考，而不宜直接用于得出稳定的单机/双机优劣结论。
