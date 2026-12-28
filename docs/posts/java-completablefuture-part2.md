---
title: 浅谈 Java 的 CompletableFuture 类（下）
date: 2024-10-03
---

# 浅谈 Java 的 CompletableFuture 类（下）

---
date: 2024-10-03
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

水哥今天继续聊聊 CompletableFuture 类。不多说，直接上代码。

```java
@Slf4j
public class CompletableFutureExample {
  public static void main(String[] args) {

    // 创建一个 ExecutorService 来提供异步执行
    ExecutorService executor = Executors.newFixedThreadPool(2);

    // 创建一个 CompletableFuture
    CompletableFuture<Integer> future =
    CompletableFuture.supplyAsync(
      () -> {
        log.debug("[supplyAsync]计算任务开始");
        try {
          Thread.sleep(1000); // 模拟长时间运行的任务
        } catch (InterruptedException e) {
          Thread.currentThread().interrupt();
        }
        log.debug("[supplyAsync]计算任务结束");
        return 42; // 返回计算结果
      },
      executor);

    // 应用 thenApply 方法来处理 CompletableFuture 的结果
    future
    .thenApply(
      result -> {
        log.debug("[thenApply]结果是: {}", result);
        return result * 2;
      })
    .handle(
      (result, ex) -> {
        log.debug("[handle]结果是: {}", result);
        if (null != ex) {
          log.debug("[handle]发生异常: {}", ex.getMessage());
          throw new RuntimeException("I am a new exception");
        }
        if (result > 80) {
          throw new RuntimeException("Result is larger than 80!");
        }
        return result;
      })
    .whenComplete(
      (result, ex) -> {
        log.debug("[whenComplete]结果是: {}", result);
        if (null != ex) {
          log.debug("[whenComplete]发生异常: {}", ex.getMessage());
          throw new RuntimeException("I am a new error");
        }
      })
    .exceptionally(
      ex -> {
        log.debug("[exceptionally]发生异常: {}", ex.getMessage());
        return 80;
      })
    .thenAccept(result -> log.debug("[thenAccept]结果是: {}", result))
    .thenRun(() -> log.debug("[thenRun]处理完成"));

    // 创建另一个 CompletableFuture
    CompletableFuture<String> anotherFuture =
    CompletableFuture.supplyAsync(
      () -> {
        log.debug("@[supplyAsync]另一个计算任务开始");
        try {
          Thread.sleep(1500); // 模拟长时间运行的任务
        } catch (InterruptedException e) {
          Thread.currentThread().interrupt();
        }
        log.debug("@[supplyAsync]另一个计算任务结束");
        return "Hello, ";
      },
      executor);

    // 应用 thenCombine 方法来组合两个 CompletableFuture 的结果
    future
    .thenCombine(
      anotherFuture,
      (result, anotherResult) -> {
        log.debug("[thenCombine]result={},anotherResult={}", result, anotherResult);
        return anotherResult + "world! " + result * 2;
      })
    .thenAccept(result -> log.debug("[thenAccept]组合处理结果是: {}", result))
    .thenRun(() -> log.debug("[thenRun]组合处理完成"));

    future.join(); // 阻塞直到 Future 完成

    // 关闭 ExecutorService
    executor.shutdown();
  }
}
```

直接运行日志输出如下：

```java
[supplyAsync]计算任务开始
@[supplyAsync]另一个计算任务开始
[supplyAsync]计算任务结束
[thenApply]结果是: 42
[handle]结果是: 84
[whenComplete]结果是: null
[whenComplete]发生异常: java.lang.RuntimeException: Result is larger than 80!
[exceptionally]发生异常: java.lang.RuntimeException: Result is larger than 80!
[thenAccept]结果是: 80
[thenRun]处理完成
@[supplyAsync]另一个计算任务结束
[thenCombine]result=42,anotherResult=Hello, 
[thenAccept]组合处理结果是: Hello, world! 84
[thenRun]组合处理完成
```

我们可以有如下发现：

1. supplyAsync 方法产生一个 CompletableFuture 实例并赋值结果 42。
2. thenApply 方法接收当前 stage 的结果并计算新的结果 84，赋值给新一个 CompletableFuture 实例。
3. handle 方法检测到当前 stage 没有异常，但是判断结果大于 80 所以抛出一个异常。
4. whenComplete 方法检测到当前 stage 结果为 null，并且抛出异常，所以尝试抛出一个新的异常。
5. exceptionally 方法因当前 stage 有异常所以被触发，但是从日志看出该异常是 handle 抛出的，并不是 whenComplete 抛出的。exceptionally 方法返回一个新的结果 80。
6. thenAccept 方法打印该结果 80。
7. thenRun 方法打印处理完成的信息。
8. 另一个 CompletableFuture 计算任务结束后，跟第一个 CompletableFuture 的返回结果进行组合处理，并通过 thenAccept 和 thenRun 处理最终结果，跟上述同理，所以不再细说。

其中可以印证一个结论就是，whenComplete 没有改变当前 stage 的结果。这跟 handle 方法有很大不同，即使他们的入参是相同的。因为 whenComplete 的设计就是不会去改变当前 stage 的任何结果，无论正常还是异常。而 handle 方法甚至可以返回另一个类型的结果。这点 handle 和 thenApply 有点类似，只是 thenApply 只在正常 complete 的情况下才会被触发。

注释掉 handle 方法的处理后，运行程序得到日志如下：

```java
@[supplyAsync]另一个计算任务开始
[supplyAsync]计算任务开始
[supplyAsync]计算任务结束
[thenApply]结果是: 42
[whenComplete]结果是: 84
[thenAccept]结果是: 84
[thenRun]处理完成
@[supplyAsync]另一个计算任务结束
[thenCombine]result=42,anotherResult=Hello, 
[thenAccept]组合处理结果是: Hello, world! 84
[thenRun]组合处理完成
```

可以看到 exceptionally 方法没有被触发，因为当前的 stage 没有异常发生。

本文完整的示例代码已放到 github，有需要的同学请自取：

<https://github.com/jasonwjdeng/java-blog-demo/tree/main/concurrent-cf>

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
