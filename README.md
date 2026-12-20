# WT-Offline 全载具与全外观显示及右键获取 / Show All Vehicles & Unlocks (Right-Click Obtain)

- Mod ID: `jiabailisan.show-all-vehicles`
- Version: `1.4.2`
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

## 缺失收藏在原位置显示（本地预览）

- 直接使用个人资料、载具外观、收藏集列表和展示柜类型选择器，不增加独立菜单或窗口。背景列表中，锁定的有效背景先点获取，再点选用。
- 以 2.63.0.24 的 14 份索引、20,176 条目录记录为基准。普通涂装与市场券有交叉，目录数量并非独立物品数。载具归属未知的涂装留在原涂装树的占位分组。
- 贴花索引含 1,589 个原版条目、2,519 个额外缓存 ID 和 5 个仅语言表中保留的 ID。保留已有分类；空分类按 ID 推断，无法推断的放在特殊／其他。名称优先用本地语言，缺译时用补充译名或分词后的标识。
- 运行时读取部署包的下载贴花和涂装索引。重新导入缓存后须让启动器重新部署并重启游戏，并非扫描尚未导入的下载目录。
- 涂装按载具与资源标识合并。当前样本的 1,960 个下载键里，1,325 个与普通涂装重合（1,324 + 1），另有 635 个独立键。两张 F11F 蓝天使变体分别保留。仅按明确的券号、商品资源或已知映射去重，不按名称猜测。
- 原生可用条目优先；有下载资源但缺少原生可操作定义时，显示“缓存·仅展示”。已知但没有对应资源或原生条目时显示“占位”。这些行不会写入可选装备数组。
- 在载具外观的贴花搜索栏输入“占位”（繁体“佔位”），也可直接搜 `ussr_tank_emblem_02`。关闭“已获得”。只在本地缺失时出现，图标悬停显示名称与 ID。
- 本地缺少定义时，用标记、ID 或锁图显示，不授予、装备或计入已拥有。仅缺图片时不补造资源。关闭“仅已拥有”并清除搜索条件后检查。两个来源都未记录的 ID 不会凭空生成。
- 缺失本地缓存时的行为：若未导入 `cache/content`（`dldata/downloadable_decals.blk`、`dldata/downloadable_skins.blk` 不存在或为空），模组均使用 `tryLoad` 安全降级，不会报错或崩溃；`config/decals.blk` 与 `config/skins.blk` 中的原生条目（含隐藏载具）仍可正常显示与获取；未缓存条目以只读“占位”显示，不会被注入可选列表或写入存档。部分缓存时仅把真正带有纹理子块（或 `lod0`）的皮肤注册为可选。

## 1.4.0 操作说明

| 按钮 | 当前成员组 | 操作 |
| --- | --- | --- |
| 一键王牌 | 无使用记录 | 左键升级并开启维持，右键不产生记录 |
| 一键王牌 维持ON | 已使用，持续授予王牌 | 右键停止维持 |
| 一键王牌 维持OFF | 已使用，保留已有资质 | 左键重新开启 |

- 已有维持记录的组直接显示 ON；旧版停止维持后未保留历史，无法与从未使用区分，按无记录显示。不会用技能等级推断。
- 获取载具或收藏品期间，同一目标的重复点击会被忽略，直到档案刷新完成。请求与刷新各有 15 秒超时，超时或保存异常请先检查档案。
- 获取涂装只入库，不自动装备。头像框和舰旗使用独立名称。

## 1.4.2 更新

- 修复已获取的隐藏/区域/仅缓存贴花（如 `dmm_summer_greetings_decal`）在外观界面已解锁但点击无法贴上的问题：移除 `decorators-show-all` 中多余的 `decal-add` 与 `decal-edit` `!this.isAllowed(decoratorName)` 静默拦截，恢复原版 `set_decal_in_slot` / `enter_decal_mode` 行为（`2.63.0.24` 与 `2.61.0.58` 两个分支同步修复，清理对应 4 个旧补丁文件）。

## 1.4.1 更新

- 修复本地已缓存皮肤（`dldata/downloadable_skins.blk` 中不在 `config/skins.blk` 的 635 条记录）仅显示占位无法选中的问题：通过 `decoratortypeutils.nut`、`skins.nut`、`skinscache.nut` 与 `adddecortocache.nut`（`native-skin-decorator-cached` / `isCachedSkin`）将含实际纹理子块的缓存皮肤完整接入可选、可获取与原生装饰缓存查询（消除 `Decorators Manager: ... was not found in the cache` 刷屏，保留 `*_tomoe` 等区域变体）。
- 修复未解锁仅缓存皮肤点击预览静默失效的问题：`native-skin-option-cached/replace-skins.nut` 将 `isDownloadable` 改为 `false`，使预览直接走 `apply_skin_preview` 而非误调 `showResource(leaf, "skin", ...)`。
- 修复点击“获得”后 `ProfileUpdated` 缺少 `transactionType` 引发的 Squirrel 异常与 `script_net_assert`：统一收口到 `showallvehicles.nut`，显式导入 `%globalScripts/charActionConsts.nut` 的 `EATT_UPDATE_ENTITLEMENTS` 并广播 `{ taskId = -1, action = "cln_upd_entitlements_full", transactionType = EATT_UPDATE_ENTITLEMENTS }`，移除 13 处重复调用。
- 修复皮肤与贴花名称：支持读取 `config/skins_localization.blk`（覆盖 10,385 条常规涂装）、`dldata` 内嵌 `name` 以及 `_tomoe`/`_dmm` 基础键回退；`missingLabel()`/`matchesMissing()` 按 `decal`/`attachable`/`flag`/`damage` 区分查询。
- 修复贴花分类规则：保留原生 `config/decals.blk` 分类不变，移除自造 `wto_*` 分组，修复 `sw_*`（瑞典）与 `wt_*`/`1_*` 误判，补齐 `winter_movie` 与 `winter_concert_2026` 等译名；额外 `special|other|` 条目大幅收敛。
- 补齐 5 个仅存在于 `lang/unlocks_achievements.csv` 的官方称号（`title_explorer`、`title_brother_of_the_brush`、`title_chameleon`、`title_footballer`、`title_vk_quiz_expert`）写入 `config/unlocks.blk.patch.jsonc`（总计 130 个），并补齐 8 个原有无译名称号的译名。
- 修复 `crew-ace-button` 在 `2.61.0.*` 的导入匹配失败、刷新阶段超时定时器重置与 `onDestroy()` 清理；防护 `native-identity-appearance` / `profile-background-picker` 在 2.61 上半截生效；恢复头像/头像框选择页原版券与进度追踪底部按钮并保留右键获取；清理死代码/未使用导入与遗留空目录 `catalog-menu/`；补齐 `2.63.0.11` 与 `2.61.0.37`–`.58` 残留的 `shop.blk` 隐藏标记。
- 服务端 `ace_crew` 跳过无变化重复写入，减少新账号冗余 `store.read()`。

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
- 适配新版个人资料、外观与涂装。保留 2.61 旧分支；新版界面补丁在旧版可能报告跳过。
- 按类别、键结构、载具来源、价格目录及解锁类型校验，兼容舰旗 award 和六个旧名称。非卖品目录不完整；格式正确的未知非卖品键仍可能通过。

## 安装方法 / Installation
1. 解压 `wto-show-all-vehicles-1.4.2.zip` 得到 `wto-show-all-vehicles/` 文件夹。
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
