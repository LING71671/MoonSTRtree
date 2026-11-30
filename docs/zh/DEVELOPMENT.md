# 开发指南

[English](../en/DEVELOPMENT.md) | [中文](DEVELOPMENT.md)

## 构建检查

从仓库根目录运行 `just verify`。没有 just 时逐项执行：

```powershell
moon info
moon fmt
moon check
moon test --target wasm
moon test --target wasm-gc
moon test --target js
```

`moon info` 更新生成接口；迁移类型或新增方法后应检查接口差异，不能手改 `.mbti`。`moon fmt` 统一格式。此次重构保留根包名称，但改变类型归属与内部导入路径。

## Windows Native

Windows Native 需要兼容 MSVC 的编译器和 Windows SDK，不能以 MinGW 替代。进入具有 C++ 头文件和库路径的 Visual Studio 开发者 PowerShell，再执行 `moon test --target native`。

本机较新的 Visual Studio 工具集缺少 include 目录；验证在进程内使用既有 BuildTools 14.44 头文件与库。未更改系统环境或安装 SDK。若提示缺少 `vcruntime.h`，先检查实际选中的工具集，详情见[验证记录](VALIDATION.md)。

## 按职责修改

| 修改内容 | 位置 |
| --- | --- |
| 公开适配 | `src/api/` |
| 几何与谓词 | `src/core/geometry/` |
| STR 排序与整数算术 | `src/core/packing/` |
| 存储、遍历、近邻、连接 | `src/core/index/` 对应文件 |
| 围栏、多边形、轨迹 | `src/extensions/` 对应包 |
| 公开兼容性回归 | `tests/api/` |

依赖向下，根文件只转导出公开名称。保留 `///|` 分块。修复问题时添加旧实现会失败的测试；数值运算覆盖极大/极小尺度、空输入与闭合边界。公开回归从根包导入，包内白盒测试检查存储不变量。十万条固定数据与多种容量的结果会与完整线性扫描比较；测试通过只证明已测情况。

## 演示与诊断

```powershell
cd playground
pnpm install
pnpm dev
pnpm test
pnpm build
```

`pnpm engine` 编译仅支持 JS 的 `src/bridge/browser` 包，把导出与编译器信息复制到忽略的 `src/.generated`。开发和构建命令都会运行这一步。`pnpm test` 通过 Bun 执行真实适配器集成测试；浏览器操作验证使用 Playwright。界面、Worker、数据生成、参考几何和竞品适配器分别组织在 `playground/src`。配置选择后自动重建；有效种子输入等待 300 毫秒再应用，无效输入不替换当前数据。查询变化立即清除旧结果，Worker 请求合并等待 60 毫秒，操作停止 350 毫秒后自动测量；仍可手动重新构建和重新测量。

`moon run cmd/main` 输出诊断样例，不收集计时。浏览器比较使用真实 MoonBit 编译代码及真实竞品，同一有种子的输入、预热、重复测量与完整结果验证。声称性能优势前，应导出原始测量与环境信息。

## 网站语言

完整网站文案分别位于 `playground/src/i18n/en.ts` 和 `zh.ts`，中文词典通过 TypeScript 类型约束与英文结构一致。`LocaleProvider` 负责默认中文、本地保存、文档语言/标题/描述及数字格式。查询和实测状态独立于语言，切换不会重建实验。实现名称与导出 JSON 字段保持稳定，界面查询方式和状态会翻译。英文自托管 Barlow Condensed 与 Manrope，中文自托管 Noto Sans SC。

## 文档维护

中英文分别成文件并互链。`README.md` 是模块入口，`PRODUCT.md` 保存产品事实；架构说明依赖与所有权，API 说明行为，验证记录保存实测证据，路线图仅列未来工作。不要把目标延迟、载荷估算或计划能力当作测量结论。

## 编译器要求

使用 MoonBit 1.0 RC1 或更高版本（`moonc >= 1.0.0-rc1`），检查前执行 `moon version --all`。网页构建脚本拒绝 1.0 之前的编译器及早于 RC1 的 1.0 预发布版。根目录可放置被 Git 忽略的 `.moon-toolchain.json`，内容为 `{ "home": "<独立 SDK 根目录>" }`，也可设置 MOON_HOME，均须指向兼容 1.0 的 SDK；CI 使用 PATH 中安装的 SDK。实测导出保留编译器版本和源代码 SHA-256。

