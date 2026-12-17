# WT-Offline 全载具与全外观显示及右键获取 / Show All Vehicles & Unlocks (Right-Click Obtain)

- Mod ID: `jiabailisan.show-all-vehicles`
- Version: `1.3.0`
- Author: `Jiabailisan`
- Target: `WT-Offline` (`format: 1`, `api_version: "0.1-experimental"`, `2.61.0.*`)
- License: [AGPL-3.0](LICENSE)
- 源码与下载: <https://github.com/Jiabailisan/wto-show-all-vehicles>

## 功能特性 / Features
1. **隐藏/绝版载具全部显示与右键获取**：移除 `config/shop.blk` 隐藏标记并补齐 6 台未入树可玩载具（自动排除 `__wto_ai` 副本），科技树右键未拥有载具点击 **「获取此载具」**（`Obtain Vehicle`）即可入库；服务端自动保持隐藏/活动车不进入 AI 出战池。
2. **六大外观与成就全部以「未拥有」显示并支持右键或按钮一键获取**：
   - **皮肤/涂装**：载具外观涂装选择器 & 个人资料「涂装」页 — 右键或点击 **「获取此涂装」**
   - **贴花**：载具外观贴花面板 & 个人资料「贴花」页 — 右键或点击 **「获取此贴花」**
   - **饰品（含舰旗）**：载具外观 3D 饰品面板 — 右键 **「获取此饰品」**
   - **称号**：个人资料「选择称号」列表 — 右键或点击 **「获取此称号」**
   - **头像（含头像框）**：个人资料头像/头像框选择页 — 右键或点击 **「获取此头像 / 获取此项」**
   - **勋章**：个人资料「勋章」页 — 右键或点击 **「获取此勋章」**
3. **非侵入、不污染存档**：仅放行前端可见性，不自动塞入未请求的解锁项；右键获取后即时写入本地存档并刷新，原版购买与成就进度流程 100% 保留。（注：部分在线下载贴花/市场涂装需在启动器导入在线版 `cache/content` 贴花缓存，否则游戏按默认机制显示占位图。）
4. **成员组界面「一键王牌」**：成员组窗口底部新增「一键王牌」按钮；点击后将当前成员组的固定翼/直升机（air）、坦克（tank）、舰艇（ship）、步兵（human）全部技能提升至上限，同时将当前成员组已训练载具的资质（`spec`）全部设为王牌（Ace），刷新成员组等级、技能面板与载具资质显示。技能全满的成员组会在档案刷新时自动保持所有已训练载具（含之后换入/新训练的固定翼、直升机、坦克、舰艇、步兵载具）为王牌资质。

## 安装方法 / Installation
1. 解压 `wto-show-all-vehicles.zip` 得到 `wto-show-all-vehicles/` 文件夹。
2. 放入 WT-Offline 启动器模组目录（`mods/wto-show-all-vehicles/mod.jsonc`）。
3. 在启动器「模组」页刷新并勾选本模组，启动游戏即可。

---

## 许可 / License

本项目以 **AGPL-3.0**（GNU Affero General Public License v3.0）发布，完整条款见 [LICENSE](LICENSE)。
分发修改版本或通过网络提供服务时，请同样以 AGPL-3.0 开源对应源码。
本项目未内置第三方代码：服务端仅使用 Node 内置模块（`node:fs`、`node:path`）。

This project is released under the **AGPL-3.0**; see [LICENSE](LICENSE) for the full text.
If you distribute a modified version or offer it as a network service, you must release the
corresponding source under the same license. The mod bundles no third-party code: its server
script only uses Node built-ins (`node:fs`, `node:path`).
