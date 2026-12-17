# BLE / OTA 精确移植规格（MzMix 2024）

> 来源（只读分析，未改源码）：
> - 主文件 `VehicleBleClient.java`（2115 行，下文行号无前缀即指此文件）
> - `VehicleModelCatalog.java`（99 行，前缀 `Catalog:`）
> - `PairingKeyStore.java`（106 行，前缀 `KeyStore:`）
> - 加密帧细节在被调用的依赖 `NinebotEncryption2.java`（前缀 `Enc2:`）与分帧缓冲 `EncryptedNotificationBuffer.java`（前缀 `Buf:`），扫描过滤在调用方 `VehicleHandshakeActivity.java`（前缀 `Activity:`）。这三处不在任务点名文件内，但不引用则规格不完整，故一并标注出处。
> - 类本身是 package-private `final class VehicleBleClient`（L29），所谓「公开方法」= 非 private 的包内方法。

---

## 1. GATT 服务 / 特征 UUID

两套 UUID，优先 Nordic UART，其次 Ninebot 私有（L92–L112，服务发现逻辑 L1963–L1979）：

| 角色 | Nordic（优先） | Ninebot 私有（回退） |
|---|---|---|
| Service | `6e400001-b5a3-f393-e0a9-e50e24dcca9e` | `6e400001-0000-0000-006e-696e65626f74` |
| TX（手机→车，写） | `6e400002-b5a3-f393-e0a9-e50e24dcca9e` | `6e400002-0000-0000-006e-696e65626f74` |
| RX（车→手机，notify/indicate） | `6e400003-b5a3-f393-e0a9-e50e24dcca9e` | `6e400003-0000-0000-006e-696e65626f74` |
| CCCD | `00002902-0000-1000-8000-00805f9b34fb` | 同左 |

注意命名方向：TX 是手机写入特征，RX 是通知特征（与 Nordic UART 常规命名一致）。

连接时序（L1918–L2020）：

1. `connect(device, advertisedName)`（L143–L178）：先断开旧连接并重置状态（counter=2、highestReceived=-1、authenticated=false、清接收缓冲）；广播名为空时用 `device.getName()`，仍为空直接失败（广播名是 Encryption2 初始密钥派生材料，见 §4）。`connectGatt(autoConnect=false, TRANSPORT_LE)`。
2. GATT 连接成功 → `negotiatedMtu=23`，请求 `requestMtu(517)`（L1925）；请求被拒则直接 `discoverServices()`；`onMtuChanged` 时若 status 成功且 mtu>23 记录 negotiatedMtu，随后发现服务（L1940–L1953）。**即 MTU 协商在服务发现之前。**
3. 服务发现：先查 Nordic 服务，没有再查 Ninebot 服务；两者皆无 → 打 GATT 清单日志并断开，不发握手（L1971–L1974）。取 TX/RX 特征，任一缺失 → 断开（L1980–L1984）。
4. 启用通知（L1753–L1785）：`setCharacteristicNotification(rx,true)` + 写 CCCD；RX 若只有 INDICATE 没有 NOTIFY 写 `ENABLE_INDICATION_VALUE (02 00)`，否则 `ENABLE_NOTIFICATION_VALUE (01 00)`。
5. CCCD 写成功 → `startHandshake()`（L1787–L1803）：用广播名构造 `NinebotEncryption2`，自动发 precomm（§5）。
6. 通知回调只处理 RX 两个 UUID（L2015–L2018），数据进分帧缓冲（§4.4）。

写特征的写类型（L1687–L1696）：TX 支持 `PROPERTY_WRITE_NO_RESPONSE` 就用 write-without-response，否则 write-with-response。iOS 对应：看特征 properties 决定 `.withoutResponse` / `.withResponse`；withoutResponse 时须用 `peripheral.canSendWriteWithoutResponse` + `peripheralIsReady(toSendWriteWithoutResponse:)` 做流控，替代 Android 的 writeInProgress 等待逻辑（L1697–L1743，见 §9.3）。

iOS 注意：CoreBluetooth 无 MTU 请求 API，`peripheral.maximumWriteValueLength(for:)` 给出单次写上限（≈ ATT_MTU-3）。DIS 快速模式判定 `negotiatedMtu >= 240`（L65、L1134）移植为 `maximumWriteValueLength >= 237`（224 数据 + 13 Enc2 开销，见 §7.2）。扫描/连接时可把两个服务 UUID 都传给 `scanForPeripherals(withServices:)`，但见 §2：原实现扫描不带服务过滤。

---

## 2. 扫描过滤

`VehicleBleClient` 本身不扫描；过滤逻辑在 Catalog + Activity：

- Android 扫描：`startScan(null, settings, callback)`，**无 ScanFilter**，`SCAN_MODE_LOW_LATENCY`，8 秒后自动停止（Activity:1316–L1329）。另有「无过滤扫描」入口列出全部 BLE 广播（Activity:1285）。
- 车辆候选判定 `isVehicleCandidate()`（Activity:3495–L3503）：
  - 广播名为空 → 否；
  - 广播名以 `NBNavi` 开头 → 否（仪表导航通道，排除）；
  - `VehicleModelCatalog.isKnownSerial(name)` 为真，**或** 广播名匹配 `^0W[A-Z0-9]{12}$`（14 位、以 0W 开头）。
