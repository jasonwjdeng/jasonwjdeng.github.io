---
title: 浅谈 TCP 协议：TCP 的连接管理
series: 浅谈 TCP
order: 2
date: 2024-04-13
---

# 浅谈 TCP 协议：TCP 的连接管理

---
date: 2024-04-13
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天讲的《TCP 协议的连接管理》，是**“浅谈TCP系列”**的后续。之前的文章可以看这里：《[浅谈 TCP 协议：TCP 初步认识](tcp-introduction.md)》。

## TCP 状态变迁图

要搞清楚 TCP 对连接的管理，首先要弄明白TCP 的状态变迁图：

![](../assets/tcp-connection-management-1.png)

*图片来源：http://www.tcpipguide.com/free/t_TCPOperationalOverviewandtheTCPFiniteStateMachineF-2.htm*

感谢写《TCP/IP Guide》的这位老哥（1966年生的），把这么复杂的 TCP/IP 协议族讲得深入浅出、图文并茂，还免费放到网上让人阅读，水哥深感佩服和崇敬。

上图中把建立连接、关闭连接、同时打开链接、同时关闭连接，还有连接超时几个场景的状态变迁都画出来了。水哥觉得非常容易理解，也可以节省不少解释的时间。

## 建立连接

首先看**建立连接 - 三****次握手**

![](../assets/tcp-connection-management-2.png)

*图片来源：http://www.tcpipguide.com/free/t_TCPConnectionEstablishmentProcessTheThreeWayHandsh-3.htm*

具体流程如下：

- Server 开启端口侦听来自 Client 的请求，进入 LISTEN 状态；
- Client发送 #1 SYN 包请求建立连接，进入 SYN-SENT 状态；
- Server发送 #2 SYN+ACK 包表示收到 Client请求并申请跟 Client建立连接，进入 SYN-RECEIVED 状态；
- Client发送 #3 ACK 包表示收到 Server请求并准备好发送数据，进入 ESTABLISHED 状态；
- Server收到 #3 ACK 后进入 ESTABLISHED 状态，准备接收 Client 的数据；
- 接下来 Client 和 Server 就可以互相通信了。

Client 和 Server 建立连接的过程进行了三次应答，所以称为“三次握手（three-way-handshake）”。

## 断开连接

接下来看**断开连接 - 四****次挥手**

![](../assets/tcp-connection-management-3.png)

*图片来源：http://www.tcpipguide.com/free/t_TCPConnectionTermination-2.htm*

具体流程如下：

- Client 主动发起关闭连接，发送 #1 FIN 包，进入 FIN-WAIT-1 状态；
- Server 发送 #2 ACK 表示收到并进入 CLOSE-WAIT 状态；
- Client 收到 #2 ACK 后进入 FIN-WAIT-2 状态；
- Server 发送 #1 FIN 表示准备关闭连接，进入 LAST-ACK 状态；
- Client 发送 #2 ACK 表示收到后，进入 TIME-WAIT 状态；
- Server 收到 #2 ACK 关闭连接；
- Client 过了 2MSL 时间就关闭连接。

Client 和 Server 断开连接的过程进行了四次应答（其实是 Client 和 Server 两次的FIN 和 ACK 过程），所以称为“四次挥手（four-way-handshake）”。

好了，今天先讲到这里，大家先消化消化。有些点其实还可以展开讲一下的，但是碍于篇幅太长了，水哥放到以后再讲，敬请关注哈~

## 参考资料

<http://www.tcpipguide.com/free/index.htm> 推荐阅读！

《TCP/IP 详解，卷 1》（中文版，第一版）

《TCP/IP 详解，卷 1》（英文版，第一版）

《TCP/IP 详解，卷 1》（英文版，第二版）

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
