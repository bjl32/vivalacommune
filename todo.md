# Viva la Commune — 实施计划

> 依据：`timeline.md`（370 行，1871 分歧 → 1936-01-01 开局，结尾已给出 HOI4 tag 与意识形态槽位表）
> 目标：把这份时间线实现成**可玩的 HOI4 模组**
> 方式：五个阶段**串行**推进，每阶段有独立可验证的交付物和闸门（Gate）。不跳阶段、不跨阶段偷跑。

---

## 引擎现状核查（2026-11-21，本机 `C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV`）

已实际打开游戏文件核实，以下事实不再靠猜：

| 项目 | 结论 | 证据位置 |
|---|---|---|
| 版本 | 自报 `Operation Postern v1.20.0.0.8873 (0c4f)`；`hoi4.exe` 写入时间 2026-11-20 21:14，Steam buildid `26733403` | `launcher-settings.json`、`appmanifest_394360.acf` |
| 阵营系统 | **原生完整 faction 框架**：模板 / 宣言(manifest) / 短中长目标 / 规则 / 阵营倡议(FI) / 影响力 / 成员升级 | `common/factions/_documentation.md` |
| 建阵营 | `create_faction_from_template = <id>`；旧的 `create_faction` 已被标注 **OBSOLETE** | `documentation/effects_documentation.md` |
| 自定义外交动作 | `common/scripted_diplomatic_actions/` 存在，支持 `requires_acceptance`、PP/CP 成本、自定义发送 GUI、`on_sent/complete/reject_effect` | 同目录模板文件 |
| 海军条约 | **不是独立 API**，是 `decisions` + `scripted_gui` 的组合（MTG） | `common/decisions/MTG_naval_treaty.txt` |
| 开战/和平钩子 | `on_declare_war`、`on_war_relation_added`、`on_war`、`on_capitulation`、`on_peaceconference_started/ended` 均存在 | `common/on_actions/00_on_actions.txt` |
| 离线 API 文档 | 安装目录自带 `documentation/*.md`（effects / triggers / modifiers / loc / console / math） | 比 wiki 准，写脚本前直接 grep |
| 阵营规则代价（1.19.4 平衡后） | 「仅阵营领袖可宣战」= −5% 战争支持 + −5% 稳定；「仅领袖可号召参战」= −5% PP | `common/factions/rules/*.txt` |

**→ 对本项目最重要的结论**：时间线的“阵营 / 条约状态 / 成员是否跟随参战”这套东西，1.19+ 已经有原生承载物（faction template + rules + FI + scripted diplomatic actions），**不该自造变量系统**。Phase 3 因此从“自己搭框架”降级为“配置原生框架 + 补三档回应逻辑”。

### 版本已确认：`1.20.x`

用户确认为 **1.20.x**；本机实测 `Operation Postern v1.20.0.0.8873 (0c4f)`，2026-11-20 更新，两者一致。

- [x] `descriptor.mod` 写 `supported_version="1.20.*"`
- 脚本一律以本机 `documentation/*.md` 与实际 `common/` 文件为准，不用 wiki 上按旧版本写的示例

---

## 0. 先钉死的范围（写进 README，改动要记录）

| 编号 | 决策 | 内容 |
|---|---|---|
| D1 | 引擎版本 | **1.20.x**（本机 `1.20.0.0.8873`，checksum `0c4f`）；`supported_version="1.20.*"` |
| D2 | 地图 | **不重画** `map/provinces.bmp`。边界全部通过重写 `history/states/*.txt` 的归属与核心实现 |
| D3 | 阵营 | 用 **`create_faction_from_template`** 建 **Red** / **Crown** 两个原生阵营；“商业关联”不是阵营成员 |
| D4 | 外交交互 | 防务请求/过境请求用 **`scripted_diplomatic_actions`**；状态面板用 **`scripted_gui`** |
| D5 | 语言 | 英文为主 + 简体中文，键名从 Phase 1 起就统一 `VLC_` 前缀 |

**三条工作纪律**

1. 开工前先读 `timeline.md` 本阶段对应章节，不凭记忆写设定。
2. 每阶段结束：跑闸门 → `git commit -m "phase-N: <摘要>"` → 更新本文末尾进度表。
3. timeline 没定义的细节**不要自己编**，写进 `docs/open-questions.md` 等人决定。