- Catalog 规则（Catalog:20–L24、L68–L74）：车型表目前只有一条 `0WDA → MzMIX 2024`；`isKnownSerial` = 先 trim+转大写，须匹配 `^[A-Z0-9]{14,15}$` 且前 4 位在表中。`find/displayName/scanLabel`（Catalog:35–L66）按前 4 位匹配，scanLabel 形如 `MzMIX 2024 (0WDA)`，同代号多车型用 ` / ` 连接。
- 即：**广播名本身就是 14 位序列号**（如 `0WDAxxxxxxxxxx`），既是扫描过滤依据，也是连接后派生初始密钥、以及 precomm 回读 SN 校验的依据。

iOS 移植：`scanForPeripherals(withServices: nil)`（或传两个服务 UUID 提高命中率，但可能漏掉不广播服务的车辆，与原行为不一致，慎用），在 `didDiscover` 里用 `advertisementData[CBAdvertisementDataLocalNameKey]` 做同样的名字过滤；同名多设备按 RSSI/identifier 去重。扫描时长 8 s。

---

## 3. 明文帧格式（加密前）

所有业务帧明文统一布局，`buildBoardPlainFrame(boardId, command, index, data)`（L1290–L1311）：

```
发送方向（手机→车）：
偏移 0    1    2      3        4        5        6       7..
     5A   A5   len    0x3E     boardId  command  index   data[len]
                     └─BT_ID─┘
len = data.length（单字节，故 data ≤ 255，超限抛错 L1296–L1298）
整帧长 = 7 + len
```

⚠️ **响应方向字节序不同**：所有响应谓词都按 `frame[3]==boardId && frame[4]==0x3E(BT_ID) && frame[5]==command && frame[6]==arg/status` 匹配（如 L655–L659、L831–L838、L1249–L1253）。即车辆回帧为：

```
响应方向（车→手机）：
偏移 0    1    2      3        4        5        6            7..
     5A   A5   len    boardId  0x3E     command  arg/status   data[len]
整帧长 = 7 + len；len 含 arg/status 之后的数据？见下
```

长度校验在分发层统一做：`plain.length >= 7 && plain.length == (plain[2]&0xFF) + 7`，不符抛错断开（L1837–L1839）。由此可知响应 `len` = 第 7 字节起的数据长度（不含 arg/status 本身占的 1 字节？——按公式整帧=7+len，而头部固定 7 字节含 arg，故 len 恰为 arg 之后字节数）。发送帧同样整帧=7+len、len=data 长度，公式一致。移植时发送按发送布局、解析按响应布局，**不要对称化**。

例外：precomm/login/pair/authenticate 的握手帧是硬编码 hex 模板（§5），其布局为 `5A A5 len 3E 04 cmd 00 ...`，即 board 位置（偏移 4）固定 `0x04`（蓝牙模块自身），BT_ID 在偏移 3——与普通发送帧一致；其响应谓词查 `frame[3]==0x04 && frame[5]==cmd`（L1417–L1419 等），即响应 board 在偏移 3，与普通响应一致。

常量（L42–L59）：

| 常量 | 值 | 说明 |
|---|---|---|
| DIS_BOARD_ID | `0x01` | 仪表板 |
| TFT_BOARD_ID | `0x23` | TFT 板 |
| PROTOCOL2_BT_ID | `0x3E` | 手机蓝牙端 ID |
| CMD_READ / WRITE / WRITE_NR | 1 / 2 / 3 | WRITE_NR=写无应答 |
| CMD_READ_ACK / WRITE_ACK | 4 / 5 | |
| CMD_IAP_BEGIN / WRITE / CRC / RESET | 7 / 8 / 9 / 10 | IAP ACK 命令范围 7..11（L1313–L1315） |
| PROFILE_I_SPEED_TOGGLE_REG | `0xFE` | DIS 寄存器；unlock magic `0x5A01`、lock `0x5A00`（小端 2 字节） |
| TFT_WIFI_SSID/PASS/IP_REG | `0xE3` / `0xEB` / `0xEF` | §6 readTftWifiInfo |
| DIS_HANDLE_RGB1/2_INDEX | 142 / 157 | 把手灯条，4 字节 RGBA/RGBW |

---

## 4. Encryption2 加密帧格式

### 4.1 密钥派生（Enc2:11–L40）

- `APK_CONSTANT = 97CFB802844143DE56002B3B34780A5D`（16 字节）。
- 构造（入参广播名）：名字转 ASCII（非 ASCII→`?`，Enc2:190–L198）；`first16` = 名字前 16 字节、不足补 0；`fallbackPassword` = 名字长 >16 时取**最后** 16 字节，否则 = first16。14 位 SN 时两者相同（SN+2 个 0）。
- `initialMask = AES-128-ECB-Encrypt(key = SHA1(first16 ‖ APK_CONSTANT)[0..16], block = APK_CONSTANT)`（Enc2:28）。
- 会话密钥 `establish(password16, auth16)`：`sessionKey = SHA1(password16 ‖ auth16)[0..16]`，并保存 authParameter（Enc2:31–L36）。password16 = 配对密钥（login 时）或随机 secret 前 16 字节（pair 时）；auth16 = precomm 返回的 authParameter。
- `establishPairing(auth16)` = `establish(fallbackPassword, auth16)`（Enc2:38–L40），pair 流程中段切换用。
- AES 均为单块 ECB/NoPadding 加密方向（Enc2:204–L208），iOS 用 CommonCrypto `CCCrypt(kCCEncrypt, kCCAlgorithmAES, kCCOptionECBMode)` 单块即可；SHA1 用 `CC_SHA1`。

### 4.2 初始帧（precomm 专用，encryptInitial/decryptInitial，Enc2:42–L78）

