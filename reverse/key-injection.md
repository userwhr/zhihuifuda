# 高德 API Key 注入点

> 真实 Key 已从文档中移除，下面统一用 `<YOUR_AMAP_KEY>` 代替。占位符不是有效 Key，直接编译不能运行；请使用你自己的测试 Key，并且不要把真实 Key 提交到公共仓库。

这里的改动都在 DEX/smali 层：不管外部调用方传入什么 Key，相关高德 SDK 的 `setApiKey` 最终都使用同一份本地测试 Key。下面是对应的关键片段。

## 插件入口 d/a

`smali/d/a.smali` 的插件入口方法中，在某个流程里强制刷新定位客户端的 Key：

```smali
.method private d(Ljava/util/Map;)V
    .locals 2

    const-string v0, "<YOUR_AMAP_KEY>"

    invoke-static {v0}, Lcom/amap/api/location/AMapLocationClient;->setApiKey(Ljava/lang/String;)V

    return-void
.end method
```

## AMapLocationClient

SDK 的定位客户端 `setApiKey` 方法直接忽略传入参数，写入本地 Key：

```smali
.method public static setApiKey(Ljava/lang/String;)V
    .locals 2

    const-string p0, "<YOUR_AMAP_KEY>"

    :try_start_0
    sput-object p0, Lcom/amap/api/location/AMapLocationClientOption;->a:Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-void

    :catchall_0
    move-exception p0

    const-string v0, "AMClt"

    const-string v1, "sKey"

    invoke-static {p0, v0, v1}, Lcom/autonavi/aps/amapapi/utils/b;->a(Ljava/lang/Throwable;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method
```

`AMapLocationClientOption` 的静态构造器里也保存了一份默认 Key（字段 `a`）：

```smali
# AMapLocationClientOption.smali — <clinit> 中的相关片段
.method static constructor <clinit>()V
    .locals 2

    # 省略其他初始化

    const-string v0, "<YOUR_AMAP_KEY>"

    sput-object v0, Lcom/amap/api/location/AMapLocationClientOption;->a:Ljava/lang/String;

    # 省略其他初始化

    return-void
.end method
```

## 地图相关入口

`MapsInitializer.setApiKey` 也被改为忽略调用方参数：

```smali
.method public static setApiKey(Ljava/lang/String;)V
    .locals 1

    const-string p0, "<YOUR_AMAP_KEY>"

    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_0

    sget-object v0, Lcom/amap/api/col/3l/ab;->a:Landroid/content/Context;

    invoke-static {v0, p0}, Lcom/amap/api/col/3l/fh;->a(Landroid/content/Context;Ljava/lang/String;)V

    :cond_0
    return-void
.end method
```

## 服务模块入口

`ServiceSettings.setApiKey` 同样被替换为固定 Key：

```smali
.method public setApiKey(Ljava/lang/String;)V
    .locals 0

    const-string p1, "<YOUR_AMAP_KEY>"

    invoke-static {p1}, Lcom/amap/api/col/s/bm;->a(Ljava/lang/String;)V

    return-void
.end method
```

## 注意

- 上面展示的是脱敏后的代码，`<YOUR_AMAP_KEY>` 需要替换成你自己的 Key 才能使用。
- 不要把真实 Key、账号信息或口令放进公开仓库；如果测试 Key 已经打进公开 APK，应视为泄露并更换。
- 仅供学习 Android 开发和逆向调试，不用于实际考勤或任何违规用途。
