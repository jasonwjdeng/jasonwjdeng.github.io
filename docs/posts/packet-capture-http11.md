---
title: 抓包分析：HTTP/1.1 请求响应过程
date: 2024-04-13
---

# 抓包分析：HTTP/1.1 请求响应过程

---
date: 2024-04-13
---

本文通过使用 tcpdump 抓包，分析一个简单的 HTTP/1.1 的请求和响应过程。

**实验环境：**

虚拟机 Ubuntu 22.04.3 LTS (Linux vagrant 5.15.0-83-generic)

curl version 7.81.0

tcpdump version 4.99.1

**实验步骤：**

运行以下代码发送一个 HTTP Get 请求到服务器：

```shell
curl -v -s -H 'Connection: close' http://httpbin.org/get
```

用 tcpdump 抓 eth0 的包：

```shell
tcpdump -i eth0 -w test1.pcap
```

用 wireshark 打开 test1.pcap：

![](../assets/packet-capture-http11-1.png)

**结果分析：**

9-12：DNS 对 server 的**域名解析**，返回 server 的 **IP地址**；

13：client 向 server 发送 SYN 建立 TCP 连接；

16：收到 server 发送的 SYN+ACK；

17：向 server 发送 ACK，**实现 TCP 三次握手建立连接**；

18：client 随即发送 HTTP Get 请求，使用的是 **HTTP/1.1 协议**；

19：收到 server 的 ACK，表示 server 已经收到 HTTP 请求；

24：收到 server 返回的 HTTP 响应；

25：client 发送 ACK，表示已经收到 HTTP 响应；

26：client 发送 FIN+ACK，表示已经收到 HTTP 响应并请求关闭连接；

27：收到 server 的 ACK，表示已经收到 client 的关闭连接请求；

32：收到 server 的 FIN+ACK，表示经收到 client 的关闭连接请求并准备关闭连接；

33：client 发送 ACK，表示已经收到 server 的关闭连接请求；

server 收到 33 的 ACK 就会关闭连接，client 等待 2 个 MSL 的时间就会关闭连接，**TCP 四次挥手完成**。

**思考点：**

25-32 的行为跟我之前理解的有点偏差，通常发起关闭连接请求的时候发送的是 FIN，但为什么会把最后一个包的 ACK 也重复发送一遍，变成 FIN+ACK ？

答案原来是因为 ACK 标志位的设置是没有任何成本的，FIN 包（26 和 32）把最后一个 ACK（25 和 27）顺带发多一遍，还可以避免最后一个 ACK 丢失后需要重发的过程。