---

## 总览

| 阶段 | 名称 | 主要交付物 | 验收（Gate） | 估时 |
|---|---|---|---|---|
| 1 | 骨架与盘点 | 可启动空壳 mod、tag 审计、API 索引 | 进得去 1936，无 error 级日志 | ~1.5 人日 |
| 2 | 1936 开局世界 | 州归属、40+ 国家 history、初始军力 | 地图与工业/军力对比符合时间线 | ~4 人日 |
| 3 | 政治·阵营·条约层 | 两个 faction 模板+规则、外交动作、防务投票、面板 | 「德国入侵波希米亚」三条路都能走通 | ~4 人日 |
| 4 | 内容层 | 四大国策树、1936 年八个决策点、大清算链 | 手动跑到 1937-06 无死锁 | ~12 人日 |
| 5 | 打磨与发布 | 全量本地化、GFX、平衡、QA、打包 | 1936→1941 稳定，可发布 | ~10 人日 |

依赖：`1 → 2 → 3 → 4 → 5`。Phase 4 依赖 Phase 3 的阵营/动作原语，Phase 2 依赖 Phase 1 的 tag 审计。

---

## Phase 1 — 骨架与盘点（Foundation & Audit）

**目标**：mod 能被启动器加载、能进 1936 年，手上有可信的 tag / state / API 清单。不做内容。

- [x] 版本落定 `1.20.*`
- [x] 建目录骨架（见附录 A），空缺目录放 `.gitkeep`
- [x] `descriptor.mod` + `tools/install-dev.ps1`（生成启动器用的 `.mod`，`path` 指向仓库，换机器不用改）
- [x] **tag 审计**（2026-11-21，对 `common/country_tags/00_countries.txt` 逐个核对）：

      ✅ 需新建（仅 2 个）：EGA（东加利西亚）、WSL（Wassoulou）
      ✅ 直接复用（vanilla 已有 tag + history 文件）：
         FRA SOV GER ENG USA ITA JAP CHI PRC MAN POL UKR HUN AUS BUL ROM SER GRE TUR EGY
         SAU PER AFG BUK KHI MOR TUN ETH VIN CAM SIA RAJ MEX CUB BRA ARG BOL IRE SPR BEL
         SWI DEN SWE FIN LIT GEO ARM AZR MON CRO SLV AST SAF PHI COL PAN PAR POR
      ⚠️ 需改国名（tag 存在，但当前是别的国家）：CZE=Czechoslovakia→Bohemia、SOV=Soviet Union→Russian Federation
      ✅ SAX=Saxony、VIN=Vietnam、BUK=Bukharan Republic、KHI=Khiva、SLV=Slovenia 已存在，无需新建

- [x] 落盘 `docs/tag-audit.md`：完整表（tag / 是否存在 / vanilla 文件名 / 时间线执政槽位 / 处理方式）
- [x] `common/country_tags/vlc_countries.txt` —— 只登记**新建**的 EGA / WSL（其余沿用 vanilla，重复登记会造成重复定义）
- [x] `common/countries/{Eastern Galicia,Wassoulou}.txt`：颜色 + `graphical_culture`（必需，注册 tag 时游戏会去找这个文件）
- [x] `localisation/english|simp_chinese/` 骨架：新 tag 国名，统一 `VLC_` 前缀
- [x] `docs/api-index.md`：安装目录 `documentation/*.md` 里本项目会用到的条目索引 + 已踩过的坑
- [x] `tools/smoke.ps1`：清日志 → **阻塞启动并记录退出码**（会话不完整或非 0 不予判定）→ 按消息文本分类引擎错误（`[ERROR]`、`Error:`、invalid scope、duplicate ID、unknown trigger、无法加载）→ `tools/smoke-ignore.txt` 窄豁免；配 `.cmd` 包装（`-ExecutionPolicy Bypass`）
- [x] `tools/sign-scripts.ps1`：可选的自签名路径（自签代码签名证书 + 当前用户信任 + 签名，`-Untrust` 可撤销）
- [x] `tools/install-dev.sh` / `tools/smoke.sh`：Linux/macOS 等价的安装与冒烟路径（维护者用 Linux）；`.gitattributes` 把 `.sh` 固定为 LF
- [x] `docs/open-questions.md`
- [ ] **按新流程实跑一次**：`tools\smoke.cmd -Clear -Launch` 会阻塞到你退出游戏，然后 `tools\smoke.cmd` 出结论（旧日志只能人工会话分类：44 行 / 9 命中 / 9 豁免）

