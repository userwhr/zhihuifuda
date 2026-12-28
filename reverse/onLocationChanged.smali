# 来源：智汇福大 1.17.4 的 smali/d/b.smali
# 仅展示 onLocationChanged 方法片段，不能单独编译。
# 仅供 Android DEX/Smali 逆向学习使用。
# 关键：在 Ld/c;->a(...) 转换成 Map 之前，覆盖 AMapLocation 的输出字段。

.method public onLocationChanged(Lcom/amap/api/location/AMapLocation;)V
    .locals 3

    iget-object v0, p0, Ld/b;->d:Lio/flutter/plugin/common/e$b;

    if-nez v0, :cond_0

    return-void

    :cond_0
    const-wide v0, 0x40388F10A2A39CD0L

    invoke-virtual {p1, v0, v1}, Lcom/amap/api/location/AMapLocation;->setLatitude(D)V

    const-wide v0, 0x405DA5A4DC04A997L

    invoke-virtual {p1, v0, v1}, Lcom/amap/api/location/AMapLocation;->setLongitude(D)V

    const-string v0, "中国"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setCountry(Ljava/lang/String;)V

    const-string v0, "福建省"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setProvince(Ljava/lang/String;)V

    const-string v0, "泉州市"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setCity(Ljava/lang/String;)V

    const-string v0, "晋江市"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setDistrict(Ljava/lang/String;)V

    const-string v0, "水城路"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setStreet(Ljava/lang/String;)V

    const-string v0, ""

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setNumber(Ljava/lang/String;)V

    const-string v0, "0595"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setCityCode(Ljava/lang/String;)V

    const-string v0, "350582"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setAdCode(Ljava/lang/String;)V

    const-string v0, "福建省泉州市晋江市水城路靠近福州大学(晋江校区)"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setAddress(Ljava/lang/String;)V

    const-string v0, "靠近福州大学(晋江校区)"

    invoke-virtual {p1, v0}, Lcom/amap/api/location/AMapLocation;->setDescription(Ljava/lang/String;)V

    invoke-static {p1}, Ld/c;->a(Lcom/amap/api/location/AMapLocation;)Ljava/util/Map;

    move-result-object p1

    iget-object v0, p0, Ld/b;->e:Ljava/lang/String;

    const-string v1, "pluginKey"

    invoke-interface {p1, v1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    iget-object v0, p0, Ld/b;->d:Lio/flutter/plugin/common/e$b;

    invoke-interface {v0, p1}, Lio/flutter/plugin/common/e$b;->success(Ljava/lang/Object;)V

    return-void
.end method
