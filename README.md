# WT-Offline 全载具科技树显示与右键获取 / Show All Vehicles & Right-Click Obtain

- Mod ID: `jiabailisan.show-all-vehicles`
- Version: `1.0.0`
- Author: `Jiabailisan`
- Target: `WT-Offline` (`format: 1`, `api_version: "0.1-experimental"`, `2.61.0.*`)

## 功能特性
1. **强制显示全部隐藏/绝版载具**：自动移除 `config/shop.blk` 中全部 `showOnlyWhenBought`、`hideFeature`、`reqFeature`、`showByPlatform`、`hideByPlatform` 隐藏标记（自动排除 `__wto_ai` 副本），让鼠式、黑豹 II、虎王 105、绝版活动车及主机独占载具全部显示在科技树中。
2. **右键一键「获取此载具」**：在科技树/车库右键任意未拥有载具，点击 **「获取此载具」**（`Obtain Vehicle`）即可直接将该载具入库并弹出乘员分配，无需重启游戏。
3. **不影响原版购买与修改器兼容**：不修改任何 `gift`、`value`、`costGold` 或 `isClanVehicle` 字段，原版银狮/金鹰/联队/商城购买流程 100% 保持原样；与 `jiabailisan.vehicle-editor` 任意加载顺序完全兼容。

## 安装方法
1. 解压 `wto-show-all-vehicles.zip` 得到 `wto-show-all-vehicles/` 文件夹。
2. 放入 WT-Offline 启动器模组目录（`mods/wto-show-all-vehicles/mod.jsonc`）。
3. 在启动器「模组」页刷新并勾选本模组，启动游戏即可。