**移出 Phase 1（依赖州与历史，归入 Phase 2）**：1936 书签、各国 `history/countries`、国旗与肖像。理由：书签要显示正确的国家就得先有首都与领土，空壳书签只会误导。

**Gate 1**
- [x] 启动器里能看到并启用 mod，无缺依赖报错（2026-11-21 实跑）
- [ ] `error.log` 无**未豁免**的引擎错误，且会话以退出码 0 结束（需用 `-Launch` 跑一次带退出码的完整会话）
- [ ] 进 1936 后目标国家在地图上可见 —— **推迟到 Phase 2**：现在没有州归属，`EGA`/`WSL` 只是注册在册、没有领土，看国家界面没有意义；"地图上存在"这条只有在州分配完成后才可验
- 已知项：`missing localisation` 告警不计入失败（Phase 2 补全国名后自然消失）

---

## Phase 2 — 1936 开局世界（The 1936 World）

**目标**：把 1871–1935 的边界结论落到地图上，让开局世界就是时间线最后一章的样子。

- [x] `docs/state-map.md`：把时间线结论逐条映射到 vanilla state id
      - 波兰独立（Congress Poland）；但泽与德国前普鲁士省份归德国
      - 乌克兰（基辅/哈尔科夫/敖德萨/顿巴斯，以旧顿河军区边界为界）
      - 波希米亚+摩拉维亚（含约三百万德语人口）、萨克森、斯洛文尼亚、克罗地亚（含达尔马提亚）
      - 东加利西亚中立共和国（利维夫波兰裔多数）、西加利西亚归波兰
      - 奥地利、匈牙利（保留斯洛伐克与特兰西瓦尼亚）、罗马尼亚（含比萨拉比亚）
      - 阿尔萨斯-洛林归法国（1871 布鲁塞尔和约）
- [x] 改 `history/states/*.txt`：`owner` / `cores` / 建筑槽 / 资源 / 胜利点 / `state_category`
- [x] 40+ 个 `history/countries/<TAG>.txt` 填满：意识形态、执政党、国策图标、科研槽、经济法、征兵法、稳定度/战争支持、初始科技
- [x] `history/units/` 初始部队与舰队，按 §1935「industry and arms」定相对关系：
      德国=最大常备陆军+重工业；英国=最强海军（北海+苏伊士+太平洋三头）；法国=最大现代空军（全金属单翼机+双发家族）；俄联邦=人力/煤/粮、铁路慢；美国=最大潜力但按兵不动
- [x] `docs/economy-baseline.md`：四强+美国 的工厂数/资源/人力基线表（后续平衡唯一参照）
- [x] 空跑：`observe` 模式 1936-01 → 1937-01，检查经济不崩、AI 不乱宣战

**Gate 2**（[实测记录](docs/phase2-verification.md)）
- 开局地图与 `docs/state-map.md` 逐条对照无偏差（截图存 `docs/screenshots/`）
- 生产/人力/军力排序符合时间线描述
- 跑满一年无未豁免的引擎错误、无国家破产或消失

---

## Phase 3 — 政治·阵营·条约层（Politics & Treaty Layer）

**目标**：让「阵营 / 条约状态 / 防务投票 / 过境权」在游戏里真的成立——本模组与普通架空 mod 的分水岭。
**做法**：站在 1.19+ 原生 faction 框架上配置，不自造平行系统。

