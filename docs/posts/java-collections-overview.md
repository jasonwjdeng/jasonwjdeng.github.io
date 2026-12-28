---
title: 探秘 Java：集合类概览
series: 探秘 Java
order: 1
date: 2024-04-25
---

# 探秘 Java：集合类概览

---
date: 2024-04-25
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

水哥今天想聊聊 Java 的集合类。

Java 集合类是 Java 中用来存储、组织和操作对象的一组接口和类，它们位于 java.util 包下。这些集合类提供了对数据进行高效管理和操作的能力，包括添加、删除、查找、排序等功能。Java 集合类主要分为以下几大类：

## List（列表）

有序、可重复的元素序列。主要实现类有：

ArrayList：基于动态数组实现，查询快，增删慢（对于大量数据插入、删除操作，性能较低）。

LinkedList：基于双向链表实现，增删快，查询慢（对于频繁插入、删除操作，性能较高）。![](../assets/java-collections-overview-1.png)

## Set（集合）

无序、不可重复的元素集。主要实现类有：

HashSet：基于哈希表实现，无序且不允许重复元素，查找速度快。

LinkedHashSet：在 HashSet 的基础上，通过维护元素的插入顺序提供了有序性。

TreeSet：基于红黑树实现，自动排序（要求元素实现 Comparable 接口或提供 Comparator），提供有序性。

![](../assets/java-collections-overview-2.png)

## Map（映射）

键值对集合，每个键唯一，值可以重复。主要实现类有：

HashMap：基于哈希表实现，无序，允许 null 键和值，查找速度快。

LinkedHashMap：在 HashMap 的基础上，保持了元素的插入顺序或者最近最少使用（LRU）顺序。

TreeMap：基于红黑树实现，键自动排序（要求键实现 Comparable 接口或提供 Comparator），提供有序的键值对。

![](../assets/java-collections-overview-3.png)

## Queue（队列）

遵循先进先出（FIFO）原则。主要实现类有：

ArrayDeque：基于循环数组实现的双端队列，也可以作为栈使用。

LinkedList：除了作为List外，也可以作为 Queue 使用。

PriorityQueue：优先级队列，基于堆实现，元素按照自然顺序或自定义比较器排序。

![](../assets/java-collections-overview-4.png)

## Deque（双端队列）

同时支持两端插入和移除元素。如上述提到的 ArrayDeque 和 LinkedList。

以上就是Java集合类的基本介绍，根据实际需求选择合适的集合类型和实现类，能够有效提高程序的效率和可读性。

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我的公众号（**码农水哥：manongshuige**），一起探索技术深度，享受敏捷之美。
