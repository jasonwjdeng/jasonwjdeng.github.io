---
title: 浅谈 Kubernetes：概念、组件和架构
series: 浅谈 Kubernetes
order: 1
date: 2024-04-11
---

# 浅谈 Kubernetes：概念、组件和架构

---
date: 2024-04-11
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天想跟大家聊聊 Kubernetes，当今云计算、容器化、云原生开发的必备技能。

Kubernetes 是什么？下面是官网的定义：

Kubernetes 是一个可移植、可扩展的开源平台，用于管理容器化的工作负载和服务，可促进声明式配置和自动化。 Kubernetes 拥有一个庞大且快速增长的生态，其服务、支持和工具的使用范围相当广泛。Kubernetes 这个名字源于希腊语，意为“舵手”或“飞行员”。 K8s 这个缩写是因为 K 和 s 之间有 8 个字符的关系。

K8s 的兴起源自于不断更新的软件部署方式。一开始我们会把应用安装到物理机器上（bare metal）。虚拟化技术兴起后，应用又被部署到了虚拟机上（vm）。来到容器化时代，应用已经进化到用 docker image 形式 deploy 到容器里（container）。

面对大量的容器服务，如何做服务发现（service discovery）、负载均衡（load balancing）、自动部署、升级和回滚（upgrade/rollback）、资源分配、自我修复（self-healing）、密钥管理、配置管理、水平扩容和缩容（scale-in/scale-out）。。。这一大堆事情，看到都头痛，但是我们有 K8s，K8s 帮到你~~帮到你~~

网上找到这张图很直观的说明了 Kubernetes 的组件和架构。

![](../assets/kubernetes-concepts-architecture-1.png)

*图片来源：**https://shipit.dev/posts/kubernetes-overview-diagrams.html*

K8s 的组件分为**控制面组件（control plane component）**和**节点组件（node component）**。

**控制面组件**运行在**master node**上，**kube-apiserver**是 K8s 的大脑中枢，**kube-controller-manager** 包含了一堆的 controller 进程，管理着集群中的节点、job等资源，**kube-scheduler** 负责为 pod 分配节点，**etcd** 存储着集群里的数据和配置信息，**dns** 负责集群里的域名解析，**cloud-controller-manager** 负责跟 cloud provider 打交道。

**节点组件**运行在**每个节点**上，**kubelet** 负责创建和销毁容器，**kube-proxy** 负责对服务的访问路由，**container runtime** 当然就负责去运行 container 了。

到此 K8s 的所有组件和架构也大致讲完了，相信你现在也觉得意犹未尽。但是水哥没法在一篇文章里把各个组件说通透，也不想让你觉得 TLDR（Too Long, Don't Read）。**最近我会挑一些我感兴趣的技术点（可能也是开发人员最想了解的技术点）进行深入探讨，敬请关注~**

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我的公众号（**码农水哥：manongshuige**），一起探索技术深度，享受敏捷之美。
