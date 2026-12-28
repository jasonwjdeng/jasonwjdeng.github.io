---
title: 简单比较 Java 虚拟线程和 goroutine
date: 2024-05-15
---

# 简单比较 Java 虚拟线程和 goroutine

---
date: 2024-05-15
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

自从 Java 21 推出了虚拟线程这个新特性，水哥听上去觉得这玩意跟 goroutine 还挺像的。今天水哥单纯从两者的定义和工作原理进行比较，看看到底有啥区别。

关于 Java 虚拟线程，水哥之前写过一篇文章专门做了介绍《探秘 Java：虚拟线程 Virtual Thread》，有兴趣的看官可以翻看一下。

关于 goroutine，我们来看下官方介绍：

Goroutines

They're called goroutines because the existing terms—threads, coroutines, processes, and so on—convey inaccurate connotations. A goroutine has a simple model: it is a function executing concurrently with other goroutines in the same address space. It is lightweight, costing little more than the allocation of stack space. And the stacks start small, so they are cheap, and grow by allocating (and freeing) heap storage as required.

Goroutines are multiplexed onto multiple OS threads so if one should block, such as while waiting for I/O, others continue to run. Their design hides many of the complexities of thread creation and management.

来源：https://go.dev/doc/effective_go#goroutines

翻译过来就是：

“goroutine”之所以被称为“goroutine”，是因为现有的术语——线程、协程、进程等，都传达不了准确的内涵。一个goroutine有一个简单的模型：它是在同一个地址空间内与其他goroutine并发执行的函数。它是轻量级的，成本不过就是分配栈空间的开销。而且栈开始时很小，所以它们很开销很低，并且可以根据需要通过分配（和释放）堆存储来增长。

Goroutine被复用到多个操作系统线程上，所以如果其中一个阻塞了，比如在等待I/O时，其他的会继续运行。它们的设计隐藏了线程创建和管理的许多复杂性。

把 Java 虚拟线程的工作原理跟 Goroutine 做一下对比，可以看到两者都非常相似的：

**都是轻量级的线程，创建的成本很低。**

**都是通过 runtime 来调度到操作系统线程上去执行代码。**

**多个虚拟线程或者 goroutine 可以复用同一个操作系统线程（所谓多路复用 multiplex），因此可以提高系统资源的利用度。**

**都可以用来提升应用的吞吐量和并发量。**

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