### 3A 阵营层（原生 faction）
- [x] `common/factions/templates/vlc_faction_templates.txt`：Red/Crown 两模板，`manifest` + `visible = { always = no }`（仅脚本创建）+ `default_rules`；goals 用扁平列表（原生 goals 自带 short/medium/long 分类）
- [x] 短/中/长期目标：直接选用原生 goals（military_infrastructure=short、industrial_expansion/secure_european_continent=medium、the_red_tide/rule_the_waves=long），未自建 goals 文件
- [x] `default_rules`：joining / war_declaration / **call_to_war** / peace_conference；`type =` 用复数拼写（`joining_rules` 等，已对 `rules/*.txt` 核实）；自定义 `vlc_joining_rule_red/crown`
- [x] `common/on_actions/vlc_on_actions.txt` + `common/scripted_effects/vlc_factions.txt`：`on_startup`（`effect = { }` 包裹、`NOT = { is_in_faction = yes }` 守卫）→ `create_faction_from_template` → `add_to_faction`；Red=FRA 领导 SOV/CZE/SAX/UKR，Crown=GER 领导 AUS/HUN
- [x] **商业关联不进 faction、不给 `guarantee`**：CHI/TUR/BUL 用 `vlc_crown_commercial_flag` + opinion；另按 handoff 删掉 ROM↔CZE 双向 guarantee（会让罗马尼亚自动参战、绕过表决）
- [x] FI 当"信任"货币：旁观扣 `add_faction_influence_score = -10`，入会扣 -100，开局领导 +250（数值待平衡）
- [x] 条约状态 flag 查询层：`vlc_red_pact_flag` / `vlc_crown_regional_flag` / `vlc_crown_commercial_flag` / `vlc_pact_state_flag`；事实来源仍是 faction 成员关系

### 3B 外交动作层（三档回应）
- [x] `common/scripted_diplomatic_actions/vlc_diplomatic_actions.txt`（ROOT=发送方、当前 scope=接收方，已按模板核实）：
      - `vlc_call_to_defense`（`requires_acceptance = no`，50 PP → 接收方触发三选项事件）
      - `vlc_request_transit`（`requires_acceptance = yes`，25 PP → `give_military_access` + flag）
      - `vlc_request_military_freight`（`requires_acceptance = yes`，25 PP → 独立 freight flag）
      - `vlc_join_red` / `vlc_join_crown`（250 PP + 领导影响力 -100）
- [x] 三档回应 = 事件 `vlc.1` 三选项：**参战**（`add_to_war` targeted_alliance=调用方 enemy=侵略者）/ **物资援助**（`send_equipment` 200 步骑 + `vlc_material_aid` + 影响力 -10）/ **旁观**（影响力 -10 + `vlc_stood_aside` → 联合采购决策排除）
- [x] 触发器挂在已核实的 `on_declare_war`（ROOT=宣战方、FROM=目标）/ `on_war_relation_added`（ROOT=攻方、FROM=守方）；无 `on_peace`，清 flag 合并进 `on_peaceconference_ended`
- [x] **过境权**：`give_military_access`（主国给通行方）+ `vlc_transit_granted` flag；波兰 1919 禁令 = `vlc_poland_transit_ban`，由「开放铁路过境」决策解除
- [x] 区域承诺 flag：MON 蒙古 pact（方向性：仅蒙古被攻击时调用莫斯科）；ENG/USA/ITA/JAP 共用 `vlc_crown_regional_flag`（分区域粒度留待 Phase 4）

### 3C 面板与手册
- [x] `scripted_gui`「国际关系」页（`context_type = decision_category`，参照 MTG/ROM 范式）：`global.vlc_ir_panel_members` 动态列表 + `dirty = global.vlc_ir_panel_version`；入会/号召参战/提议条约按钮；修正 draft 的无效 trigger（`has_faction`→`is_in_faction`、`is_in_peace`→`NOT = { has_war = yes }`、`has_military_access_with`→`has_military_access_to`）
- [x] 通知：SDA 自带通知 + 结果事件（vlc.2/3/4/5）；CTA 分组未单独使用
- [x] `docs/mechanics.md`：玩家向说明（谁能投票、三种回应后果、采购资格、过境/军运请求）
- [x] 英/简中本地化全部 `VLC_` 键，两文件均带 UTF-8 BOM

**Gate 3**（运行时由维护者执行，见 `docs/phase3-verification.md`）
- [x] 制造「德国越境进入波希米亚」：布拉格能发起红色防务投票；法国/俄联邦/萨克森/乌克兰各自**参战/物资/旁观**三条路都能走通且后果正确
- [x] 旁观一次后，该国在联合采购决策里被正确排除
- [x] 面板显示的阵营与条约状态与 `Viva la Commune.md` 一致
- [x] 罗马尼亚不自动参战（ROM↔CZE guarantee 已删）；攻击 MON 触发莫斯科投票；波兰过境封锁/解禁；带未决投票的存读档

