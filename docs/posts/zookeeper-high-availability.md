---
title: 细说架构：解密 ZooKeeper 高可用之谜
series: 细说架构
order: 3
date: 2024-08-06
---

# 细说架构：解密 ZooKeeper 高可用之谜

---
date: 2024-08-06
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天来浅谈一下 ZooKeeper，这个用途广泛的中间件。

### ZooKeeper 简介

ZooKeeper 是什么？以下是官网的定义：

ZooKeeper: A Distributed Coordination Service for Distributed Applications

ZooKeeper 是一个开源的分布式协调服务，它为分布式应用提供了基础设施支持，主要用于服务发现、配置管理、分布式锁等场景。

### ZooKeeper 的高可用

ZooKeeper 自己本身就是个分布式系统，支持集群部署，支持主从复制、多数据副本容错。只要大多数 Server 都可用时，ZooKeeper 仍能提供服务。

![](../assets/zookeeper-high-availability-1.png)

图片来源：<https://zookeeper.apache.org/doc/current/images/zkservice.jpg>

ZooKeeper 集群中，所有 Server 都接受 Client 的连接。如果是读请求，将从 Server 的数据副本中读取并返回给 Client。如果是写请求，将交由 Leader 负责处理。ZooKeeper 使用 ZAB（ZooKeeper Atomic Broadcast）协议，一种类似于 Paxos 的一致性协议，确保所有副本的更新顺序一致。

ZooKeeper 将数据存在内存数据库中，所以它的读性能很高。写入数据的时候，ZooKeeper 会先将数据写入事务日志中。这些日志被同步到大多数 Server 上，然后才应用到内存数据库，确保了数据的持久性和一致性。

当 ZooKeeper 服务启动或当前 Leader 失效时，会触发 Leader 选举。新的 Leader 负责处理写请求，确保更新的一致性。

在研究了 Redis 之后，再观察 ZooKeeper 的高可用性实现，发现它们其实大同小异——基本上都是依赖于集群、多数据副本和故障转移机制。

### 广告

我在阅读官方文档的时候发现了个存在超过十年的小 bug，我顺手改了并提了个 PR：https://github.com/apache/zookeeper/pull/2177，大家看文档的时候有疑问可以看下我的 PR。

### 参考资料

https://zookeeper.apache.org

https://zookeeper.apache.org/doc/current/zookeeperOver.html

https://zookeeper.apache.org/doc/current/zookeeperAdmin.html

https://zookeeper.apache.org/doc/current/zookeeperInternals.html

https://github.com/apache/zookeeper/pull/2177

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
