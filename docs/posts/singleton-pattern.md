---
title: 单例模式 Singleton
series: 探秘设计模式
order: 2
date: 2024-04-22
---

# 单例模式 Singleton

代码如诗，你我皆为诗人。 大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天想跟大家聊聊设计模式的单例模式。这是探秘设计模式系列的第二篇，前一篇水哥讲了工厂模式，回顾可以看这里《[探秘设计模式：工厂模式的三种子模式](factory-pattern.md)》。

单例模式 Singleton 是软件开发中常用的一种设计模式，它确保一个类只有一个实例，并提供一个全局访问点来访问该实例。

在我们的日常开发中经常使用单例模式，譬如 Spring 的 Bean，默认就是使用 Singleton 方式。再如一些配置信息类、日志记录类或者线程池等需要单一个实例的情况，也会用到 Singleton 模式。

单例模式的实现方式有下面几种：  
A. 尽早加载（Eager Initialization）  
B. 懒加载（Lazy Initialization）  
C. 双重检查锁定（Double-Checked Locking）  
D. 静态内部类方式（Static Inner Class）

**Talk is cheap, show you the code~**

**Let's go~**

## 尽早加载 Eager Initialization

指的是在类加载时就创建并初始化了单例对象，无论是否需要使用该对象。

看以下 Java 示例：

```java
public class Singleton {
    // 在类加载时就创建并初始化单例对象
    private static final Singleton instance = new Singleton();// 私有构造方法，防止外部直接实例化
    private Singleton() {
    }

    // 全局访问点，获取单例对象
    public static Singleton getInstance() {
        return instance;
    }
}
```

在上面的示例中，静态变量 instance 在类加载时就被创建并初始化。这种方式虽然简单且线程安全，但是可能会导致资源浪费，因为即使在程序中未使用该单例对象，它也会被提前创建。

**该方式适用于单例对象初始化较为简单且在程序中始终会被使用的情况。**

## 懒加载 Lazy Initialization

看一个最简单的 lazy init 的 Java 示例：

```java
public class Singleton {
    // 声明一个静态变量来保存该类的唯一实例
    private static Singleton instance;
    // 私有构造方法，确保外部无法直接实例化对象
    private Singleton() {
    }

    // 提供一个全局访问点来获取该类的唯一实例
    public static Singleton getInstance() {
        // 在第一次调用时进行实例化
        if (instance == null) {
            instance = new Singleton();
        }
        return instance;
    }

    // 其他方法
    public void someMethod() {
        System.out.println("调用了 Singleton 的方法");
    }
}
```

例子中通过调用静态方法 getInstance() 来获取 Singleton 实例。如果 instance 为空，则创建一个新的 Singleton 实例并将其赋值给 instance，然后返回该实例；如果 instance 已经存在，则直接返回它。这种方法确保了在任何情况下，都只会有一个 Singleton 实例存在。

在多线程环境下，上述实现方式可能会导致创建多个实例的问题。为了解决这个问题，可以采用以下两种方式进行改进：

## 同步方法 Synchronized Method

在 getInstance() 方法中添加同步关键字 synchronized，确保在任意时刻只有一个线程可以进入该方法，从而避免了多线程并发创建多个实例的问题。

```java
public static synchronized Singleton getInstance() {
    if (instance == null) {
        instance = new Singleton();
    }
    return instance;
}
```

虽然这种方式解决了多线程环境下的安全问题，但是每次调用 getInstance() 方法时都需要进行同步，可能会造成性能上的一定损失。

## 双重检查锁定Double-Checked Locking（简称“双检锁”或“DCL”）

双重检查锁定是一种在同步块内和外都进行判断的方法，可以在保证线程安全的同时，减少同步带来的性能损失。在该方法中，先检查实例是否已经创建，如果未创建再进入同步块进行实例化，避免了多个线程进入同步块。

```java
public static Singleton getInstance() {
    if (instance == null) {
        synchronized (Singleton.class) {
            if (instance == null) {
                instance = new Singleton();
            }
        }
    }
    return instance;
}
```

双重检查锁定在多线程环境下保证了单例模式的正确性，并且在大多数情况下不需要进入同步块，因此性能相对较高。

需要注意的是，如果在 Java 5 之前的版本中使用双重检查锁定，可能会由于指令重排序的问题导致失效。因此，在 Java 5 及以上的版本中，建议将实例变量声明为 volatile 类型，以禁止指令重排序。

```java
private volatile static Singleton instance;
```

通过以上两种改进方式，可以在多线程环境下安全地使用单例模式，确保只有一个实例被创建并被所有线程共享。

## 静态内部类方式

静态内部类方式是一种优雅且线程安全的实现单例模式的方法。它利用了 Java 类加载器 Class Loader 的线程安全机制，确保在多线程环境下也能保持单例的唯一性。

下面是使用静态内部类方式构建的单例模式示例：

```java
public class Singleton {
    // 私有化构造方法，防止外部直接实例化
    private Singleton() {
    }

    // 静态内部类，用于持有 Singleton 的唯一实例
    private static class SingletonHolder {
        // 在静态内部类中初始化 Singleton 实例
        private static final Singleton INSTANCE = new Singleton();
    }

    // 全局访问点，获取 Singleton 实例
    public static Singleton getInstance() {
        return SingletonHolder.INSTANCE;
    }
}
```

在上面的示例中，Singleton 类的构造方法被声明为私有的，确保外部无法直接实例化对象。Singleton 类中有一个私有的静态内部类 SingletonHolder，它持有了 Singleton 的唯一实例，并在类加载时进行初始化。静态内部类的初始化是在被调用时进行的，且只会被加载一次，这样就保证了 Singleton 实例的唯一性。而且，由于类加载过程是线程安全的，因此静态内部类方式能够保证在多线程环境下也能正确地实现单例模式。

**通过这种方式，既实现了延迟加载（即在第一次调用 getInstance() 方法时才进行实例化），又保证了线程安全性，同时代码结构清晰简洁，是一种推荐的单例模式实现方式。**

今天单例模式就聊到这里，关于其他设计模式，我们下次再聊！

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨点赞、分享，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略，敬请关注我的公众号（码农水哥：manongshuige），一起探索技术深度，享受敏捷之美。