```
线缆帧 = plain[0..3]（5A A5 len 明文） ‖ body' ‖ 尾 6 字节
body'  = plain[3..] 逐字节 XOR initialMask[(i-3) & 15]（16 字节循环）
尾 6 字节 = 00 00 sumLo sumHi 00 00
  其中 sum = Σ plain[3..] 各字节（&0xFFFF），存 (~sum)&0xFFFF 小端
整帧长 = plain长 + 6；len 字段仍是明文 len
```

解密：去掉尾 6 字节，body 同样 XOR initialMask 还原；**不校验尾部校验和**（Enc2:69–L78）。

### 4.3 会话帧（encryptFrame/decryptFrame，Enc2:80–L162）

```
线缆帧 = plain[0..3]（5A A5 len 明文） ‖ body' ‖ MAC[4] ‖ counter[2, 大端]
body'  = plain[3..] XOR AES-CTR 风格密钥流（见下）
整帧长 = plain长 + 6（MAC 4 + counter 2）；等价 wireLen = len + 13
```

- counter：16 位，**大端**放在帧尾最后 2 字节（Enc2:95、L104–L105）。发送 counter 从 **2** 起（L124、L146、L458、L479），每次发送（无论等不等响应）`nextCounter()` 自增，>0xFFFF 抛错「counter exhausted」（L1662–L1668），不回绕——长 OTA 也远达不到（每包 1 个 counter，65534 包上限）。
- nonce（13 字节，Enc2:164–L170）：`nonce = 00 00 counterHi counterLo ‖ authParameter[0..8] ‖ 00`，即 nonce[2..4]=counter 大端，nonce[4..12]=auth 前 8 字节，其余 0。
- 密钥流（counterXor，Enc2:119–L135）：body 按 16 字节分块，第 k 块（k 从 1 起）的 AES 输入块 = `01 ‖ nonce[13] ‖ 00 ‖ k`（block[0]=1，block[1..14]=nonce，block[15]=k），`mask=AES(sessionKey, block)`，body 块与 mask 前段 XOR。这正是 AES-CCM 的 CTR 部分（q=2、L=2 风格布局）。
- MAC（Enc2:137–L162）：AES-CCM 风格 CBC-MAC，tag 长 4：
  1. `block = 59 ‖ nonce[13] ‖ 00 ‖ (plainLen-3)`（block[0]=0x59，block[15]=body 长），`state=AES(sessionKey, block)`；
  2. `state=AES(sessionKey, state XOR pad16(plain[0..3]))`（头 3 字节补 0 到 16）；
  3. body（plain[3..]）按 16 字节分块（末块补 0），逐块 `state=AES(sessionKey, state XOR block)`；
  4. 掩码块 `01 ‖ nonce ‖ 00 ‖ 00`（block[0]=1、block[15]=0），`mask=AES(sessionKey, 该块)`；`MAC = (state XOR mask)[0..4]`。
- 解密：从尾取 counter，body XOR 密钥流还原，按上法重算 MAC 与帧内 4 字节逐字节比对，`valid` 标志返回（Enc2:99–L117）。

### 4.4 接收分帧与 counter 防重放

- 通知字节流进缓冲（Buf:14–L29）：扫描 `5A A5` 同步头（非同步字节逐个丢弃），`wireLength = len + 13`（= 3 头 + (4+len) body + 4 MAC + 2 counter；初始帧同样 +6 尾、公式相同），凑齐整帧才分发，不足留待下个通知拼接。**移植必须实现同样的流式拼帧**：iOS 通知同样可能拆包/粘包。
- 分发（L1813–L1847）：无 pending 请求时帧直接丢弃（不解密）。initial 请求走 decryptInitial；否则 decryptFrame 后：
  - MAC 无效：若该请求 `ignoreMacMismatch`（pair/authenticate 期间，L1533、L1580）→ 丢弃该帧继续等（旧会话残留帧）；否则抛 SecurityException → `fail()` 断开连接（L1823–L1829、L1808–L1810）。
  - 防重放：`decoded.counter <= highestReceived` 的帧丢弃；接受后 `highestReceived = counter`，且本地发送 `counter = max(counter, receivedCounter+1)`（L1830–L1835）——**收发共用同一 counter 空间**，移植时勿拆成两个计数器。
  - 长度校验后用 pending 的谓词匹配（§9）。

---

## 5. precomm / identity / login / pair / authenticate

### 5.1 precomm（L1415–L1443）

- 请求明文（initial 加密发送，`sendInitial` L1635–L1637）：`5A A5 00 3E 04 5B 00`（len=0，cmd=0x5B）。
- 响应谓词：`len(frame)>=37 && frame[3]==0x04 && frame[5]==0x5B`，超时 6000 ms，initial=true（decryptInitial 解密）。
- identity 解析（响应明文布局）：
  ```
  [0..2]=5A A5 len  [3]=04  [4]=3E(推定)  [5]=5B
  [6]      savedKey：!=0 表示车辆已保存配对密钥
  [7..23]  authParameter（16 字节）
  [23..37] serialBytes（14 字节 ASCII SN）
  ```
  serial 去 `\0`、trim、转大写后须匹配 `[A-Z0-9]{14}`，否则抛错（L1436–L1438）。结果存入字段并回调 `listener.onIdentity(identity)`；`Identity{savedKey, authParameter, serialBytes, serial}`（L2043–L2055）。
