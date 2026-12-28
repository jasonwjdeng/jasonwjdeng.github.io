---
title: 浅谈 TCP 协议：拆解网络数据包
series: 浅谈 TCP
order: 3
date: 2024-04-19
---

# 浅谈 TCP 协议：拆解网络数据包

---
date: 2024-04-19
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天想跟大家聊聊网络数据包。

**前方高能，多图预警，TLDR。**

## 网络数据包 packet

首先说说网络数据包的封装。

软件开发领域常用各种封装，引用一句不知谁人说的话，**犹如“用纸包鸡张鸡包纸包纸包鸡一样”。一层不够用就再包一层。**

下面来看看一个数据包 packet 的封装过程。

![](../assets/tcp-packet-dissection-1.png)

图片来源：http://www.tcpipguide.com/free/t_IPDatagramEncapsulation.htm

发送应用数据 application data 的时候，看图左边，数据被层层封装，直到被网卡发送到网络上，成为一个个二进制位数据。

接收数据的时候，看图右边，数据被层层解包，最终被接收方的应用所读取。

我们着重来看看 L3 和 L4 层的数据包格式，也就是 IP/TCP/UDP 的包格式。

## IP 包 datagram

先来看看 IP 包 datagram，分别有IPv4 和 IPv6 两个不同版本的包。

### IPv4 包：

![](../assets/tcp-packet-dissection-2.png)

图片来源：http://www.tcpipguide.com/free/t_IPDatagramGeneralFormat.htm

数据包分为头部 header和数据 data 两部分。头部 option 部分可选，所以 header 最小20个字节长。

IPv4包有以下 header 字段：

- Version：说明是 IPv4。
- IHL：IP 包的 header 长度，以4个字节为单位，最小就为5。
- TOS：跟 QoS 相关的信息。
- TL：数据包总长度。
- Identification：标识。
- Flags：标志。
- Fragment Offset：分片位移。
- TTL：数据包在网络上的生命周期。
- Protocol：说明是 TCP 还是 UDP （或者其他协议）的类型。
- Header Checksum：头部的校验码。
- Source Address：源 IP 地址。
- Destination Address：目标 IP 地址。

### IPv6 包：

![](../assets/tcp-packet-dissection-3.png)

图片来源：http://www.tcpipguide.com/free/t_IPv6DatagramOverviewandGeneralStructure-2.htm

IPv6 的包除了主头部40个字节外，还有扩展部分，接着就是数据 data。

![](../assets/tcp-packet-dissection-4.png)

图片来源：http://www.tcpipguide.com/free/t_IPv6DatagramMainHeaderFormat.htm

![](../assets/tcp-packet-dissection-5.png)

图片来源：http://www.tcpipguide.com/free/t_IPv6DatagramExtensionHeaders-2.htm

IPv6 包有以下 header 字段：

- Version：说明是 IPv6。
- Traffic Class：流量类型，用来取代 IPv4 的TOS。
- Flow Label：流标签，也是跟 QoS有关的东东。
- Payload Length：是数据包除了 main header 的总长度。
- Next Header：有 extension header 就用来指向下个 header 的位置，否则就是上层包（TCP、UDP）头部的位置。
- Hop Limit：跳数限制，跟 IP 包的生存时间有关。
- Source Address：源 IP 地址。
- Destination Address：目标 IP 地址。

## TCP 包 segment

再来看看TCP 包 segment：

![](../assets/tcp-packet-dissection-6.png)

图片来源：http://www.tcpipguide.com/free/t_TCPMessageSegmentFormat-3.htm

TCP 包也分为头部和数据两部分。头部包含最少20个字节的数据。

TCP 包有以下header 字段：

- Source Port：源端口。
- Destination Port：目标端口。
- Sequence Number：序列号，每个包都有一个对一个的 SN，初始值为 0。
- Acknowledgement Number：确认号，对应要确认的包的序列号。
- Data Offset：数据位移。
- Reserved：保留位。
- Control Bit：控制位。回想一下 TCP 的连接管理《[浅谈 TCP 协议：TCP 的连接管理](tcp-connection-management.md)》，是不是老熟人了。
- Window：数据发送窗口大小。
- Checksum：整个 TCP 包的校验和。
- Urgent Pointer：当控制位为 URG 时用来表示 urgent 包的 seq number。

## UDP 包

最后看看 UDP 包：

![](../assets/tcp-packet-dissection-7.png)

图片来源：http://www.tcpipguide.com/free/t_UDPMessageFormat.htm

UDP 头部就固定死8个字节，包含了源和目标端口，还有数据包长度和校验码信息。

看完那么多包，想必各位大脑都已经快吃撑了，水哥不妨碍各位先去睡个饭后觉觉，消化消化一下。本文讲的内容比较多，如有错漏，欢迎私信水哥批评指正，万分感谢~

## 参考资料

<http://www.tcpipguide.com/free/index.htm> 推荐阅读！

<https://en.wikipedia.org/wiki/Transmission_Control_Protocol>

<https://en.wikipedia.org/wiki/User_Datagram_Protocol>

《TCP/IP 详解，卷 1》（中文版，第一版）

《TCP/IP 详解，卷 1》（英文版，第一版）

《TCP/IP 详解，卷 1》（英文版，第二版）

《图解 TCP/IP》

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨点赞、分享，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略，敬请关注我的公众号（码农水哥：manongshuige），一起探索技术深度，享受敏捷之美。
