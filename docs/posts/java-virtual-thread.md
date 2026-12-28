---
title: 探秘 Java：虚拟线程 Virtual Thread
series: 探秘 Java
order: 3
date: 2024-05-12
---

# 探秘 Java：虚拟线程 Virtual Thread

---
date: 2024-05-12
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

水哥今天想聊聊 Java 21 正式引入的新特性——虚拟线程（Virtual Thread，简称 VT）。

## 概述

在 VT 刚推出的时候，很多人说从此 Java 可以干掉 Go 了。因为当年 Go 能大火，部分原因在于其 goroutine，一种原生支持多线程的特性。Go 线程是轻量级的，对系统性能的影响较小，能够轻松支持高并发的业务场景。因此，许多原本使用 Java 的项目转而采用 Go 进行重写。甚至还有人喊出：“**Java 已死！**”然而，随着 VT 的出现，Java 是否有机会重新获得青睐？目前尚无定论，但是我们可以先来了解一下虚拟线程这个新特性。

官方对 Virtual Thread 的定义：

Virtual threads are lightweight threads that reduce the effort of writing, maintaining, and debugging high-throughput concurrent applications.

翻译过来就是：

**虚拟线程是轻量级线程，可以减少编写、维护和调试高吞吐量并发应用程序的工作量。**

从定义可以看出，虚拟线程是专门针对高吞吐量并发应用而生的。那么 VT 的工作原理是怎样的呢？我们继续深入看看。

## 工作原理

在 Java 21 中，Java 线程被划分为两种：平台线程（Platform Thread）和虚拟线程（Virtual Thread）。

平台线程是 Java 对操作系统线程的直接封装，Java 代码是在 OS 线程运行，OS 线程拥有线程栈和其他资源，平台线程数受 OS 线程数的限制。

相比之下，虚拟线程也是在 OS 线程执行代码，但 VT 并不与 OS 线程绑定在一起。当一个 VT 进行阻塞 I/O 操作被挂起时，对应的 OS 线程可以转而执行其他 VT 的代码。

平台线程由**操作系统（OS）**负责**调度（schedule）**。然而，虚拟线程的调度则是由 Java **运行时（runtime）**来负责。

当 Java 运行时调度虚拟线程时，它会在平台线程上分配或**挂载（mount）**虚拟线程，然后操作系统会像往常一样调度该平台线程。这个平台线程被称为**载体（carrier）**。运行一些代码后，虚拟线程可以从其载体上**卸载（unmount）**。当虚拟线程执行阻塞 I/O 操作时，它会被从载体上卸载，此时载体变为空闲状态，这意味着 Java 运行时**调度器（scheduler）**可以在上面挂载其他虚拟线程。

JVM 通过这种方式，把大量的 VT 映射到少量的 OS 线程上，使得一个 JVM 通常可以支持数百万条 VT 同时运行。

## 用法

建立虚拟线程并执行代码可以有两种实现方式：

1. 使用 Thread.ofVirtual() 创建 VT：

```java
Thread.ofVirtual().start(
    () -> {
        System.out.println("欢迎来到码农水哥的世界！");
    });
```

2. 使用 Executors.newVirtualThreadPerTaskExecutor() 创建 executor, 通过 executor 来 submit task 用 VT 来执行：

```java
try (ExecutorService myExecutor = Executors.newVirtualThreadPerTaskExecutor()) {
    Future<?> future = myExecutor.submit(
        () -> {
            System.out.println("欢迎来到码农水哥的世界！");
        });
}
```

## 适用场景

VT 非常适合在高吞吐量并发应用程序中使用，特别是那些由大量并发的阻塞 I/O 任务组成的应用。服务器应用程序就是个典型的例子，因为它们通常要处理许多执行阻塞 I/O 操作的客户端请求。

当然，这个世界没有银弹，VT 也并不是万能的，对于长时间运行的 CPU 密集型的应用 VT 就不适用了。因此，在选择线程实现方式时，我们需要谨慎考虑。

今天水哥介绍了 Java 虚拟线程的概念及其工作原理，也通过示例代码演示了 VT 的使用，还简单介绍了 VT 的适用场景。

## 参考资料

https://docs.oracle.com/en/java/javase/21/core/virtual-threads.html

https://openjdk.org/jeps/444

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