- 触发时机：CCCD 写成功后自动执行（L1796）；`login(key16)` / `pair()` 无参版也会先跑 precomm（L1445–L1449、L1466–L1468）。precomm 失败 → fail 断开（L1798–L1800）。

### 5.2 login（已保存密钥认证，L1451–L1464）

前置：`identity.savedKey` 必须为真，否则立即失败「请先临时配对」。流程：`encryption.establish(key16, identity.authParameter)`，重置 counter=2、highestReceived=-1，然后 authenticate。注意：当前 Activity 实际未调用 login/keyStore.load（每次都走 pair 重新配对），login 是客户端提供的能力，iOS 可实现「有保存密钥则 login、失败再 pair」。

### 5.3 pair（临时配对，L1470–L1570）三阶段时序

1. 生成 32 字节随机 secret（SecureRandom，Enc2:256–L260）；`establish(secret[0..16], authParameter)`，counter=2、highestReceived=-1（L1476–L1480）。
2. **预热 authenticate 帧 ×3**：每 510 ms 发一帧（不等响应）明文 `5A A5 0E 3E 04 5D 00 ‖ serialBytes[14]`（len=0x0E=14），共 3 帧，时刻 t=0/510/1020 ms；第 4 次触发（t≈1530 ms）转入配对请求（L1486–L1506）。每帧走正常会话加密、counter 递增（sendEncryptedNoWait 默认 GATT 等待 1500 ms 但 writeWire 对 no-response 截断到 250 ms，见 §9.3；实际节奏由 510 ms 定时决定）。
3. **配对请求**：先 `establishPairing(authParameter)`（即用 fallbackPassword 派生会话密钥）+ 清接收缓冲 + highestReceived=-1（**counter 不重置**，延续预热帧的计数）；注册 pending：谓词 `len>=7 && frame[3]==0x04 && frame[5]==0x5C && frame[6]!=0`，超时 **60000 ms**（等用户按车辆按键），`ignoreMacMismatch=true`；interim 回调：收到 `frame[6]==0` 的帧（谓词不匹配但 interim 收到，L1844–L1846）→ 提示「请在车辆按键上确认配对」。发送明文 `5A A5 20 3E 04 5C 00 ‖ secret[32]`（len=0x20=32）（L1517–L1569）。
4. 响应 `frame[6]==1` 为接受，其他非 0 值拒绝（L1544–L1547）。接受后切回 `establish(secret[0..16], authParameter)` + 清缓冲（counter/highestReceived **不重置**——authenticate 帧 counter 继续递增；但注意此时 highestReceived 仍是配对响应帧的 counter），发 authenticate；成功后返回 `secret[0..16]` 作为配对密钥供保存，secret 数组清零（L1548–L1562）。

### 5.4 authenticate（L1572–L1596）

- pending 谓词：`len>=7 && frame[3]==0x04 && frame[5]==0x5D`，超时 6000 ms，`ignoreMacMismatch=true`。
- 请求明文：`5A A5 0E 3E 04 5D 00 ‖ serialBytes[14]`（与 pair 预热帧相同）。
- 响应 `frame[6]==1` → `authenticated=true`，回调 `onAuthenticated()`；否则「车辆拒绝认证」。

### 5.5 PairingKeyStore（密钥持久化，KeyStore:19–L106）

- 存 16 字节配对密钥，按设备地址索引：索引键 = `SHA-256(address 的 US-ASCII 字节)` 前 12 字节的 hex（24 字符）（KeyStore:93–L105）；异常时回退键名 `"device"`。
- 加密：Android Keystore 内 AES 密钥（alias `ninebot_tft_pairing_v2`，GCM 模式）+ AES/GCM/NoPadding，随机 12 字节 IV，128 位 tag；落盘 blob = `IV[12] ‖ ciphertext+tag`，Base64 NO_WRAP 存 SharedPreferences `ninebot_pairing_keys`（KeyStore:20–L45）。
- load：blob <29 字节或任何异常 → 返回 null（KeyStore:47–L67）；save 时 key 非 16 字节抛错。
- iOS 对应：Keychain 存 16 字节密钥即可（系统已加密，无需再套 AES-GCM）；索引键注意 iOS 无 MAC 地址，用 `CBPeripheral.identifier`（UUID）或 SN 做键——用 SN 更稳（identifier 在不同 iPhone 上不同，SN 全局唯一且 precomm 可得）。Activity 保存时机：pair 成功后 `keyStore.save(address, key16)`（Activity:1478）。

---

## 6. 公开方法清单（参数 / 返回 / 回调）

回调接口（L30–L40、L80–L90）：

```java
interface Listener {           // 构造时传入
  void onStatus(String); void onLog(String);
  void onIdentity(Identity); void onAuthenticated(); void onDisconnected(String reason);
}
interface DisOtaListener / TftOtaListener {  // 结构相同
  void onStage(String message);
  void onProgress(int percent, int packetIndex, int packetCount); // packetIndex=已完成包数
}
```

方法表（返回均为 `CompletableFuture`，iOS 移植为 async/await 或 completion；「忙碌检查」= 未认证 / otaInProgress / 已有 pending 时立即以 IllegalStateException 失败，见 §9.1）：

