---
title: 浅谈 Kubernetes 外部数据包的生命周期
series: 浅谈 Kubernetes
order: 2
date: 2024-10-04
---

# 浅谈 Kubernetes 外部数据包的生命周期

---
date: 2024-10-04
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

本文是我之前学习 Kubernetes Service 的一个小小的笔记，文笔略显粗犷简陋，望见谅。

假设一个 K8s 集群如图的网络拓扑和部署方式，定义了一个 K8s 服务关联了 3 个 pod。

![](../assets/kubernetes-external-data-path-1.png)

外部流量 or 数据包 packet 是由客户端（浏览器或者手机 app）发送的请求数据，到达负载均衡器（Load Balancer 简称 LB）（路径 1）。

LB 根据预设的转发规则（forwarding rule）选择三个节点中的一个转发 packet，假设转发到 Node1（路经 2）。

这里分了两种情况：

case1： 如果 service 的 external traffice policy（简称 ETP）被设置为 Cluster，Node1 上的 kube-proxy 根据 service 的定义为 iptables 配置了路由规则，packet 会被路由到三个 pod 中的一个（路径 3 或者 4）。

A：如果路由到 pod1，则 pod1 处理完请求后，响应被原路返回（路径 3-2-1）。

B：假设路由到 pod2，则 packet 根据 Node3 的 iptables 路由到 pod2（路径 4-6）。pod2 处理完请求后，响应被原路返回（路径 6-4-2-1）。这时 packet 会多了一跳（hop）到另一个节点，性能会稍差，但负载会相对均衡一些。

case2： 如果 ETP 被设置成 Local，则去到 Node1 的 packet 就只能被路由到 pod1 去了（路径 3）。pod1 处理完请后，响应被原路返回（路径 3-2-1）。

还有一种特殊情况：

上图中，假设 LB 的 healthcheck 机制确保不会转发到 Node2。如果 LB 不做 HC 的场景下，packet 被路由到 Node2，在 ETP 为 Cluster 的情况下，packet 会被路由到 Node1 或者 Node3 的 pod 去了。但是，如果 ETP 为 Local，Node2 又没有相应的 pod，则 packet 会被丢弃，客户端就收不到响应了。

思考一下，packet 是按照 ip 包的格式传输的，ip 包只有源地址（source ip）和目标地址（destination ip）。一开始 packet 的源地址是客户端的地址，目标地址是 LB 的地址。在网络中传输的时候，怎么懂得找到 pod 的地址？又怎么会认得路原路返回的呢？

答案是 NAT（network address translation，网络地址转换）。

接着假设上文 case1 说的 packet 被 LB 路由到 Node1：

A：如果路由到 pod1，packet 在进入 Node1 的时候，iptables 将 dst ip（LB 的地址）改成 pod1 的地址。这样 packet 就被路由到 pod1（路径 3）。返回的时候做一次 unNAT，把 src ip 改回 LB 的地址，packet 将通过 LB 路由回到客户端（路径 2-1）。

B：假设路由到 pod2，当 Node1 把 packet 路由到 Node3 的 pod2 时候，iptables 将 src ip（客户端地址）改成 Node1，dst ip（LB 的地址）改成 pod2。这样 packet 就被从 Node1 路由到 Node3 的 pod2 了（路径 4-6）。返回的时候就从 pod2 到 Node1（路径 6-4），再由 Node1 做两次 unNAT，把 dst ip 改回客户端地址，src ip 改回 LB 的地址，packet 将通过 LB 路由回到客户端（路径 2-1）。

还可以思考一点就是，文中的例子会出现负载不均衡的问题。因为 LB 会平均负载到 Node1 和 Node3，但是 Node1 只有一个 pod，而 Node3 有两个 pod，所以会出现 50%-25%-25% 三个 pod 负载不均衡的问题。解决办法是利用 pod 的反亲和性（anti-affinity），把 pod 均匀分布到不同的 Node 中。

文中场景和模型已经是相当简单的了，现实情况远比这个复杂。有些细节可能没解释清楚，大家可以留言或者私信给我，我会尽量解答~

本人水平有限，如有错漏，望批评指正，谢谢~

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
