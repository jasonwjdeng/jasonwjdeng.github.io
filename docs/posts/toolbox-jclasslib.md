---
title: 码农兵器谱：jclasslib
series: 码农兵器谱
order: 1
date: 2024-04-23
---

# 码农兵器谱：jclasslib

---
date: 2024-04-23
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天水哥想介绍一个 IntelliJ IDEA 插件，叫 jclasslib，是个用来查看和分析 Java class 文件的小工具。

有时候，我们想理解 Java 语言的语法糖和字节码层面的实现细节。但因为 class 文件是字节码格式表示的，直接用文本编辑器打开真的就难以阅读了。这时候 jclasslib 就是个很好的工具。

之前讲 JVM 内存结构的时候，讲过常量池是对 class 文件中常量池的表示。下面来通过一个查看 class 文件常量池表的示例来讲解下 jclasslib 的用法：

1. 打开 IntelliJ IDEA，安装 jclasslib 插件。

![](../assets/toolbox-jclasslib-1.png)

2. 写个 main 方法并编译。

```java
public class Main {
  static final String name = "shuige";

  public static void main(String[] args) {
    System.out.println("My name is " + name);
  }
}
```

3. 选择 View -> Show Bytecode With jclasslib，即可打开 jclasslib 的工具窗口查看字节码。

![](../assets/toolbox-jclasslib-2.png)

4. 展开“常量池”节点就可以看到常量池的内容了。选一个字符串字面量如下图，代码中的两个字符串常量拼接，编译后直接变成一个字符串常量了。这里涉及一些编译优化的技术，这里不展开了。

![](../assets/toolbox-jclasslib-3.png)

![](../assets/toolbox-jclasslib-4.png)

5. 除了可以查看常量池，还可以查看类的字段、接口、方法、属性等信息。

![](../assets/toolbox-jclasslib-5.png)

上面就用个小示例来简单介绍了下 jclasslib 的用法，希望大家喜欢~

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我的公众号（**码农水哥：manongshuige**），一起探索技术深度，享受敏捷之美。