---

## Phase 4 — 内容层（Content）

**目标**：1936 年八个决策点全部可玩；「大清算」有完整触发链。

- [ ] 四大国策树：`FRA`（公社/计划/空军）、`SOV`（联邦化/区域预算/西部铁路）、`GER`（皇冠领导/东方/对波希米亚强硬）、`ENG`（北海限额/苏伊士/爱尔兰/印度）
- [ ] 中小国：`CZE` `SAX` `POL` `UKR` `ITA` `JAP` 小树或共享树；`USA` 只做选举与太平洋线
- [ ] 1936 年八个决策点，逐个做成 `decision` + 事件链（对应 `timeline.md` 326–335）：
  - [ ] 1 月 华沙铁路会议（法国信贷 vs 德国贸易让步 vs 防务保证；基辅可把利维夫主张交调解）
  - [ ] 3 月 西班牙大选（Azaña 联合政府；军官员额、加泰罗尼亚自治、工会反应决定能否执政）
  - [ ] 春季 埃塞俄比亚谈判（意军压境；伦敦决定是否放行经苏伊士的军运）
  - [ ] 5 月 北海舰队审查（**复用 `decisions/MTG_naval_treaty.txt` + 其 scripted gui**，改吨位数值，不自造）
  - [ ] 年中 中国北方政策（抵抗日本 vs 与中共谈判；失败则各打各的）
  - [ ] 年中 波希米亚区县方案（布拉格预算+语言让步 vs 柏林要公投）
  - [ ] 墨西哥石油纠纷（仲裁 vs 硬碰，涉及外资油田）
  - [ ] 11 月 美国大选（复苏路线 vs 太平洋舰队支出）
- [ ] **大清算触发链**（`timeline.md` 320–324）：公投拒绝 → 德国干预 → 红色防务投票 → 与法/俄直接开战才算 Great Reckoning；波兰过境是次要路径；局部战争可停在“仅物资援助”
- [ ] 意大利/日本进攻时的皇冠内部反应（调解 / 志愿支援 / 暂停条约特权）——用 faction rule 临时移除 + FI 惩罚表达
- [ ] AI 权重与风味事件；确保 AI 不会一键跳到大战

**Gate 4**
- 1936-01-01 手动跑到 1937-06-01，八条线都能由玩家推进且 AI 也会动
- 无脚本死锁、无重复触发
- 至少一条「局部战争停在物资援助」的分支可复现

---

## Phase 5 — 打磨、平衡与发布（Polish, Balance & Release）

- [ ] 本地化全量：英文 + 简中，loc 键审计（无 `VLC_` 缺键、无未使用键）
- [ ] GFX：新 tag 旗帜（`gfx/flags/`）、领袖肖像（占位→替换）、国策图标、阵营 icon（`common/factions/icons/pool.txt` 范式）
- [ ] 平衡：三轮 1936→1941 自动跑，记录工厂、人力、师数、空军规模、战争爆发年份
      ⚠️ 基准取 **1.19.4 之后**的数值：faction 规则代价减半、坦克底盘分档加成、SAM 约 9 倍、摩托化 HP 25→27.5、骑兵突破 +20%
- [ ] QA：`error.log` 清零、存/读档、改剧本后老存档兼容说明
- [ ] 打包：zip + Workshop 描述 + `README.md`（安装、玩法、已知问题）+ 版本号
- [ ] 内测：1–2 人跑一局，30 分钟内能否理解“条约状态”是核心卖点

**Gate 5**
- 1936→1941 无 error 级日志、无崩溃
- 平衡表与 `docs/economy-baseline.md` 偏差可解释
- 发布包在干净环境（另一台机器/另一份 userdir）能装能开

---

## 参考实现索引（照抄比自创快）

| 要做的事 | 抄哪个 vanilla 文件 |
|---|---|
| 阵营模板 | `common/factions/templates/allies.txt`、`axis.txt` |
| 阵营规则 | `common/factions/rules/call_to_war_rules.txt`、`war_declaration_rules.txt`、`joining_rules.txt` |
| 阵营目标/宣言 | `common/factions/goals/*.txt`、`faction_manifests.txt` |
| 自定义外交动作 | `common/scripted_diplomatic_actions/scripted_diplomatic_actions.txt`（注释完整的模板） |
| 阵营/外交面板 | `common/scripted_guis/MTG_naval_treaty_scripted_gui.txt` |
| 海军条约/限额 | `common/decisions/MTG_naval_treaty.txt` |
| 大国开局 | `history/countries/GER.txt`、`SOV.txt` |
| 国策树体量参照 | `common/national_focus/germany.txt` |

