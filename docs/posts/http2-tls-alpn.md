---
title: 浅谈 HTTP 协议：聊聊 HTTP/2 中的 TLS-ALPN
series: 浅谈 HTTP
order: 4
date: 2024-04-16
---

# 浅谈 HTTP 协议：聊聊 HTTP/2 中的 TLS-ALPN

---
date: 2024-04-16
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天想跟大家聊聊 HTTP/2 中的 TLS-ALPN。

介绍 TLS-ALPN 之前，先介绍下 TLS。

TLS 全称是 Transport Layer Security，是建立在 TCP 层和 HTTP 层之间的一层安全协议层。

HTTPS 建立 TCP 连接之后，通过 TLS 交换服务器和客户端证书，达到认证服务器端或者客户端的目的。然后是用服务器的公钥来加密客户端的随机秘钥发送给客户端。之后两端通过随机秘钥对称加密信息进行通信。HTTPS 的建立连接详细过程可以看看水哥之前的一篇文章《[浅谈 HTTP 协议：HTTPS - 增强了安全性的 HTTP](https-security.md)》。

下面来介绍 ALPN，ALPN 指的是 TLS 的 Application-Layer Protocol Negotiation。

顾名思义，就是用来协商应用层协议的。对，没听错，在 L4 传输层并且是在 TLS 做这个事情。

起因是因为 client 和 server 两头支持的 HTTP 协议版本可能不一致，需要对此进行协商。大家需要一个时间点去做这个事情。刚好在 HTTPS 要建立连接的时候，需要在 TCP 三次握手后，进行证书的交换。具体是在 Client Hello 和 Server Hello 两个阶段。这时候 ALPN 作为 L4 层 TLS 数据包的扩展字段被利用来做 L7 层协议的协商了。

具体过程是，首先 client 在 Client Hello 阶段把支持的 HTTP 版本发给 server，server 选择自己支持的版本后，通过 Server Hello 告诉给 client。之后大家就通过这个协商的版本进行通信。万一协商不一致，server 会发送一个 “no_application_protocol” 的 TLS alert 给 client，达不成协议也就建立不了连接。

让水哥举个例子~

客户端支持 HTTP/1.1 和 HTTP/2，服务器也是两个都支持，那么大家协商就用最高版本的 HTTP/2 传输了。

如果客户端只支持 HTTP/1.1，服务器既支持 HTTP/1.1 又支持 HTTP/2，那么大家可以协商用 HTTP/1.1 进行通信。

水哥做了个表格：

![](../assets/http2-tls-alpn-1.webp)

- 左边行表头是指服务器支持的三种协议组合。
- 右边列表头是指客户端支持的三种协议的组合。
- 表格数据是指协商的版本，X 表示没有符合的协议，无法通信。

我们来实际的看个例子：

水哥用 curl 发送一个 HTTP 的请求给服务器，指明支持的协议版本是 HTTP/2。

```bash
curl -v -s --http2 https://nghttp2.org/httpbin/get

*   Trying 139.162.123.134:443...
* Connected to nghttp2.org (139.162.123.134) port 443 (#0)
* ALPN, offering h2
* ALPN, offering http/1.1
*  CAfile: /etc/ssl/certs/ca-certificates.crt
*  CApath: /etc/ssl/certs
* TLSv1.0 (OUT), TLS header, Certificate Status (22):
* TLSv1.3 (OUT), TLS handshake, Client hello (1):
* TLSv1.2 (IN), TLS header, Certificate Status (22):
* TLSv1.3 (IN), TLS handshake, Server hello (2):
* TLSv1.2 (IN), TLS header, Finished (20):
* TLSv1.2 (IN), TLS header, Supplemental data (23):
* TLSv1.3 (IN), TLS handshake, Encrypted Extensions (8):
* TLSv1.3 (IN), TLS handshake, Certificate (11):
* TLSv1.3 (IN), TLS handshake, CERT verify (15):
* TLSv1.3 (IN), TLS handshake, Finished (20):
* TLSv1.2 (OUT), TLS header, Finished (20):
* TLSv1.3 (OUT), TLS change cipher, Change cipher spec (1):
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
* TLSv1.3 (OUT), TLS handshake, Finished (20):
* SSL connection using TLSv1.3 / TLS_AES_256_GCM_SHA384
* ALPN, server accepted to use h2
* Server certificate:
*  subject: CN=nghttp2.org
*  start date: Mar 20 00:00:03 2024 GMT
*  expire date: Jun 18 00:00:02 2024 GMT
*  subjectAltName: host "nghttp2.org" matched cert's "nghttp2.org"
*  issuer: C=US; O=Let's Encrypt; CN=R3
*  SSL certificate verify ok.
* Using HTTP2, server supports multiplexing
* Connection state changed (HTTP/2 confirmed)
* Copying HTTP/2 data in stream buffer to connection buffer after upgrade: len=0
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
* Using Stream ID: 1 (easy handle 0x5576acfa1e90)
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
> GET /httpbin/get HTTP/2
> Host: nghttp2.org
> user-agent: curl/7.81.0
> accept: */*
> 
* TLSv1.2 (IN), TLS header, Supplemental data (23):
* TLSv1.3 (IN), TLS handshake, Newsession Ticket (4):
* TLSv1.3 (IN), TLS handshake, Newsession Ticket (4):
* old SSL session ID is stale, removing
* TLSv1.2 (IN), TLS header, Supplemental data (23):
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
* TLSv1.2 (IN), TLS header, Supplemental data (23):
* TLSv1.2 (IN), TLS header, Supplemental data (23):
< HTTP/2 200 
< date: Mon, 15 Apr 2024 14:26:53 GMT
< content-type: application/json
< content-length: 195
< access-control-allow-origin: *
< access-control-allow-credentials: true
< x-backend-header-rtt: 0.006891
< strict-transport-security: max-age=31536000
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
    "User-Agent": "curl/7.81.0"
  },
  "origin": "xxx.xxx.xxx.xxx", 
  "url": "https://nghttp2.org/httpbin/get"
}
* Connection #0 to host nghttp2.org left intact
```

