---
title: 浅谈 TCP 协议：TCP 初步认识
series: 浅谈 TCP
order: 1
date: 2024-04-09
---

# 浅谈 TCP 协议：TCP 初步认识

---
date: 2024-04-09
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

之前一篇讲 HTTP 的文章里面提到水哥会写关于 TCP 的文章，水哥当然说话算数啦~

按照惯例还是先从概念入手，水哥一向秉承KISS 原则（**好了，我又挖了个坑，水哥会好好写一篇纯纯的技术文教你 KISS）**，本文也不会长篇大论，能让大家碎片时间掌握点技术概念，刷少几个短视频，哈哈~

无论是像水哥这样的大学科班出身还是半路出家，当个 software developer 的话，不可能不去学习计算机网络的。各大教材通常开篇就讲 OSI 模型：

***OSI模型****，即****开放式通信系统互联参考模型****（****Open System Interconnection Reference Model****），是国际标准化组织（ISO）提出的一个试图使各种计算机在世界范围内互连为网络的标准框架，简称OSI。*

但是 OSI 只是个参考模型，实现起来有点复杂。今天TCP/IP 协议族大行其道，其中一个原因是TCP/IP 模型对 OSI做了适当简化，由7层简化到4层。TCP/IP 4层跟 OSI 7层的对标关系如下：

**OSI 7层模型 vs TCP/IP 4层模型**

|  |  |
| --- | --- |
| OSI 7层模型 | TCP/IP 4层模型 |
| 7-application 应用层 | application 应用层 |
| 6-presentation 展现层 |
| 5-session 会话层 |
| 4-transport 传输层 | transport 传输层 |
| 3-network 网络层 | internet 网际层 |
| 2-data link 数据链路层 | network access 网络接入层 |
| 1-physical 物理层 |

TCP/IP 协议族不只包含了 TCP 和 IP 协议。还包括 UDP、ARP、ICMP、IGMP 等协议，所以叫协议族。

TCP 协议是 HTTP 协议的下层基础，我们除了要掌握 HTTP 协议的基本知识，TCP 协议也必须要好好了解一下。

TCP 提供一种**面向连接的**、**可靠的**字节流服务。

TCP 协议是个极其复杂的协议，但我们从他的定义入手展开分析。

要做到“**面向连接**”，TCP 做了什么？对了，**连接管理**，像我们耳熟能详的**三次握手**和**四次挥手**。

怎么做到“**可靠的**”？TCP 用了很多复杂的技术，包括**超时、重传、数据流管理、窗口管理、拥塞控制、keepalive**。

对了，你看到那个 keepalive 是不是有点眼熟？HTTP 不也有个 keep-alive 长连接么？跟 TCP 这玩意有啥关系么？

水哥之前也有点搞不清，后来查了一下资料，发现这两个东东不是一个玩意。

HTTP 的 keep-alive 是个 L7 应用层的东西，针对的是 HTTP 能在一个 TCP 连接里头传输多个请求。这个是要在 HTTP 的客户端和服务器去实现支持的。

TCP 的 keepalive 是个保活机制，是个 L4 网络层的东东，是要操作系统实现支持的。比如 Linux 内核就对 keepalive 有一些的配置参数：

```bash
# sysctl -a | grep keepalive
net.ipv4.tcp_keepalive_intvl = 75
net.ipv4.tcp_keepalive_probes = 9
net.ipv4.tcp_keepalive_time = 7200
```

上面还讲到一堆复杂的技术概念，水哥今天就不继续展开谈了，后续写几篇讲 TCP 协议的好好详述一下，敬请关注哈~

## 参考资料

<http://www.tcpipguide.com/free/index.htm> 推荐阅读！

<https://en.wikipedia.org/wiki/Transmission_Control_Protocol>

<https://en.wikipedia.org/wiki/User_Datagram_Protocol>

<https://tldp.org/HOWTO/TCP-Keepalive-HOWTO/overview.html>

<https://zhuanlan.zhihu.com/p/598303451?utm_id=0>

<https://xiaolincoding.com/network/3_tcp/tcp_interview.html>

<https://xiaolincoding.com/network/3_tcp/tcp_http_keepalive.html>

《TCP/IP 详解，卷 1》（中文版，第一版）

《TCP/IP 详解，卷 1》（英文版，第一版）

《TCP/IP 详解，卷 1》（英文版，第二版）

《图解 TCP/IP》

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我的公众号（**码农水哥：manongshuige**），一起探索技术深度，享受敏捷之美。
