# DEX 逆向学习记录

> 仅供我本人学习 Android 开发、Smali 和 DEX 逆向使用，不是用于帮助别人逃避打卡；请勿将下面的代码用于实际考勤或任何违规用途。非官方项目，与福州大学、高德地图无关。

本目录记录的是“智汇福大 1.17.4”中与定位相关的 DEX 层关键代码，基于 apktool 反编译后的 smali。下面这些类名是这份 APK 的混淆名，其他版本不保证一致。文档中不包含真实的高德 API Key。

## 定位数据流

App 是 Flutter 应用，定位逻辑在 Android 原生插件中：

```text
d/a（Flutter 插件入口）
  -> d/b（实现 AMapLocationListener，持有 AMapLocationClient）
  -> onLocationChanged(AMapLocation)
  -> d/c.a(AMapLocation)，转成 Map
  -> MethodChannel.Result.success(Map)
  -> Flutter 页面
```

关键类：

| 类 | 作用 |
| --- | --- |
| `d/a` | Flutter 插件入口，处理 MethodChannel 调用 |
| `d/b` | 封装高德定位客户端，实现 `AMapLocationListener` |
| `d/c` | 把 `AMapLocation` 转换成 `Map<String,Object>` |
| `com.amap.api.location.AMapLocationClient` | 高德定位客户端 |
| `com.amap.api.location.AMapLocationClientOption` | 定位配置与静态 API Key 字段 |

## 1. 定位回调 hook

文件：`smali/d/b.smali`

入口方法：

```smali
.method public onLocationChanged(Lcom/amap/api/location/AMapLocation;)V
```

方法先确认插件回调对象存在，然后在 `:cond_0` 处处理定位对象。定位输出是在调用 `Ld/c;->a(Lcom/amap/api/location/AMapLocation;)Ljava/util/Map;` 之前被覆盖的：

```smali
:cond_0
const-wide v0, 0x40388F10A2A39CD0L    # 24.55884758467147
invoke-virtual {p1, v0, v1}, Lcom/amap/api/location/AMapLocation;->setLatitude(D)V

const-wide v0, 0x405DA5A4DC04A997L    # 118.58818722205466
invoke-virtual {p1, v0, v1}, Lcom/amap/api/location/AMapLocation;->setLongitude(D)V
```

这里没有修改高德 SDK 的 `AMapLocationClientOption` 或定位请求参数，而是修改 SDK 回调给出的 `AMapLocation` 对象本身的字段。完整的 `onLocationChanged` 方法片段见 [onLocationChanged.smali](onLocationChanged.smali)。

随后仍使用原有的：

```smali
invoke-static {p1}, Ld/c;->a(Lcom/amap/api/location/AMapLocation;)Ljava/util/Map;
```

把对象转换成 Map。`d/c.a` 内部会调用 `getLatitude()`、`getLongitude()` 以及 `getProvince()`、`getCity()`、`getAddress()` 等 getter，所以只要在转换前改完字段，返回值就是修改后的值。

## 2. API Key 注入点

高德 SDK 的定位、地图和服务模块都有 `setApiKey` 入口。为了让重打包后的 App 使用本地测试 Key，在 DEX 中把以下入口的 Key 参数或静态默认值替换成了本地测试 Key：

- `AMapLocationClient.setApiKey`
- `AMapLocationClientOption.<clinit>` 中的静态字段 `a`
- `MapsInitializer.setApiKey`
- `ServiceSettings.setApiKey`
- 插件入口 `d/a.d(Map)`，在插件调用流程里强制调用 `AMapLocationClient.setApiKey`

关键代码与各入口说明见 [key-injection.md](key-injection.md)。文档里统一用 `<YOUR_AMAP_KEY>` 占位，不包含实际 Key。

## 3. 转换 Map

`d/c.a(AMapLocation)` 会把定位对象展开成 Flutter 可读的 Map。除了经纬度，还包括 `country`、`province`、`city`、`district`、`street`、`streetNumber`、`cityCode`、`adCode`、`address` 和 `description` 等字段；这些字段都是通过 `AMapLocation` 的 getter 读取的。

所以修改顺序必须是：

1. SDK 回调进入 `d/b.onLocationChanged`。
2. 在调用 `d/c.a(...)` 之前设置 `AMapLocation` 的输出字段。
3. 再调用 `d/c.a(...)`，让 Map 读取修改后的值。

## 4. 定位与重打包命令

以下命令用于学习分析，不包含签名密钥和口令：

```bash
# 反编译 APK
apktool d app.apk -o decoded

# 搜索定位回调
grep -R "onLocationChanged" decoded/smali*

# 组装未签名 APK
apktool b decoded -o patched-unsigned.apk

# 对齐
zipalign -p -f 4 patched-unsigned.apk patched-aligned.apk

# 使用自己的测试证书签名
apksigner sign --ks my-test.keystore --out patched.apk patched-aligned.apk
apksigner verify --print-certs patched.apk
```

也可以用 JADX 或 apktool 配合查看 Java 近似代码和 smali。Flutter 的 Dart AOT 部分不在这些 DEX 中，本记录只涉及 Android 原生插件这一层。

## 5. 注意

- 定位输出被固定后，会影响 App 中所有依赖定位的功能，只应在测试设备上验证。
- 公开仓库中不要提交真实 API Key、账号 Cookie 或其他个人数据；如果测试 Key 已经进入公开 APK，应按已泄露处理并更换。
- 代码和 APK 仅供学习 Android 开发与逆向调试，不得用于实际考勤、代签或任何违规用途。
