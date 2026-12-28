---
title: 探秘 JVM：概念和数据类型
series: 探秘 JVM
order: 1
date: 2024-04-20
---

# 探秘 JVM：概念和数据类型

---
date: 2024-04-20
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天水哥想聊聊 Java 虚拟机 JVM。

因为 JVM 相关的内容比较多，今天先从概念开始讲，然后讲下数据类型。

在讲 Java 虚拟机之前，先了解什么是 JRE、JDK、JVM？

**JRE（Java Runtime Environment）**是 Java 程序的运行时环境，包含了 JVM 和相关的 Java 核心类库。

**JDK（Java Development Kit）**是用来开发和编译 Java 程序的工具集合，包含了 JRE 和相关的一些开发工具。

**JVM（Java Virtual Machine，Java 虚拟机）**是 JRE 的最核心组件，负责把 JDK 编译生成的 class 文件里头的字节码解释成所在 host 或者 vm 的机器码，然后在 CPU 上执行。JVM 是个虚拟的计算机，跟操作系统和硬件无关。

JVM 根本不认识 Java 编程语言，只认识一种特殊的二进制格式，即类文件 class 格式。类文件包含 Java 虚拟机指令(或字节码)、符号表以及其他辅助信息。

JVM 是语言无关的，所以只要支持把代码编译成 JVM 能读懂的 class 文件，就可以在 JVM 里运行了，譬如 Scala、Groovy、Kotlin 等 JVM 编程语言。

下面来讲下 JVM 的数据类型。

JVM 规范规定了两种数据类型：**基本数据类型**和 **引用类型**。看似跟 Java 语言是一样的，但上面说了 JVM 是跟语言无关的。

JVM **基本数据类型**包含了 **数字类型****numeric**、**布尔类型****boolean**和 **返回地址类型****returnAddress**。

数字类型又分为 **整数类型****integral**和 **浮点类型****floating-point**。

**整数类型**有 **byte、short、int、long、char**，具体取值如下：

![](../assets/jvm-concepts-and-data-types-1.webp)

*截图来自 JVM 规范。*

**浮点类型** 有 **float** 和 **double**，具体取值如下：

![](../assets/jvm-concepts-and-data-types-2.webp)

![](../assets/jvm-concepts-and-data-types-3.webp)

*截图来自 JVM 规范。*

JVM 对 **布尔类型** 的支持比较少。Java 的 boolean 值会被编译成 JVM 的 int 类型，1 表示 true，0 表示 false。

JVM 的 **返回地址类型**的 value 是个 JVM opcode 的指针，跟任何编程语言的类型无关。

JVM 的 **引用类型** 有三种：**类 class、数组 array、接口 interface**。class 类型的值对应的是动态创建的类实例。array 类型的值对应的是数组。interface 类型的值对应了实现接口的类实例或数组的引用。

作为对比，顺带讲下 Java 的数据类型。

Java 规范规定了两种数据类型：**基本数据类型**和 **引用类型**。

Java **基本数据类型**包含了 **数字类型****numeric**、**布尔类型****boolean**。

数字类型又分为 **整数类型****integral**和 **浮点类型****floating-point**。

**整数类型**有 **byte、short、int、long、char**，具体取值如下：

![](../assets/jvm-concepts-and-data-types-4.webp)

*截图来自 Java 规范。*

**浮点类型** 有 **float** 和 **double**，具体取值如下：

![](../assets/jvm-concepts-and-data-types-5.webp)

![](../assets/jvm-concepts-and-data-types-6.webp)

*截图来自 Java 规范。*

**布尔类型 boolean** 有只有两种取值：**ture** 和 **fasle**。

Java 的 **引用类型** 有四种：**类 class、数组 array、接口 interface、类型变量 type variables**。前面三种好理解，类型变量是在泛型的类型参数定义引入。这只是个 Java 语法糖，在 Java 编译器编译的时候会做类型擦除，将参数化类型替换成实际指代的前三种引用类型之一。

今天水哥简单介绍了 JVM 和 JVM 的数据类型，下次我会讲下 JVM 的内存结构和内存管理，敬请期待~

**

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。**
>
> **若您觉得有所收获，不妨****点赞、分享****，让更多人一同受益。您的支持是我前进的动力。**
>
> **想了解精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略，敬请关注我的公众号（码农水哥：manongshuige），一起探索技术深度，享受敏捷之美。**