可以看到5-6行 ALPN 是 client 告诉 server 我支持 HTTP/2 和 HTTP/1.1（这里水哥也不了解 curl 为啥同时发了个 HTTP/1.1，可能想向下兼容？？有了解的兄弟姐妹可以私信告知一下水哥）。

24行是 server 告诉 client 的协商结果使用 HTTP/2。

40和53行分别看到请求和响应使用的 HTTP 版本都是 HTTP/2 了。

下面水哥再用 curl 发送一个 HTTP 的请求给服务器，这次指明支持的协议版本是 HTTP/1.1，我们看下会有什么情况发生。

```bash
curl -v -s --http1.1 https://nghttp2.org/httpbin/get

*   Trying 139.162.123.134:443...
* Connected to nghttp2.org (139.162.123.134) port 443 (#0)
* ALPN, offering http/1.1
*  CAfile: /etc/ssl/certs/ca-certificates.crt
*  CApath: /etc/ssl/certs
* TLSv1.0 (OUT), TLS header, Certificate Status (22):
* TLSv1.3 (OUT), TLS handshake, Client hello (1):
* TLSv1.2 (IN), TLS header, Certificate Status (22):
* TLSv1.3 (IN), TLS handshake, Server hello (2):
* TLSv1.2 (IN), TLS header, Finished (20):
* TLSv1.2 (IN), TLS header, Supplemental data (23):
* TLSv1.3 (IN), TLS handshake, Encrypted Extensions (8):
* TLSv1.3 (IN), TLS handshake, Certificate (11):
* TLSv1.3 (IN), TLS handshake, CERT verify (15):
* TLSv1.3 (IN), TLS handshake, Finished (20):
* TLSv1.2 (OUT), TLS header, Finished (20):
* TLSv1.3 (OUT), TLS change cipher, Change cipher spec (1):
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
* TLSv1.3 (OUT), TLS handshake, Finished (20):
* SSL connection using TLSv1.3 / TLS_AES_256_GCM_SHA384
* ALPN, server accepted to use http/1.1
* Server certificate:
*  subject: CN=nghttp2.org
*  start date: Mar 20 00:00:03 2024 GMT
*  expire date: Jun 18 00:00:02 2024 GMT
*  subjectAltName: host "nghttp2.org" matched cert's "nghttp2.org"
*  issuer: C=US; O=Let's Encrypt; CN=R3
*  SSL certificate verify ok.
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
> GET /httpbin/get HTTP/1.1
> Host: nghttp2.org
> User-Agent: curl/7.81.0
> Accept: */*
> 
* TLSv1.2 (IN), TLS header, Supplemental data (23):
* TLSv1.3 (IN), TLS handshake, Newsession Ticket (4):
* TLSv1.3 (IN), TLS handshake, Newsession Ticket (4):
* old SSL session ID is stale, removing
* TLSv1.2 (IN), TLS header, Supplemental data (23):
* Mark bundle as not supporting multiuse
< HTTP/1.1 200 OK
< Date: Mon, 15 Apr 2024 14:27:00 GMT
< Content-Type: application/json
< Content-Length: 195
< Access-Control-Allow-Origin: *
< Access-Control-Allow-Credentials: true
< X-Backend-Header-Rtt: 0.001535
< Strict-Transport-Security: max-age=31536000
< Connection: close
< Alt-Svc: h3=":443"; ma=3600, h3-29=":443"; ma=3600
< Server: nghttpx
< Via: 1.1 nghttpx
< x-frame-options: SAMEORIGIN
< x-xss-protection: 1; mode=block
< x-content-type-options: nosniff
< 
{
  "args": {}, 
  "headers": {
    "Accept": "*/*", 
    "Host": "nghttp2.org", 
    "User-Agent": "curl/7.81.0"
  }, 
  "origin": "xxx.xxx.xxx.xxx", 
  "url": "https://nghttp2.org/httpbin/get"
}
* Closing connection 0
* TLSv1.2 (IN), TLS header, Supplemental data (23):
* TLSv1.3 (IN), TLS alert, close notify (256):
* TLSv1.2 (OUT), TLS header, Supplemental data (23):
* TLSv1.3 (OUT), TLS alert, close notify (256):
```

可以看到第5行是 client 协商支持的协议版本，23行是 server 返回的协商结果，接受使用 HTTP/1.1。双方达成一致之后就愉快的用 HTTP/1.1 发送请求和响应了，看32和43行。

上面就简单的讲了 ALPN 这个技术点，稍微有点长，大家见谅~

有兴趣深入了解的童鞋可以去看 RFC：

- RFC 7301: Transport Layer Security (TLS) Application-Layer Protocol Negotiation Extension
- RFC 8446: The Transport Layer Security (TLS) Protocol Version 1.3
- RFC 8740: Using TLS 1.3 with HTTP/2
- RFC 7540: Hypertext Transfer Protocol Version 2 (HTTP/2)

今天讲的内容可能有人会觉得没什么用。的确，水哥在实际工作中也没看到有多大用处。**但是，作为一个技术人，学习的目的除了能帮助工作之外，难道不就是为了满足一下自己的好奇心和求知欲麽？**

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
