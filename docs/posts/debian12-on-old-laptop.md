---
title: 复活老笔记本：Debian Linux安装记——在32位架构CPU的十五年历史的老笔记本安装Debian12
date: 2024-05-06
---

# 复活老笔记本：Debian Linux安装记——在32位架构CPU的十五年历史的老笔记本安装Debian12

---
date: 2024-05-06
---

事情是这样的，水哥有一台 2009 年买的笔记本，当时是因为硬盘有点问题，而且有了 MacBook 这个新欢，所以一直被放在角落吃尘。今年五一假期期间，水哥心血来潮，决定给这台老笔记本一个新的生命——安装Linux操作系统，将其变成一个上网本，因此就有了下面发生的一系列事情了。

水哥上网搜了一下，现在还在支持 32 位架构 cpu 的 linux 版本，名气最大的就是 Debian 了。Debian 不单止出名性能稳定，是各大下游发行版的母版，最出名当属 Ubuntu。所以水哥决定安装Debian的最新版本——12.5。

## **下载和准备安装介质**

首先去下载 Debian 12.5 光盘镜像。

访问 Debian 官网的下载网址： https://www.debian.org/releases/stable/debian-installer/

我选择的是用 bt 下载 DVD 完整映像，打算用 U盘启动安装。![](../assets/debian12-on-old-laptop-1.png)

下载了 DVD 镜像就可以制作启动光盘了。先插入水哥在抽屉底找到的一个陈年 U 盘，大概 16G, 够用了。然后，在 macbook 上敲了如下命令，查看 U盘信息：

```plain
diskutil list
```

显示的是 /dev/disk2,接下来去 unmount 这个 U盘，准备写入 DVD 镜像：

```plain
diskutil unmountDisk /dev/disk2
```

用下面的命令将 Debian 安装 DVD 镜像写入刚才 unmount 的 U盘内（**警告，U 盘的内容将会被清空**）：

```plain
sudo dd if=/Users/shuige/Downloads/debian-12.5.0-i386-DVD-1.iso/debian-12.5.0-i386-DVD-1.iso of=/dev/disk2 bs=16m status=progress oflag=sync
```

等一段时间之后有下面的输出，写入 U盘完毕：

```plain
  3992977408 bytes (3993 MB, 3808 MiB) transferred 2874.622s, 1389 kB/s
238+0 records in
238+0 records out
3992977408 bytes transferred in 2874.639462 secs (1389036 bytes/sec)
```

这里水哥等了快一个小时，原因是这个旧 U盘的写速度实在是太差了，大家最好用个好点的 U盘。

最后用下面的命令弹出 U盘：

```plain
diskutil eject /dev/disk2
```

## 安装 Debian

在旧笔记本插入 U 盘，启动电脑用 U 盘引导，开始安装。

基本上就是一路点继续，只是在安装无线网卡这里卡住了，我点了否，先跳过安装无线网卡驱动，点继续安装 Debian,打算等装完系统后回过头来装无线网卡驱动。![](../assets/debian12-on-old-laptop-2.png)接下来的安装基本都很顺利，桌面系统我选择了 LXDE,力求性能要求低，能上网写写文章就好了。

安装完成了就移除 U盘，重启电脑。这时候我的笔记本其实是可以用有线网卡上网的，但是我也懒得去找网线了，直接到下一步去离线安装无线网卡驱动。如果有网络情况下可以参考：https://wiki.debian.org/bcm43xx#b43-b43legacy.这样就可以跳过下面的步骤了。

## 离线安装无线网卡驱动

上面讲了安装 Debian 的时候报错：

**缺失的固件文件：b43-open/ucode15.fw 和 b43/ucode15.fw**

水哥找了一阵，网上能真正解决离线安装的方法还真不多，后来在一个论坛找到答案，我放到参考资料，大家有兴趣可以看看。水哥下面的步骤参考原帖做了整理，大家可以跟着做就可以了。

首先看下网卡型号：

```plain
lspci -nn | grep -i network
0e:00.0 Network controller [0280]: Broadcom Inc. and subsidiaries BCM4312 802.11b/g LP-PHY [14e4:4315] (rev 01)
```

然后在一台能上网的机器去这个网址下载安装 b43-fwcutter：

https://packages.debian.org/bookworm/b43-fwcutter

水哥当时下载的文件是 b43-fwcutter_019-8_i386.deb

再去这个网址下载网卡驱动：

http://www.lwfinger.com/b43-firmware/

水哥下载的文件是这个版本 broadcom-wl-6.30.163.46.tar.bz2

拷贝上述两个文件到安装 Debian 的机器。

接下来在 Debian 安装 b43-fwcutter：

```plain
sudo apt install b43-fwcutter_019-8_i386.deb
```

接着解压 broadcom-wl-6.30.163.46.tar.bz2 得到文件 broadcom-wl-6.30.163.46.wl_apsta.o

然后通过这个命令安装无线网卡驱动：

```plain
b43-fwcutter -w /lib/firmware broadcom-wl-6.30.163.46.wl_apsta.o
```

最后重启电脑。

## 新系统的体验

用 neofetch 看下系统信息：

![](../assets/debian12-on-old-laptop-3.png)

开机后资源利用率也是比较低的。![](../assets/debian12-on-old-laptop-4.png)

但是开了浏览器之后，过一段时间 cpu 风扇会发一阵癫，内存会吃到 1.5g，估计也是内存不足的问题。下面打算花二十几块钱去淘两条 2g 内存升级一下就可以解决问题了。

参考资料：

https://zhuanlan.zhihu.com/p/617359962

https://www.debian.org/CD/faq/index.en.html#write-usb

https://www.debian.org/releases/stable/i386/

https://forums.debian.net/viewtopic.php?t=115650
