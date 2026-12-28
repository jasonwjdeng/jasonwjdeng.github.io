---
title: 浅谈 HTTP 协议：聊聊 HTTP/2 prior knowledge
series: 浅谈 HTTP
order: 6
date: 2024-04-18
---

# 浅谈 HTTP 协议：聊聊 HTTP/2 prior knowledge

---
date: 2024-04-18
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天水哥想聊聊 **HTTP/2prior knowledge**。如果配合上篇《[浅谈 HTTP 协议：聊聊 HTTP/2 明文传输 h2c](http2-h2c.md)》一同服用效果更佳。

不废话，进入正题~

上次讲到，建立 HTTP/2 cleartext 连接的时候，会发送 HTTP/1.1 请求，并带上 header “**Upgrade:h2c**”请求升级协议版本。而服务器会有两种响应：

- 如果服务器支持 HTTP/2 会返回 101 响应。之后 client 才会发送 Magic 开始和 server 协商 HTTP/2 Settings，开启 h2c 的通信。
- 如果服务器不支持 HTTP/2，服务器就直接返回 HTTP/1.x 响应。

但如果 client 已经提早知道服务器是支持 HTTP/2 了，是不是可以跳过协商 upgrade h2c 的步骤，直接发送 HTTP/2 请求呢？

那就用 **HTTP/2 prior knowledge**。前提是 client 和 server 必须同时实现支持 prior knowledge 特性。

来看个实验：

用 curl 发送一个简单的 HTTP Get 请求给服务器，声明 client 用 HTTP/2 prior knowledge 方式。因为要建立明文连接，所以请注意 url 这里使用了 “**http**”：

```bash
curl --http2-prior-knowledge -s -v http://nghttp2.org/httpbin/get
```

看 tcpdump 抓的包：

![](../assets/http2-prior-knowledge-1.png)

13，20-22：TCP 三次握手建立连接（这里 20 是重发 13 的包。关于 TCP 超时重发，水哥另外找时间再讲）。

23：client 立马发送 Magic 去协商 HTTP/2 参数。

24-26：client 发送的 HTTP/2 参数。

31：server 返回的 HTTP/2 响应。

35-36，39-40：TCP 四次挥手关闭连接。

总结，HTTP/2 prior knowledge 省去了 client 跟 server 协商协议版本的过程，减少了请求时间，提升了性能。

以上便是今天的内容，希望大家喜欢~

参考资料：

https://httpwg.org/specs/rfc7540.html#known-http

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
