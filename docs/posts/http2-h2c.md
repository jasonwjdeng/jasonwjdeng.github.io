---
title: 浅谈 HTTP 协议：聊聊 HTTP/2 明文传输 h2c
series: 浅谈 HTTP
order: 5
date: 2024-04-17
---

# 浅谈 HTTP 协议：聊聊 HTTP/2 明文传输 h2c

---
date: 2024-04-17
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

之前水哥有文章介绍了 HTTP/2《[浅谈 HTTP 协议：HTTP/2 和 HTTP/3](http-1-0-1-1-2-3.md)》，今天详聊下 **HTTP/2 明文传输**。

先来介绍两个版本标识符 - **h2** 和 **h2c**。

- 当通过 TLS 建立 HTTP/2 加密连接的时候，client 和 server 通过 TLS-ALPN 协商协议版本，这时候用 h2 作为 HTTP/2 的版本标识符。关于 TLS-ALPN 可以回看水哥之前的文章《[浅谈 HTTP 协议：聊聊 HTTP/2 中的 TLS-ALPN](http2-tls-alpn.md)》。
- 当通过 TCP 建立 HTTP/2 明文连接的时候，client 会在请求头中声明“Upgrade: h2c”版本，要求使用 **HTTP/2 cleartext** 方式。

接下来让我们聊聊今天的猪脚 - **h2c 即 HTTP/2 cleartext**。

继续发扬水哥**“动手不动口”（talk is cheap）**的传统，先来做个实验：

用 curl 发送一个简单的 HTTP Get 请求给服务器，声明 client 用 HTTP/2 协议。因为要建立明文连接，所以请注意 url 这里使用了 “**http**”：

```bash
curl --http2 -s -v http://nghttp2.org/httpbin/get

*   Trying 139.162.123.134:80...
* TCP_NODELAY set
*   Trying 2400:8902::f03c:91ff:fe69:a454:80...
* TCP_NODELAY set
* Immediate connect fail for 2400:8902::f03c:91ff:fe69:a454: Network is unreachable
* Connected to nghttp2.org (139.162.123.134) port 80 (#0)
> GET /httpbin/get HTTP/1.1
> Host: nghttp2.org
> User-Agent: curl/7.68.0
> Accept: */*
> Connection: Upgrade, HTTP2-Settings
> Upgrade: h2c
> HTTP2-Settings: AAMAAABkAARAAAAAAAIAAAAA
> 
* Mark bundle as not supporting multiuse
< HTTP/1.1 101 Switching Protocols
< Connection: Upgrade
< Upgrade: h2c
* Received 101
* Using HTTP2, server supports multi-use
* Connection state changed (HTTP/2 confirmed)
* Copying HTTP/2 data in stream buffer to connection buffer after upgrade: len=482
* Connection state changed (MAX_CONCURRENT_STREAMS == 100)!
< HTTP/2 200 
< date: Fri, 12 Apr 2024 10:44:07 GMT
< content-type: application/json
< content-length: 195
< access-control-allow-origin: *
< access-control-allow-credentials: true
< x-backend-header-rtt: 0.003187
< server: nghttpx
< alt-svc: h3=":443"; ma=3600, h3-29=":443"; ma=3600
< via: 1.1 nghttpx
< x-frame-options: SAMEORIGIN
< x-xss-protection: 1; mode=block
< x-content-type-options: nosniff
< 
{
  "args": {}, 
  "headers": {
    "Accept": "*/*", 
    "Host": "nghttp2.org", 
    "User-Agent": "curl/7.68.0"
  }, 
  "origin": "xxx.xxx.xxx.xxx", 
  "url": "http://nghttp2.org/httpbin/get"
}
* Connection #0 to host nghttp2.org left intact
```

请留意 9，13-15 行：client 其实是发送一个 HTTP/1.1 的请求，但是声明要升级协议到 h2c。

18-20 行：服务器返回一个状态码为 101 的响应，接受升级协议到 h2c。客户端准备接收服务器的 HTTP/2 响应。（这里如果服务器不支持 HTTP/2，就直接返回 HTTP/1.1 的响应，而不是 101。）

26-49 行：是 client 收到的 HTTP/2 响应。

看 tcpdump 抓的包：

![](../assets/http2-h2c-1.png)

留意 35：服务器响应是 HTTP/2 明文的。

![](../assets/http2-h2c-2.png)

再来回看 17：client 发送请求的时候会带上一个 HTTP2-Settings 的 header。

![](../assets/http2-h2c-3.png)

再看看 21：服务器返回的 101 响应里头也带上一个 Settings，但是已经是 HTTP/2 二进制数据了。

![](../assets/http2-h2c-4.png)

有趣的 23：看，这里有Magic！！

**“搞咩‘咩直’啊，大卫高柏菲啊？（啥魔术，刘谦来了？）”**

其实 Magic 是 HTTP/2 协议规定的 client 收到 101 响应之后必须发送的一个包，值是一个常数。接着 client 会根据 HTTP/2 协议发送SETTINGS 包（25，26，29）去跟 server 协商一些传输参数。

![](../assets/http2-h2c-5.png)

好了，到这 h2c 算是讲完了。如有错漏，欢迎私信水哥批评指正哈，谢谢~

参考资料：

https://httpwg.org/specs/rfc7540.html#ConnectionHeader

https://httpwg.org/specs/rfc7230.html#header.upgrade

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请**关注**我（**码农水哥**），一起探索技术深度，享受敏捷之美。
