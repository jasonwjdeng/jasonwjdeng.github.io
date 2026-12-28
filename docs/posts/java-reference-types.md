---
title: 探秘 Java：对象引用类 - Java 的强引用、软引用、弱引用、虚引用究竟是什么？
series: 探秘 Java
order: 4
date: 2024-06-08
---

# 探秘 Java：对象引用类 - Java 的强引用、软引用、弱引用、虚引用究竟是什么？

---
date: 2024-06-08
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

水哥今天想聊聊 Java 的对象引用类。

Java 的对象引用类提供了一种有限的与 GC 交互的能力，能够让应用程序可以维护对某个对象的引用强度。这个被引用的对象将来可能会被 GC 回收，GC 也会在这个对象的可达性被改变后通知应用程序。

Java 提供三种对象引用类型，按引用强度从强到弱分别是：软引用 SoftReference, 弱引用 WeakReference, 虚引用 PhantomReference。其实还有一个强引用，就是我们平时建立的对象类型的变量。这个强引用对象只有在没有其他引用指向它的时候才会被 GC 回收。

下面通过一段代码来对比说明几种不同的引用类型。

1，建立 3 个强引用 a\b\c 指向 3 个 Object 对象。

```java
Object a = new Object();
Object b = new Object();
Object c = new Object();
```

2，建立 3 个不同的引用类型对象来指向 a\b\c 这 3 个对象，打印各个变量的初始化值。

```java
SoftReference<Object> aRef = new SoftReference<>(a);
WeakReference<Object> bRef = new WeakReference<>(b);
ReferenceQueue<Object> referenceQueue = new ReferenceQueue<>();
PhantomReference<Object> cRef = new PhantomReference<>(c, referenceQueue);

log.debug("@@@Show init value");
log.debug("a={}, aRef.get()={}, aRef={}", a, aRef.get(), aRef);
log.debug("b={}, bRef.get()={}, bRef={}", b, bRef.get(), bRef);
log.debug("c={}, cRef.get()={}, cRef={}", c, cRef.get(), cRef);
log.debug(cRef.refersTo(c) ? "cRef refers to c" : "cRef is clear");

// 输出如下：
// @@@Show init value
// a=java.lang.Object@16b3fc9e, aRef.get()=java.lang.Object@16b3fc9e, aRef=java.lang.ref.SoftReference@e2d56bf
// b=java.lang.Object@3b22cdd0, bRef.get()=java.lang.Object@3b22cdd0, bRef=java.lang.ref.WeakReference@1e81f4dc
// c=java.lang.Object@4d591d15, cRef.get()=null, cRef=java.lang.ref.PhantomReference@65ae6ba4
// cRef refers to c
```

3，把强引用 a\b\c 设置成 null，使得之前 new 的 3 个 Object 对象变成可被 GC 回收，打印各个变量的值。通过输出可以发现 a\b\c 为 null，但是 aRef\bRef\cRef 指向的对象还没被 GC 回收。

```java
a = null;
b = null;
c = null;

log.debug("@@@Before GC");
log.debug("a={}, aRef.get()={}, aRef={}", a, aRef.get(), aRef);
log.debug("b={}, bRef.get()={}, bRef={}", b, bRef.get(), bRef);
log.debug("c={}, cRef.get()={}, cRef={}", c, cRef.get(), cRef);
log.debug(cRef.refersTo(null) ? "cRef is clear" : "cRef refers to c");

// 输出如下：
// @@@Before GC
// a=null, aRef.get()=java.lang.Object@16b3fc9e, aRef=java.lang.ref.SoftReference@e2d56bf
// b=null, bRef.get()=java.lang.Object@3b22cdd0, bRef=java.lang.ref.WeakReference@1e81f4dc
// c=null, cRef.get()=null, cRef=java.lang.ref.PhantomReference@65ae6ba4
// cRef refers to c
```

4，调用 GC，用一个虚拟线程去检查被清除的虚引用对象，也就是 cRef 指向的对象。

```java
log.debug("@@@Call GC");
System.gc();

Thread.ofVirtual()
.start(
    () -> {
        while (true) {
            Reference<?> reference = referenceQueue.poll();
            if (null == reference) {
                log.debug("@@@reference is null");
                break;
            }
            log.debug("@@@reference={}", reference);
        }
    })
.join();

// 输出如下：
// @@@Call GC
// @@@reference=java.lang.ref.PhantomReference@65ae6ba4
// @@@reference is null
```

5，打印 GC 后各个变量的值。通过输出可以发现，弱引用和虚引用指向的对象都被清除掉了，也就是 GC 回收掉了。但是软引用指向的对象还存在堆中，这是因为堆内存还足够使用，远不到发生 OOM 的时候，所以软引用对象还没被清除。一旦 GC 发现堆内存可能存在压力的情况，软引用对象也会被 GC 回收。

```java
log.debug("@@@After GC");
log.debug("a={}, aRef.get()={}, aRef={}", a, aRef.get(), aRef);
log.debug("b={}, bRef.get()={}, bRef={}", b, bRef.get(), bRef);
log.debug("c={}, cRef.get()={}, cRef={}", c, cRef.get(), cRef);
log.debug(cRef.refersTo(null) ? "cRef is clear" : "cRef refers to c");

// 输出如下：
// @@@After GC
// a=null, aRef.get()=java.lang.Object@16b3fc9e, aRef=java.lang.ref.SoftReference@e2d56bf
// b=null, bRef.get()=null, bRef=java.lang.ref.WeakReference@1e81f4dc
// c=null, cRef.get()=null, cRef=java.lang.ref.PhantomReference@65ae6ba4
// cRef is clear
```

弱引用和虚引用其实比较类似，但用法上也有区别。

首先弱引用是可以通过 get 方法来获取指向的对象的，但是虚引用的 get 方法永远返回 null。

其次是虚引用在被 GC 掉的时候，会把自己加到 reference queue 中，让我们可以做些最后收尾清理的工作，类似 finaly 的作用。

弱引用有一个使用场景就是 WeakHashMap。这种 map 的 key 是弱引用的。当 key 对象不被引用的时候，这个 key-value pair 就会被从 map 中删除掉。用个小 demo 说明一下大家立马就懂：

```java
Object key = new Object();
Map<Object, String> map = new WeakHashMap<>();
map.put(key, "I am a value.");

log.debug("map={}", map);
// 输出如下：
// map={java.lang.Object@606d8acf=I am a value.}

key = null;
System.gc();

log.debug("map={}", map);
// 输出如下：
// map={}
```

本文完整的示例代码我都放到 GitHub 上，有需要的看官请自取：

https://github.com/jasonwjdeng/java-blog-demo/tree/main/reference-object-class

参考资料：

https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/lang/ref/package-summary.html

https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/WeakHashMap.html

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