| 方法（行号） | 参数 → 返回 | 行为要点 |
|---|---|---|
| 构造 (L138) | `(Context, Listener)` | 存 applicationContext |
| `connect` (L143) | `(BluetoothDevice, String advertisedName)` → void | §1；同步方法，先断旧连接 |
| `isAuthenticated` (L180) / `isOtaInProgress` (L184) | → boolean | 状态查询 |
| `hasSavedKey` (L1372) / `maskedSerial` (L1376) | → boolean / String | 后者 `****`+SN 后 4 位 |
| `disconnect()` (L1383) / `close()` (L1410) | → void | close 另关 scheduler，之后不可复用 |
| `precomm()` (L1415) | → `Future<Identity>` | §5.1；也会触发 onIdentity |
| `login(byte[] key16)` (L1445) / `login(Identity, byte[] key16)` (L1451) | → `Future<Void>` | §5.2；前者先 precomm |
| `pair()` (L1466) / `pair(Identity)` (L1470) | → `Future<byte[16]>` | §5.3；返回新配对密钥 |
| `setHandleRgbColors` (L188) | `(byte[4] rgb1, byte[4] rgb2)` → `Future<Void>` | DIS 写无应答：index 142 写 rgb1，睡 120 ms，index 157 写 rgb2（cmd=3）；不等业务响应；忙碌检查+长度检查 |
| `readLighting` (L239) / `setLighting(State)` (L243) / `resetLighting(int zone)` (L252) | → `Future<LightingProtocol.Settings>` | 先读后写（写时保留另一区现值），回执须与期望一致；每步超时 5000 ms（L498–L541） |
| `readThrottleFlash` (L256) / `setThrottleFlash(Settings)` (L260) / `resetThrottleFlash` (L336) | → `Future<ThrottleLightingProtocol.Settings>` | 同上先读后写，超时 5000 ms（L454–L496） |
| `readThrottleInputs` (L270) | → `Future<ThrottleLightingProtocol.Inputs>` | 单请求，超时 5000 ms |
| `readPowerDiagnostic` (L303) | → `Future<PowerDiagnosticProtocol.Sample>` | 单请求，超时 2000 ms |
| `readPowerPeak` (L340) / `setPowerPeak(Settings)` (L344) / `clearPowerPeak` (L353) | → `Future<PowerPeakProtocol.Snapshot>` | 单请求超时 2000 ms；写回执校验、清峰回执 flags/raw/peak/tick 须全 0（L413–L452） |
| `readDisplayCap` (L357) / `setDisplayCap(boolean)` (L361) | → `Future<Boolean>` | 超时 2000 ms 且**超时不断开**；写后独立再读一遍校验（L365–L411） |
| `readPBreathColor` (L543) / `setPBreathColor(r,g,b)` (L548) / `resetPBreathColor` (L554) | → `Future<int[3]>` | 谓词查 PBreath 板/命令/索引，超时 5000 ms，写回执颜色校验（L562–L616） |
| `readProfileISpeedUnlock` (L628) / `setProfileISpeedUnlock(boolean)` (L632) | → `Future<ProfileISpeedToggleState{unlocked, rawValue}>` | DIS reg 0xFE；写 magic（0x5A01/0x5A00 LE）等 WRITE_ACK（谓词容忍 arg=0xFE / frame[7]=0xFE / 7 字节 arg=0 三种，L721–L736），睡 150 ms 后回读校验；每步 3000 ms、超时不断开（L636–L719） |
| `readTftWifiInfo` (L738) | → `Future<TftWifiOtaClient.WifiInfo{ssid,password,ip}>` | §6.1 |
| `startDisOta` (L849) | `(byte[] firmware, DisOtaListener)` → `Future<Void>` | §7 |
| `startTftOta` (L882) | `(byte[] firmware, TftOtaListener)` → `Future<Void>` | §8 |

注：Lighting/Throttle/PBreath/Power 等协议的帧内容在各自 Protocol 类中，不在本文件；本文件只负责忙碌检查、pending 谓词（各 Protocol 的 `isReply` 等）、超时与回执校验。移植这些功能需另行分析对应 Protocol 文件；只做 OTA 则不需要。

### 6.1 readTftWifiInfo 细节（L738–L838）

顺序读 TFT（board=0x23）三个寄存器，cmd=READ(1)，index=寄存器号，data=[请求长度]，响应谓词 `frame[3]==0x23 && frame[4]==0x3E && frame[5]==4(READ_ACK) && frame[6]==reg`，超时均**不断开**：

1. reg `0xE3`，请求 0x10 字节 → SSID（同时把 TFT Wi-Fi 切到 GO SoftAP 模式）；从 frame[7] 起按 len 字段取 NUL 结尾 ASCII；空 → 抛错「不支持 Wi-Fi 高速刷写」。超时 3500 ms。
2. reg `0xEB`，请求 0x08 字节 → WPA2 密码，同法提取。超时 3500 ms。
3. reg `0xEF`，请求 0x04 字节 → IPv4；frame[7..11] 四字节：若前两字节为 192.168 按原序拼，否则逆序拼（注释：AP 把 192.168.1.1 编码为 LE `01 01 A8 C0`）；全 0 或超时/失败 → 回退默认 `192.168.1.1`（该步失败被吞，超时 2500 ms）。

---

## 7. DIS OTA 完整流程（startDisOta L849–L880，runDisOta L1132–L1237）

### 7.1 前置检查

- `authenticated` 必须为真；`otaInProgress` 必须为假；firmware 非空（L853–L861）。**无 battery 电量阈值检查**——本文件及 Catalog/KeyStore 均无任何电量读取或阈值（上游 NinebotDebug 的 >10% 阈值在此实现中不存在，移植不要自行添加以免行为不一致；如产品需要应在 UI 层另加）。也无固件格式/型号校验（校验在调用方选文件时做）。
- 置 `otaInProgress=true`，独立线程执行；开始前 `boostConnectionForOta`：请求 CONNECTION_PRIORITY_HIGH + 2M PHY（API≥26），若 priority 请求成功睡 120 ms（OTA_PRIORITY_SETTLE_MS）等连接参数生效（L1058–L1101）；结束（成功或失败）恢复 BALANCED 优先级、`otaInProgress=false`（L872–L875）。iOS 无对应 API（连接参数由系统/外设协商），跳过即可，但保留 120 ms settle 无害。