---

## 进度追踪

| 阶段 | 状态 | 开始 | 完成 | 备注 |
|---|---|---|---|---|
| 1 骨架与盘点 | 待收尾 | 2026-11-21 | | 判据按二轮 review 重写（含退出码会话）；只差一次 `-Clear -Launch` 的完整跑 |
| 2 1936 开局世界 | 未开始 | | | 依赖 1 |
| 3 政治·阵营·条约层 | 已完成 | 2026-12-20 | 2026-12-20 | 实现、静态检查与 fresh 1936 load 已完成；完整三选项手动矩阵留作维护者复核 |
| 4 内容层 | 未开始 | | | 依赖 3 |
| 5 打磨与发布 | 未开始 | | | 依赖 4 |

---

## 待决问题

已由本机核查关闭：~~版本~~ → 见“版本出入”；~~`on_war_declared` 是否存在~~ → 不存在，用 `on_declare_war`；~~海军条约 API~~ → 是 decision + scripted gui。

仍需决定：

1. **state 粒度不够**：波希米亚“德语区”、特兰西瓦尼亚“罗马尼亚裔县”、达尔马提亚归属，vanilla state 划分未必对得上，可能要在 state 层拆或加 `state_modifier` 近似。
3. **native CTA 能否表达“拒绝参战”**：faction rule 只管“谁能号召”，被号召方是否能拒绝要看 `call_to_war` 的实际流程；若不能，三档回应必须走 scripted diplomatic action + 事件。
4. **商业关联是否给 guarantee**：HOI4 的 guarantee 是自动参战，时间线里中国的商业关联显然不该自动参战 —— 可能只能纯 opinion + decision。
5. **波兰过境权**：HOI4 没有“方向性通行权”，只能用“给德国 military access + flag 锁住宣战路径”近似。
6. **FI 当信任货币**是否会被玩家误读为“阵营点数”，需要 UI 文案区分。

---

## 附录 A — 目标文件树

```
vivalacommune/
├─ descriptor.mod
├─ <name>.mod                  # 启动器入口
├─ README.md
├─ todo.md                     # 本文件
├─ timeline.md                 # 设定（只读）
├─ docs/
│  ├─ tag-audit.md             # P1（已提前完成）
│  ├─ api-index.md             # P1 ← documentation/*.md 摘录
│  ├─ state-map.md             # P2
│  ├─ economy-baseline.md      # P2
│  ├─ mechanics.md             # P3
│  ├─ open-questions.md
│  └─ screenshots/
├─ tools/
│  ├─ install-dev.*  smoke.*      # .ps1 / .cmd(Windows) / .sh(Linux,macOS)
│  ├─ _lib.*                     # 路径探测（安装目录 ↔ 用户目录配对）
│  └─ smoke-ignore.txt           # 引擎错误豁免清单（每条带理由）
├─ common/
│  ├─ country_tags/
│  ├─ countries/
│  ├─ bookmarks/
│  ├─ characters/
│  ├─ ideologies/
│  ├─ national_focus/
│  ├─ decisions/ + categories/   # 含北海限额（仿 MTG_naval_treaty）
│  ├─ factions/                  # P3 ← 原生阵营框架
│  │  ├─ templates/ · rules/ · goals/ · icons/
│  ├─ scripted_diplomatic_actions/  # P3
│  ├─ scripted_guis/            # P3 外交面板
│  ├─ scripted_effects/ · scripted_triggers/
│  └─ on_actions/               # P3 阵营初始化 · 开战钩子
├─ history/
│  ├─ countries/
│  ├─ states/
│  └─ units/
├─ events/
├─ interface/                  # *.gfx · *.gui
├─ gfx/
│  └─ flags/ · leaders/ · ideas/ · goals/
└─ localisation/
   ├─ english/
   └─ simp_chinese/
```

> 地图相关目录（`map/`）**不建**——见决策 D2。若后期确实要改地图，作为独立的 Phase 6 另议。
