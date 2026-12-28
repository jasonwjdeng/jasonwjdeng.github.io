---
title: 浅谈 Cassandra 的 CQL 优化
date: 2024-10-06
---

# 浅谈 Cassandra 的 CQL 优化

---
date: 2024-10-06
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

几年前因为项目上的一个小问题，需要对 Cassandra 数据库查询进行优化，于是就有了下面的一篇小笔记。

当时项目上有个 API 需要查询 Cassandra 数据库，但是每次查询耗时都要 200ms 左右，跟平时普通的查询耗时 20ms 相差近 10 倍。CQL 大概长得像下面一样，其中 id 是 partition key。

```sql
SELECT * FROM my_keyspace.users where id in (1,2,3,4)
```

我上网 Google 一下，在 Cassandra 官网有以下说明：

在大多数情况下，不建议在 partition key 的关系中使用 IN。处理一系列值时，SELECT 可能需要查询多个节点，这会降低性能。例如，考虑一个有30个节点的单个本地数据中心集群，replication factor 为3，一致性级别为 LOCAL_QUORUM。单个分区键的查询会发送到两个节点。但如果 SELECT 使用 IN 条件，操作可能涉及更多节点——多达20个，这取决于键在令牌范围内的位置。

后来改写成类似如下模样，查询的时间缩小到 20ms 左右，基本跟单个 id 查询的耗时相差无几。

```java
PreparedStatement statement = session.prepare(
  "SELECT * FROM my_keyspace.users where id = ?");
List<ResultSetFuture> futures = new ArrayList<>();
for (int i = 1; i < 4; i++) {
 ResultSetFuture resultSetFuture = session.executeAsync(statement.bind(i));
 futures.add(resultSetFuture);
}
List<String> results = new ArrayList<>();
for (ResultSetFuture future : futures){
 ResultSet rows = future.getUninterruptibly();
 Row row = rows.one();
 results.add(row.getString("name"));
}
return results;
```

究其原因还是当时对 Cassandra 的数据分区原理不熟悉，还有对 CQL 的查询原理也不熟悉。后来水哥也专门研究了 Cassandra 的鸟书，等我有时间再好好整理几篇读书笔记分享给大家，敬请期待。

## 参考资料

https://docs.datastax.com/en/archived/cql/3.3/cql/cql_reference/cqlSelect.html**#cqlSelect__selectInNot**

https://lostechies.com/ryansvihla/2014/09/22/cassandra-query-patterns-not-using-the-in-query-for-multiple-partitions/

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