### 7.2 分片规划（L1119–L1137）

- 模式选择：`negotiatedMtu >= 240`（DIS_FAST_MIN_MTU，= 224+13 Enc2+3 ATT）→ 快速模式单包数据上限 **224** 字节；否则标准模式 **128** 字节（DIS_IAP_LENGTH / DIS_IAP_FAST_LENGTH，L62–L65）。
- **扇区对齐**：按 4096 字节 Flash 扇区切分，任何一包不得跨扇区边界：`len = min(maxChunk, 4096 - (offset % 4096), remaining)`（planDisChunks L1119–L1130）。快速模式下每扇区 = 18×224 + 64，即扇区尾出现 64 字节短包；标准模式 128 整除 4096，无短包（除文件尾）。
- **尾包补零**：仅标准模式下，最后一包不足 128 字节时补 0 到 128（L1167–L1169）；快速模式短包（扇区尾 64、文件尾任意）**不补零**，按实际长度发送。
- 包数 packetCount = 分片数（快速模式下 > ceil(size/224)）。

### 7.3 IAP BEGIN（L1144–L1157）

明文帧：`5A A5 04 3E 01 07 00 ‖ sizeLE32`，即 board=DIS(0x01)、cmd=IAP_BEGIN(7)、index=0、data=固件总长小端 4 字节。**DIS begin 不带 MD5**（与 TFT 不同）。
等响应，超时 **3000 ms**（DIS_BEGIN_TIMEOUT_MS）；响应 status（frame[6]）须为 0，否则抛错（requireIapSuccess L1327–L1335）。BEGIN 响应其余内容不解析（无断点续传）。

### 7.4 IAP WRITE 逐包（L1162–L1208）

每包明文帧：`5A A5 len 3E 01 08 idx ‖ chunk[len]`，idx = `packetIndex & 0xFF`（包序号低字节，>255 包回绕）。**每包都等响应**（sendBoardIapAndWait），超时 **5000 ms**/包（DIS_WRITE_TIMEOUT_MS）。响应匹配见 §9.2（minimumAckIndex=-1，即不校验响应内索引）。
- status==0：成功，retryCount 清零，下一包。
- status==5：设备请求重传——同一包重发，最多连续重试 3 次（retryCount<3 时 packetIndex-- 重走本包；第 4 次仍 5 则落入失败分支）（L1181–L1189）。
- 其他 status：立即抛错终止 OTA。
- 包间无额外 sleep（节奏由每包等 ACK 决定）。
- 进度回调：`percent=min(99, completed*100/packetCount)`；当 percent 变化、或最后一包、或距上次回调 ≥120 ms（DIS_PROGRESS_MIN_INTERVAL_MS）时回调 `onProgress(percent, completed, packetCount)`（L1198–L1207）。

### 7.5 IAP CRC 与 RESET（L1210–L1237）

- 校验值 `crc = calculateIapCrc(firmware)`：**不是 CRC**，是全文件字节和取反：`~Σ(byte & 0xFF)`，32 位 int（L1344–L1350）。对原始固件计算（不含补零）。
- CRC 帧明文：`5A A5 04 3E 01 09 00 ‖ crcLE32`（cmd=9，index=0），等响应超时 **5000 ms**，status 须 0。
- RESET 帧明文：`5A A5 00 3E 01 0A 00`（cmd=10，len=0），**不等响应**（sendBoardIapNoWait，GATT 写回调最多等 250 ms），随后睡 **1500 ms**（IAP_RESET_SETTLE_MS），回调 `onProgress(100, packetCount, packetCount)` 与完成 stage。RESET 后蓝牙可能断开，属预期。

---

## 8. TFT OTA 完整流程（startTftOta L882–L913，runTftOta L915–L1056）

前置检查、boost/restore 与 DIS 相同（L886–L894）。board=TFT(0x23)。

### 8.1 IAP BEGIN（L916–L958）

- beginPayload 20 字节：`sizeLE32 ‖ MD5(firmware)[16]`（L919–L923）。帧明文：`5A A5 14 3E 23 07 00 ‖ payload`。stage 文案提到 `trans_mode=5`，但帧内无此字段（仅日志）。
- 等响应超时 **5000 ms**（TFT_BEGIN_TIMEOUT_MS），status(frame[6]) 须 0。
- 解析 BEGIN 响应数据 `beginData = frame[7..]`（iapPayload L1337–L1342）：
  - `newProtocol = beginData.length >= 3`；
  - `responsePacketCount = newProtocol ? u16LE(beginData[1..3]) : 0`——设备要求「每 N 包回一次 ACK」；
  - 断点续传：`newProtocol && beginData.length>=7 && (beginData[6]&0x80)==0` 时 `resumeIndex = i32LE(beginData[3..7])`，起始包 `packetIndex = resumeIndex>0 ? resumeIndex+1 : 0`（resumeIndex 语义=设备已收到的最后一包序号）；packetIndex 越界（<0 或 >packetCount）抛错（L939–L953）。beginData[0]、beginData[6] 低 7 位未使用。

