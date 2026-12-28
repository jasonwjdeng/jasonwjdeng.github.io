---
title: 微服务架构优化：利用 MDC 和 Trace ID 实现高可观测性的分布式系统
date: 2024-06-21
---

# 微服务架构优化：利用 MDC 和 Trace ID 实现高可观测性的分布式系统

---
date: 2024-06-21
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天水哥想聊聊一种在微服务架构中使用 MDC 和 Trace ID 实现分布式追踪的方案。

在分布式系统中，Trace ID 是一种用于追踪请求在服务之间流动的关键机制。

MDC（Mapped Diagnostic Context）是 Logback 和 Slf4j 等日志框架中提供的一个功能。它允许用户为当前线程设置一些上下文信息，这些信息可以被日志语句使用，从而为日志消息提供更多的环境信息。MDC本质上是一个 ThreadLocal 的 Map，用于存储 key-value pair。所以本文虽然聚焦于 MDC，但其实也同样适用于 ThreadLocal。

我们可以为每个请求创建一个唯一的 Trace ID，并确保其在整个微服务架构中端到端传递，实现分布式追踪。关键点有两个：一是 Trace ID 在各微服务间的传递；二是微服务内部记录日志时需关联 Trace ID。

downstream 服务在 HTTP 请求的 header 中携带 Trace ID，传递给微服务；微服务在通过 HTTP 调用 upstream 服务时，同样在 header 中携带 Trace ID，继续向其他服务传递。

微服务内部将 Trace ID 存入 MDC，使得记录的日志能够关联 Trace ID。通过这种方式，我们可以通过日志追踪每个请求在微服务中的执行情况。

以下是 logback 的配置，通过 `%X{traceId}` 把 MDC 里头的 Trace ID 与日志关联起来：

```xml
<configuration>
  <appender name="STDOUT" class="ch.qos.logback.core.ConsoleAppender">
    <encoder>
      <pattern>%d{HH:mm:ss.SSS} [%20thread] %-5level %logger{36} - %replace([%X{traceId}] ){'\[\] ',''}%msg%n
      </pattern>
    </encoder>
  </appender>
  <root level="debug">
    <appender-ref ref="STDOUT"/>
  </root>
</configuration>
```

利用 ELK（Elasticsearch, Logstash, Kibana）堆栈实现日志的收集、处理和集中展示。通过查询 Trace ID，我们可以找到请求在各个微服务中生成的日志，观察其在微服务中的执行情况。通过OpenTracing（或 OpenTelemetry），我们可以追踪请求流经各微服务的执行情况，包括执行时间和状态等。

以上便是这套方案的设计逻辑。接下来，我将提供一个简单的实现示例。

首先，通过时序图理解代码的调用逻辑：

![](../assets/mdc-trace-id-observability-1.svg)

上述调用过程完全在单一线程内执行，即服务器的 worker 线程负责完成所有操作。

但是在最近的微服务开发工作中，我遇到了一个关于 MDC 管理的挑战。

在微服务内部，我们使用了异步调用去减少阻塞 IO 对性能的影响。MDC 信息必须在异步线程之间传递，但是我们原先在异步调用链之间传递MDC信息的代码实现过于复杂。在每个异步回调过程中，我们不得不从主线程中提取 MDC 信息，并显式传递至异步线程的 MDC 上下文中。异步调用完成后，我们还必须确保清空 MDC 中的信息，以防止线程池中的线程在重用时携带旧数据，影响结果准确性。如果存在多次这样的异步调用，上述 MDC 信息的复制和清理的代码不得不重写一遍。这导致数据传递逻辑与业务代码耦合严重，非常不利于代码的可维护性和可读性，也增加了测试代码的复杂度。

加入异步调用后的时序图如下：

![](../assets/mdc-trace-id-observability-2.svg)

针对这一问题，我对现有代码进行了重构，并借鉴了其他微服务的实现，改写了代码，得到一个优化版本。

我们用 org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor 新建一个线程池，并指定 taskDecorator：

```java
@Bean(name = "executor")
public Executor createThreadPool() {
    ThreadPoolTaskExecutor taskExecutor = new ThreadPoolTaskExecutor();
    taskExecutor.setCorePoolSize(4);
    taskExecutor.setThreadNamePrefix("mythread-");
    taskExecutor.setTaskDecorator(createTaskDecorator());
    return taskExecutor;
}
```

在 createTaskDecorator 方法中，实现 org.springframework.core.task.TaskDecorator，在执行 runnable 前后加入逻辑。这里，在执行 runnable 前复制父线程的 MDC 内容到当前线程，并在 runnable 执行后清理 MDC：

```java
private TaskDecorator createTaskDecorator() {
    return runnable -> {
        log.debug("{}={}", TRACE_ID, MDC.get(TRACE_ID));
        Map<String, String> contextMap = MDC.getCopyOfContextMap();
        return () -> {
            log.debug("{}={}", TRACE_ID, MDC.get(TRACE_ID));
            MDC.setContextMap(contextMap);
            try {
                runnable.run();
            } finally {
                MDC.clear();
            }
        };
    };
}
```

在 controller 的 home 方法中进行异步调用，并指定使用新建的线程池：

```java
@RequestMapping("/")
public CompletableFuture<ResponseEntity<String>> home() {
    log.debug("{}={}", TRACE_ID, MDC.get(TRACE_ID));
    return CompletableFuture.completedFuture("欢迎来到码农水哥的世界！")
    .thenApplyAsync(
        s -> {
            log.debug("{}={}", TRACE_ID, MDC.get(TRACE_ID));
            return ResponseEntity.ok().body(s);
        },
        executor);
}
```

通过这种方式，在 controller 中执行异步调用时，顺利地将 Trace ID 通过 MDC 传递给异步线程，并在异步线程执行完毕后清理 MDC，确保不会影响后续的线程重用。

最后，让我们详细查看在该方案实施后日志的输出情况：

![](../assets/mdc-trace-id-observability-3.png)

本文的完整示例代码已上传至 GitHub，感兴趣的读者可自行访问获取：

<https://github.com/jasonwjdeng/java-blog-demo/tree/main/traceid>

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