2026-11-30 迁移使用 moonc `v1.0.0-rc1+3c0520448 (2026-11-26)`，moon 和 moonrun `0.1.20261126 (ccd306a)`，安装或更新按[官方说明](https://www.moonbitlang.com/download/)操作。[1.0 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)明确当前发布的是 RC1。核心支持 Wasm、Wasm GC、JS 和 Native，`src/bridge/browser` 仅支持 JS。CI 检查各核心后端的检查、发布构建、测试及 CLI 示例，并执行网页／geo 桥接测试和生产构建；Wasm 任务额外检查格式及生成接口。

0.2.4 移除了 JS 结果收集对旧 `Array` 内部布局的依赖。两套桥接在 JS 边界使用 `FixedArray`，显式转换为独立持有的 MoonBit／宿主数组。网页输入转换计入构建耗时，结果转换计入查询耗时。历史 Benchmark 保留原有编译器与桥接元数据；固定的 geo 0.1.3 及网页锁定依赖无需升级即可兼容。

使用 1.0 SDK 格式化。源码改用类型声明上方的 `#derive(...)`，两套 JS 桥接使用 `pkgtype(kind: "foreign_library")` 和 `#export_name`，替换 `link.js.exports`；修改包装函数时保持导出名称不变。库 0.3.0 提高编译器最低要求，仍使用 1.0 之前编译器的项目请保留 0.2.4。历史编译器和 Benchmark 记录保持原样。

## 扩展 Benchmark

以下命令在 `playground` 中执行。每轮使用新的输出文件名，测量器拒绝覆盖已有证据。

```powershell
pnpm benchmark:data
pnpm benchmark --profile=standard --output=.bench/reports/standard.ndjson
pnpm benchmark:publish --input=.bench/reports/standard.ndjson --output=public/benchmarks/standard.json
```

标准矩阵包含 10,944 个场景：十类合成分布、1,000／10,000／100,000 对象，加上全部有效机场和跑道记录；组合容量 4／16／64、种子 0／42／2026 和 38 种查询。诊断配置含 456 个短场景，exhaustive 增加规模、种子与容量。`--datasets=public`、`synthetic` 或逗号分隔的数据集编号可选择子集，选择条件明确写入报告。

独立构建适配器允许轮换构建顺序，单个实现失败不会阻断其他实现。预热构建一次后保存九次构建样本。标准查询预热 64 次，校准目标三毫秒批次，测量九批并轮换顺序；计时前后均与完整参考核对。错误、结果不一致和未支持场景保留在报告中。头记录包含编译器、核心与测量器 SHA-256、源码提交、Node/V8 和设备信息；尾记录确认完成，或明确记录中断。

发布器先核对原始中位数、唯一场景编号和完整声明矩阵，再生成精简 JSON、SHA-256 清单及完整 NDJSON 的 gzip 副本。查询分数使用四套实现均正确的共同场景并等权计算，构建按输入／容量／种子去重计数；错误和未支持记录仍计入覆盖分母。5% 耗时比区间便于分类，不表示统计显著性。网页接近该区域时加载静态报告并核对哈希，切换语言保留筛选。测量时应避开其他重负载，保留计时限制说明。

## GitHub Pages

Pages 工作流构建通过 CI 的确切 main 提交并发布 `playground/dist`，Vite 使用适配仓库路径的相对资源地址。将 Pages 发布源设为 GitHub Actions；部署需要 `github-pages` 环境和对应权限。网站构建不重新下载 Benchmark 输入，展示提交的实测快照。CI 不在共享运行器上重新生成性能分数。

## 优化前后对照

冻结优化前编译核心及其 `metadata.json`，保留对应源码提交。本次近邻对照的优化前源码为 `5f790d4`，优化后为 `db38b91`，均使用 moonc 0.10.14。两个检出目录分别执行 `pnpm engine`，再用 Bun 的 Node 目标将旧 JS 核心打包为独立 `.mjs`；不能用当前核心代替冻结基线。

在 `playground` 中执行，每轮换新输出文件名：

```powershell
pnpm benchmark:compare --profile=standard --groups=knn --target-batch-ms=3 --baseline=.bench/baselines/before/moon-engine.mjs --output=.bench/reports/nearest.ndjson
bun run benchmarks/runtime/summarize-comparison.ts --input=.bench/reports/nearest.ndjson --output=../docs/evidence/nearest-summary.json
```

对照命令默认十二毫秒批次，明确覆盖为三毫秒可复现本次协议。不计构建耗时；完整参考核对、轮换批次、旧产物／核心／测量器指纹及退步场景保留在原始报告。汇总工具重建全部声明的查询矩阵并保存 gzip 证据，专项对照与网页完整报告分别保留。

2026-10-15 待访问队列对照使用相同标准近邻命令：冻结旧提交 `d6f874b73dbd647f66f5da4dfb1867d08eadcf9a`，新提交 `2697fd319edec511325be8f1b6ac05bb90834874`，均由 moonc 0.10.14 编译。[汇总及原始产物链接](../evidence/nearest-frontier-2026-10-15.json)保留全部 2,592 场景。复测时分别构建所记提交并冻结核心，使用新的证据文件名。

打包半径查询对照冻结旧提交 `fcbb22233db4b433f7d5ba2b6be737892edb9543`，与 `b4c4b5ba8c1fc74303a7a8f6241a3c5d7d50a566` 比较。使用上面的核心对照命令，将参数改为 `--groups=circle --profile=standard --target-batch-ms=3`，指定冻结旧产物及新的输出文件名。2,592 场景沿用近邻对照的规模、容量、种子和固定公共输入，每份输入贡献九种半径／圆心组合。本协议测量自行返回结果数组的二维半径查询，不代表计数接口、构建耗时或新的网页总体排名。

## MoonBit geo 直接对照

`playground/benchmarks/moonbit/` 是独立模块，通过 `moon.work` 使用本仓库源码，并固定依赖 `totto2727/geo@0.1.3`。两者由同一编译器生成同一个 JavaScript release 产物，不给发布的核心库增加依赖。

在 `playground` 执行 `pnpm benchmark:data` 后运行；新机器先用 `moon update` 初始化注册表索引：

```powershell
pnpm test:geo
pnpm benchmark:geo --profile=standard --output=.bench/reports/geo-standard-new.ndjson
pnpm benchmark:geo:publish --input=.bench/reports/geo-standard-new.ndjson --output=../docs/evidence/geo-standard-new.json
```

每次使用新的输出文件名。标准矩阵在容量 16 下包含 4,640 场景：十种合成分布和两种极端分布，各覆盖三种规模、三个种子；两份固定公共输入各覆盖三个种子；另有空树和单对象。每份输入运行 40 种查询。查询预热 16 次，交替运行九批，校准目标为 5 毫秒；构建包含输入适配、一次预热和九次样本。这些设置与上面的四方协议不同。

geo 在 k=1 时使用专用 `query_nearest`，其他 k 使用原生 `nearest_neighbors`。计时前后均由独立参考核对完整有序近邻距离，其他查询核对完整编号集合。geo 的线段查询保留为未支持，不生成成对分数。原生 k<=0 及超过输入数量的 k 只作正确性测试，不计入速度分数。发布器检查完整矩阵，重新生成输入和查询参数，并保留全部原始记录。API 选择及适用范围见[桥接协议](../../playground/benchmarks/moonbit/README.zh.md)。CI 执行桥接正确性测试，不进行性能测量。

## 分发

在根目录执行，`moon.mod` 版本与两种语言的更新日志须一致：

```powershell
moon package --list
moon publish --dry-run
moon publish
```

`.moonignore` 排除浏览器应用、跑分证据和仓库配置；核心包、测试、CLI 示例、README、架构／API 文档与 Apache-2.0 许可继续保留。发布前检查实际 ZIP，并对解压源码测试。无有效凭证时使用 `moon login`，凭证不得进入仓库；发布后用全新消费项目安装该版本，验证成功后再公布。tag 与 GitHub release 对应检查过的确切提交，并说明源码兼容性变化。