### 8.2 IAP WRITE 分片与 ACK 策略（L947–L1031）

- 分片固定 **128 字节**（TFT_IAP_LENGTH），无扇区对齐，尾包按实际长度**不补零**。packetCount=ceil(size/128)。
- 是否等 ACK（needResponse）：旧协议（!newProtocol）或 responsePacketCount==0 → **每包等**；新协议 → 仅当 `(packetIndex+1) % responsePacketCount == 0` 或最后一包时等（L966–L969）。
- index 字段：旧协议 `packetIndex & 0xFF`；新协议 `responsePacketCount>0 ? packetIndex % responsePacketCount : 0`（组内序号）（L970–L972）。
- 等 ACK 的包：超时 **5000 ms**（TFT_WRITE_TIMEOUT_MS）；ACK 匹配带 minimumAckIndex：新协议且 responsePacketCount>0 时为 `max(0, packetIndex-responsePacketCount+1)`，否则 =packetIndex（L977–L988，匹配规则 §9.2）。响应 status=frame[6]；响应数据 ≥4 字节时 `acknowledgedIndex = i32LE(data[0..4])`（设备确认收到的包序号）。
- 不等 ACK 的包：sendBoardIapNoWait（GATT 写回调最多等 250 ms，§9.3），ackStatus 视为 0。
- status==5（请求重传）且 retryCount<3：retryCount++，`packetIndex = acknowledgedIndex 合法 ? acknowledgedIndex+1 : packetIndex+1`，从该包继续（L1003–L1013）；注意此分支不回调进度、不 sleep。status 非 0 非 5（或重试耗尽仍 5）→ 抛错终止。
- 成功后 retryCount=0、packetIndex++；进度 `percent=min(99, packetIndex*100/packetCount)`，percent 变化或最后一包时回调（无 120 ms 节流）（L1021–L1027）；**每包后睡 10 ms**（TFT_SMALL_PACKET_INTERVAL_MS，最后一包后不睡）（L1028–L1030）——包括等 ACK 的包。

### 8.3 CRC 与 RESET（L1033–L1056）

与 DIS 相同：crc=~字节和，帧 `5A A5 04 3E 23 09 00 ‖ crcLE32`，超时 5000 ms，status 须 0；RESET 帧 `5A A5 00 3E 23 0A 00` 不等响应，睡 1500 ms，进度 100。

### 8.4 DIS / TFT 对比速查

| 项 | DIS (board 0x01) | TFT (board 0x23) |
|---|---|---|
| BEGIN data | sizeLE32（4B） | sizeLE32 + MD5（20B） |
| BEGIN 超时 | 3000 ms | 5000 ms |
| 分片 | 128 或 224（MTU≥240），4096 扇区对齐 | 固定 128，无对齐 |
| 尾包补零 | 标准模式补到 128；快速不补 | 不补 |
| ACK 策略 | 每包等，5000 ms | 按 responsePacketCount 分组等，5000 ms |
| index 字段 | packetIndex & 0xFF | 旧: &0xFF；新: packetIndex % responsePacketCount |
| 断点续传 | 无 | BEGIN 响应 resumeIndex |
| 包间 sleep | 无 | 10 ms |
| 重传 | status 5，最多 3 次，同包重发 | status 5，最多 3 次，从 acknowledgedIndex+1 继续 |
| CRC/RESET | ~字节和 LE32 / cmd10 不等响应 + 睡 1500 ms | 同左 |

---

## 9. 普通命令发送 / 响应匹配 / 超时策略

### 9.1 单飞模型与忙碌标志

- 全局至多一个 pending 请求：`newPending` 时若已有 pending 抛错「上一条 BLE 请求尚未完成」（L1611–L1613）；gatt 为空或 scheduler 已关也抛错（L1608–L1610）。
- `otaInProgress` 是「长操作互斥锁」：OTA、灯效、诊断、RGB 等所有业务方法共用——任一进行中，其余立即失败（各方法入口检查，如 L189–L200、L367–L371）。移植时用一个串行队列/actor + busy 标志等价实现；注意 setHandleRgbColors 额外单独检查 pending。
- 每个业务方法在独立守护线程跑阻塞等待（future.get()），iOS 用 async 串行执行等价。

### 9.2 响应匹配（Pending 谓词，L2057–L2077、L1840–L1846）

- Pending 含：谓词、initial 标志、所属连接（gatt 实例）、future、超时任务、interim 回调、requestCounter（记录发送 counter 但**匹配时不使用**）、ignoreMacMismatch。
- 收到帧解密+校验后：谓词匹配 → 清 pending、取消超时、future 完成（传明文帧）；不匹配且有 interim → 交 interim（如 pair 的 frame[6]==0 提示）；否则静默丢弃、继续等（不报错）。
- IAP ACK 谓词（sendBoardIapAndWait L1248–L1256）：`len>=7 && frame[3]==boardId && frame[4]==0x3E && frame[5]∈[7,11] && isMatchingIapAck`。注意**不要求 ACK 命令与请求命令相同**（发 BEGIN 回 WRITE 的 ACK 也算数），只要求在 IAP 命令段内。
- isMatchingIapAck（L1317–L1325）：minimumAckIndex<0（DIS 全部、BEGIN/CRC）→ 恒真；或 status(frame[6])!=0 → 恒真（错误状态立即交付上层处理）；或帧长 <11 → 真；否则要求响应数据 i32LE(frame[7..11]) >= minimumAckIndex（过滤 TFT 分组 ACK 中过期的旧 ACK）。

