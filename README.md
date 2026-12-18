# WT-Offline 全载具与全外观显示及右键获取 / Show All Vehicles & Unlocks (Right-Click Obtain)

- Mod ID: `jiabailisan.show-all-vehicles`
- Version: `1.4.0`
- Author: `Jiabailisan`
- Target: `WT-Offline` (`format: 1`, `api_version: "0.1-experimental"`, `2.61.0.*` / `2.63.0.*`)
- License: [AGPL-3.0](LICENSE)
- 源码与下载: <https://github.com/Jiabailisan/wto-show-all-vehicles>

## 功能特性 / Features
1. **隐藏/绝版载具全部显示与右键获取**：移除 `config/shop.blk` 隐藏标记并补齐 6 台未入树可玩载具（自动排除 `__wto_ai` 副本），科技树右键未拥有载具点击 **「获取此载具」**（`Obtain Vehicle`）即可入库；服务端自动保持隐藏/活动车不进入 AI 出战池。
2. **六大外观与成就全部以「未拥有」显示并支持右键或按钮一键获取**：
   - **皮肤/涂装**：载具外观涂装选择器 & 个人资料「涂装」页 — 右键或点击 **「获取此涂装」**
   - **贴花**：载具外观贴花面板 & 个人资料「贴花」页 — 右键或点击 **「获取此贴花」**
   - **饰品（含舰旗）**：载具外观 3D 饰品面板 — 右键 **「获取此饰品 / 获取此舰旗」**
   - **称号**：个人资料「选择称号」列表 — 右键或点击 **「获取此称号」**
   - **头像（含头像框）**：个人资料头像/头像框选择页 — 右键或点击 **「获取此头像 / 获取此头像框」**
   - **勋章**：个人资料「勋章」页 — 右键或点击 **「获取此勋章」**
3. **按需写入存档**：展示不等于拥有。获取会写入本地档案，卸载不会撤销。原版购买入口仍在。部分贴花/市场涂装需通过启动器导入在线版 `cache/content`，否则可能显示占位图。
4. **一键王牌**：左键升满当前成员组空军、陆军、海军、步兵技能，并将已训练载具设为王牌。仅对主动启用的组，在档案刷新时补齐新训练载具的资质。右键停止维持，不回退已有技能或资质。按账号和成员组独立记录。

## 1.4.0 操作说明

| 按钮 | 当前成员组 | 操作 |
| --- | --- | --- |
| 一键王牌 | 无使用记录 | 左键升级并开启维持，右键不产生记录 |
| 一键王牌 维持ON | 已使用，持续授予王牌 | 右键停止维持 |
| 一键王牌 维持OFF | 已使用，保留已有资质 | 左键重新开启 |

- 已有维持记录的组直接显示 ON；旧版停止维持后未保留历史，无法与从未使用区分，按无记录显示。不会用技能等级推断。
- 获取载具或收藏品期间，同一目标的重复点击会被忽略，直到档案刷新完成。请求与刷新各有 15 秒超时，超时或保存异常请先检查档案。
- 获取涂装只入库，不自动装备。头像框和舰旗使用独立名称。

## 1.4.0 更新

- 2.63.0.19 补齐七项仅拥有时显示的载具：
  - `us_himag`
  - `ussr_aero_nkl_26`
  - `ussr_aero_nkl_26_42`
  - `su_22m4_iriaf`
  - `uk_battleship_king_georg_v`
  - `r_38_belgium`
  - `sw_aero_mr_vp`
- 保留六台补入载具及十国核打击分组（59 个子项）。不批量加入测试、教程、无人机连杀副本或步兵武器。
- 适配新版个人资料、外观与涂装。保留 2.61 旧分支；三个新增 ReactiveGUI 补丁仅适用新版，旧版可能报告这三项跳过。
- 按类别、键结构、载具来源、价格目录及解锁类型校验，兼容舰旗 award 和六个旧名称。非卖品目录不完整；格式正确的未知非卖品键仍可能通过。

## 安装方法 / Installation
1. 解压 `wto-show-all-vehicles-1.4.0.zip` 得到 `wto-show-all-vehicles/` 文件夹。
2. 放入 WT-Offline 启动器模组目录（`mods/wto-show-all-vehicles/mod.jsonc`）。
3. 在启动器「模组」页刷新并勾选本模组，启动游戏即可。
4. 升级时先关闭游戏和本地服务器，备份旧模组并移出 mods，再解压新版。不要解压到游戏根目录。

存档备份与恢复请使用 WT-Offline 启动器。右键停止自动王牌只会停止后续授予，不会撤销已有资质。

## 回归检查

源码仓库运行 `node --test tests/*.test.mjs`。设置 `WTO_SOURCE`（已安装依赖的 WT-Offline 源码根目录）、`WTO_STOCK`（游戏下 `wtoffline/stock`）启用集成测试。另设 `WTO_TEST_OUTPUT` 为可写测试目录用于暂存合成脚本，配合 `WTO_SQ`（Quirrel sq）检查脚本语法。设置 `WTO_PYTHON` 为已安装 WT-Offline 工具依赖的 Python 解释器，可对最终合成脚本执行 `compilestring` 字节码检查（原生 UI 接口使用占位绑定，不执行游戏代码）。请使用绝对路径。未设置时相应检查跳过。

更新后测试会报告剩余隐藏条件及操作路径、失配的 GUI 补丁。人工复核后再更新。测试仅在内存叠加原始包，不启动游戏。

---

## 许可 / License

本项目以 **AGPL-3.0**（GNU Affero General Public License v3.0）发布，完整条款见 [LICENSE](LICENSE)。
分发修改版本或通过网络提供服务时，请同样以 AGPL-3.0 开源对应源码。
本项目未内置第三方代码：服务端仅使用 Node 内置模块（`node:fs`、`node:path`）。

This project is released under the **AGPL-3.0**; see [LICENSE](LICENSE) for the full text.
If you distribute a modified version or offer it as a network service, you must release the
corresponding source under the same license. The mod bundles no third-party code: its server
script only uses Node built-ins (`node:fs`, `node:path`).