### 9.3 发送路径与 GATT 写等待（L1635–L1744）

- `sendEncryptedRequest(plain, pending)`：校验 pending 仍是当前请求、future 未完成、连接未变，取 counter 加密后写（L1649–L1660），GATT 回调等待上限 1500 ms。
- `sendEncryptedNoWait(plain[, waitMs])`：默认 1500 ms；IAP noWait 与 RGB 传 250 ms（IAP_GATT_CALLBACK_WAIT_MS，L76）。
- writeWire 等待语义（L1694–L1722）：写之前先等上一次写的回调（writeInProgress 清除）最多 effectiveWaitMs；effectiveWaitMs = with-response 时 = callbackWaitMs；without-response 时 = min(callbackWaitMs, 250)，且若曾发现控制器不回调 without-response 写（assumeNoResponseCallbacksMissing）则 =0 不等。等待超时后**照常发送**并把 writeInProgress 强行清掉（L1718–L1722）——即 GATT 层等待是「尽力串行化」，不是硬同步。Android 拒绝写（writeCharacteristic 返回 false）→ 抛错（L1734–L1737）。
- iOS 等价：withResponse 用 `didWriteValueFor` 回调串行化；withoutResponse 用 canSendWriteWithoutResponse 流控。二者都不应阻塞业务超时计时（业务超时从 newPending 注册时起算，见 §9.4）。

### 9.4 超时策略（newPending L1598–L1633）

- 超时在 **newPending 注册时**就开始计时（先注册 pending、后发送），到时若 pending 仍是该请求则触发。
- 两种超时后果，由 disconnectOnTimeout 决定（3 参版默认 **true**）：
  - `true`（默认）：断开整个蓝牙连接，future 以 TimeoutException 失败，回调 onDisconnected。适用于：precomm(6000)、pair(60000)、authenticate(6000)、IAP 全部（DIS 3000/5000/5000、TFT 5000/5000/5000）、lighting/throttle/PBreath（5000）、powerDiagnostic/powerPeak（2000）、throttleInputs（5000）。
  - `false`（保连接）：仅清 pending、future 超时失败。适用于：displayCap（2000）、profileISpeed（3000）、tftWifiInfo（3500/3500/2500）。
- 即 OTA 中任一 ACK 超时 = 断开连接 + OTA 失败，无自动重连/续传（TFT 断点续传只在重新 BEGIN 时由设备告知）。
- 断开处理（L1395–L1408）：authenticated=false、otaInProgress=false、关 GATT、清缓冲、pending 以错误完成、回调 onDisconnected。GATT 意外断开同样走此路（L1931–L1932）；任何 handleNotification 异常（MAC 失败、长度不一致）→ fail() 断开（L1808–L1810、L1873–L1876）。

### 9.5 失败处理汇总

- OTA 任一步抛错 → future 异常完成、恢复连接优先级、otaInProgress=false，**不发任何中止帧**，连接保持（除非超时断开型，见上）。设备侧靠 BEGIN 重新开始（TFT 可续传，DIS 从头）。
- status 语义：0=成功，5=请求重传（最多 3 次），其他=致命错误。BEGIN/CRC 的 status 非 0 直接抛错（不重试）。

---

## 10. 常量速查表

| 常量 | 值 | 行号 |
|---|---|---|
| counter 起始 | 2（每次 establish/login/pair 重置；pair 中段切换不重置） | L124, L146, L458, L479 |
| MTU 请求 | 517；初始假定 23 | L1925, L130 |
| DIS 分片 | 128 / 224（MTU≥240），扇区 4096 | L62–L65 |
| TFT 分片 | 128，包间 10 ms | L66–L67 |
| DIS 超时 BEGIN/WRITE/CRC | 3000 / 5000 / 5000 ms | L70–L72 |
| TFT 超时 BEGIN/WRITE/CRC | 5000 / 5000 / 5000 ms | L73–L75 |
| precomm / authenticate 超时 | 6000 / 6000 ms | L1420, L1577 |
| pair 确认超时 | 60000 ms；预热帧 3×510 ms | L1530, L1503 |
| IAP GATT 回调等待 | 250 ms | L76 |
| RESET 后 settle | 1500 ms | L77 |
| OTA priority settle | 120 ms | L69 |
| DIS 进度节流 | 120 ms | L68 |
| RGB 两写间隔 | 120 ms | L78 |
| 重传上限 | 3 次（status=5） | L1181, L1003 |
| IAP 校验 | `~Σbytes`（非 CRC），LE32 | L1344–L1350 |
| 车型表 | 仅 `0WDA → MzMIX 2024` | Catalog:22 |

## 11. iOS 移植要点清单

1. CoreBluetooth：扫描按广播名过滤（§2），连接后发现两套服务 UUID（§1），订阅 RX，写 TX；用 `maximumWriteValueLength` 判定 DIS 224 模式（≥237）。
2. 流式拼帧（len+13）+ Encryption2（AES 单块 ECB + SHA1，§4）须逐字节复刻，尤其：counter 大端在尾、收发共用 counter 空间、nonce 布局、MAC 的 0x59/0x01 块头。
3. 发送帧与响应帧 board/BT 字节序相反（§3），谓词按响应布局写。
4. 单飞 pending + busy 互斥 + 超时断开/保连接两种策略（§9）等价移植；OTA 超时即断开。
5. 配对密钥存 Keychain，以 SN 为键（§5.5）。
6. 无电量阈值、无固件格式校验在客户端内（§7.1）；如需，放在 UI 层并明确标注为新增行为。
