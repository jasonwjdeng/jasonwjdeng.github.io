---
title: 浅谈 Java 的 CompletableFuture 类（上）
date: 2024-10-02
---

# 浅谈 Java 的 CompletableFuture 类（上）

---
date: 2024-10-02
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

水哥今天想聊聊 Java 的 CompletableFuture 类。该类自 JDK1.8 引入。水哥以 JDK21 为基础，首篇对 CompletableFuture 类代码进行分析总结，续篇会用具体示例代码来演示一下该类的用法。

CompletableFuture 实现了 Future 和 CompletionStage 接口。

```java
public class CompletableFuture<T> implements Future<T>, CompletionStage<T> {}
```

CompletableFuture 类提供以下方法构造 CompletableFuture 对象。

```java
public static <U> CompletableFuture<U> supplyAsync(Supplier<U> supplier) {}
public static CompletableFuture<Void> runAsync(Runnable runnable) {}
```

我们一般通过 supplyAsync 方法返回一个 CompletableFuture 对象，接着通过一系列链式调用对该结果或异常进行处理。

```java
public static <U> CompletableFuture<U> supplyAsync(Supplier<U> supplier) {
    return asyncSupplyStage(ASYNC_POOL, supplier);
}
public static <U> CompletableFuture<U> supplyAsync(Supplier<U> supplier,
                                                   Executor executor) {
    return asyncSupplyStage(screenExecutor(executor), supplier);
}
static <U> CompletableFuture<U> asyncSupplyStage(Executor e,
                                                 Supplier<U> f) {
    if (f == null) throw new NullPointerException();
    CompletableFuture<U> d = new CompletableFuture<U>();
    e.execute(new AsyncSupply<U>(d, f));
    return d;
}
```

JDK9 之后新增这个方法 completeAsync：

```java
public CompletableFuture<T> completeAsync(Supplier<? extends T> supplier,
                                          Executor executor) {
    if (supplier == null || executor == null)
        throw new NullPointerException();
    executor.execute(new AsyncSupply<T>(this, supplier));
    return this;
}
public CompletableFuture<T> completeAsync(Supplier<? extends T> supplier) {
    return completeAsync(supplier, defaultExecutor());
}
```

supplyAsync 和 completeAsync 都用到了 AsyncSupply 这个类。

```java
static final class AsyncSupply<T> extends ForkJoinTask<Void>
    implements Runnable, AsynchronousCompletionTask {
    CompletableFuture<T> dep; Supplier<? extends T> fn;
    AsyncSupply(CompletableFuture<T> dep, Supplier<? extends T> fn) {
        this.dep = dep; this.fn = fn;
    }

    public final Void getRawResult() { return null; }
    public final void setRawResult(Void v) {}
    public final boolean exec() { run(); return false; }

    public void run() {
        CompletableFuture<T> d; Supplier<? extends T> f;
        if ((d = dep) != null && (f = fn) != null) {
            dep = null; fn = null;
            if (d.result == null) {
                try {
                    d.completeValue(f.get());
                } catch (Throwable ex) {
                    d.completeThrowable(ex);
                }
            }
            d.postComplete();
        }
    }
}
```

该类就是个 ForkJoinTask 和实现了 Runnable 接口，在 supplyAsync 或者 completeAsync 方法中被放到线程池中执行，返回结果就是个 CompletableFuture。

CompletableFuture 实现了 Future 接口，所以我们可以通过以下 get 方法阻塞当前线程等待所有业务处理执行完成并返回执行的结果。

```java
public T get() throws InterruptedException, ExecutionException {}
public T get(long timeout, TimeUnit unit) throws InterruptedException, ExecutionException, TimeoutException {}
```

但是 CompletableFuture 还提供了一个 join 方法阻塞当前线程并等待返回执行结果，但不会抛出 InterruptedException 和 ExecutionException，所以建议在 lambda 中使用 join 而不是 get 方法。

```java
public T join() {}
```

CompletableFuture 还实现了 CompletionStage 接口，提供以下方法实现链式调用。

```java
// CompletionStage 接口声明
public interface CompletionStage<T> {}

///////////////////////////////////////////////////////////
// 当前 stage 正常 complete 的情况下触发：

// 消费型方法，依赖单个阶段
// Returns a new CompletionStage that, 
// when this stage completes normally, 
// is executed with this stage's result as the argument to the supplied action.
public CompletionStage<Void> thenAccept(Consumer<? super T> action);
// 产出型方法，依赖单个阶段
// Returns a new CompletionStage that, 
// when this stage completes normally, 
// is executed with this stage's result as the argument to the supplied function.
public <U> CompletionStage<U> thenApply(Function<? super T,? extends U> fn);
// Returns a new CompletionStage that, 
// when this stage completes normally, 
// executes the given action.
public CompletionStage<Void> thenRun(Runnable action);
// When this stage completes normally, 
// the given function is invoked with this stage's result as the argument, 
// returning another CompletionStage. 
// When that stage completes normally, 
// the CompletionStage returned by this method is completed with the same value.
public <U> CompletionStage<U> thenCompose(Function<? super T, ? extends CompletionStage<U>> fn);

///////////////////////////////////////////////////////////
// 当前 stage 异常 complete 的情况下触发：

// Returns a new CompletionStage that, 
// when this stage completes exceptionally, 
// is executed with this stage's exception as the argument to the supplied function.
public CompletionStage<T> exceptionally (Function<Throwable, ? extends T> fn);

// Returns a new CompletionStage that, 
// when this stage completes exceptionally, 
// is composed using the results of the supplied function applied to this stage's exception.
public default CompletionStage<T> exceptionallyCompose (Function<Throwable, ? extends CompletionStage<T>> fn);

///////////////////////////////////////////////////////////
// 当前 stage 无论是正常还是异常 complete 的情况下都会触发：

// Returns a new CompletionStage that, 
// when this stage completes either normally or exceptionally, 
// is executed with this stage's result and exception as arguments to the supplied function.

// When this stage is complete, 
// the given function is invoked with the result (or null if none) and the exception (or null if none) of this stage as arguments, 
// and the function's result is used to complete the returned stage.
public <U> CompletionStage<U> handle(BiFunction<? super T, Throwable, ? extends U> fn);

// Returns a new CompletionStage with the same result or exception as this stage, 
// that executes the given action when this stage completes.

// When this stage is complete, 
// the given action is invoked with the result (or null if none) and the exception (or null if none) of this stage as arguments. 
// The returned stage is completed when the action returns.

// Unlike method handle, this method is not designed to translate completion outcomes, 
// so the supplied action should not throw an exception. 
// However, if it does, the following rules apply: 
// if this stage completed normally but the supplied action throws an exception, 
// then the returned stage completes exceptionally with the supplied action's exception. 
// Or, if this stage completed exceptionally and the supplied action throws an exception, 
// then the returned stage completes exceptionally with this stage's exception.
public CompletionStage<T> whenComplete(BiConsumer<? super T, ? super Throwable> action);

///////////////////////////////////////////////////////////
// 当前和 other 两个 stages 正常 complete 的情况下触发：

// 消费型方法，依赖两个阶段都完成
public <U> CompletionStage<Void> thenAcceptBoth(CompletionStage<? extends U> other, BiConsumer<? super T, ? super U> action);
// 产出型方法，依赖两个阶段都完成
public <U,V> CompletionStage<V> thenCombine(CompletionStage<? extends U> other, BiFunction<? super T,? super U,? extends V> fn);
// Returns a new CompletionStage that, 
// when this and the other given stage both complete normally, 
// executes the given action.
public CompletionStage<Void> runAfterBoth(CompletionStage<?> other, Runnable action);

///////////////////////////////////////////////////////////
// 当前和 other 任意一个 stage 正常 complete 的情况下触发：

// 消费型方法，依赖两个阶段中的任何一个完成
public CompletionStage<Void> acceptEither(CompletionStage<? extends T> other, Consumer<? super T> action);
// 产出型方法，依赖两个阶段中的任何一个完成
public <U> CompletionStage<U> applyToEither(CompletionStage<? extends T> other, Function<? super T, U> fn);
// Returns a new CompletionStage that, 
// when either this or the other given stage complete normally, 
// executes the given action.
public CompletionStage<Void> runAfterEither(CompletionStage<?> other, Runnable action);

///////////////////////////////////////////////////////////
// 转换为 CompletableFuture
// Returns a CompletableFuture maintaining the same completion properties as this stage.
public CompletableFuture<T> toCompletableFuture();
```

以上接口都有两个 Async 结尾的异步方法，分别用默认的线程池和指定的线程池执行。以 thenAccept 为例：

```java
public <U> CompletionStage<U> thenApplyAsync (Function<? super T,? extends U> fn);
public <U> CompletionStage<U> thenApplyAsync (Function<? super T,? extends U> fn, Executor executor);
```

CompletableFuture 实现上述接口方法时，都有一个 Stage 结尾的方法。该方法会新建一个 CompletableFuture 的实例，并执行相应逻辑后把对应的 result 或者异常更新到该实例中。以 thenAccept 为例：

```java
public CompletableFuture<Void> thenAccept(Consumer<? super T> action) {
  return uniAcceptStage(null, action);
}
private CompletableFuture<Void> uniAcceptStage(Executor e, Consumer<? super T> f) {
  if (f == null) throw new NullPointerException();
  Object r;
  if ((r = result) != null)
    return uniAcceptNow(r, e, f);
  CompletableFuture<Void> d = newIncompleteFuture();
  unipush(new UniAccept<T>(e, d, this, f));
  return d;
}
```

这些 Stage 方法会构建对应的 Completion 实例并 push 到一个 stack 中，这个 stack 就维护着一串 Completion 实例，等待 CAS 方式设置 CompletableFuture 的 result，然后弹出并触发对应的 action。以上面的 uniAccceptStage 为例，当 this 的 result 被设置后，f 将被执行，并将对 d 的结果赋值。

上面提到的 Completion 类，其实就是个 ForkJoinTask，同时也实现了 Runnable 接口：

```java
abstract static class Completion extends ForkJoinTask<Void>
        implements Runnable, AsynchronousCompletionTask {}
```

上面的 Completion 类 task 就是在 ForkJoinPool. commonPool() 或者通过 Async 方法指定线程池中异步执行的。

到此，想必大家对 CompletableFuture 类大概有个初步了解，下篇我会通过具体示例代码来示范如何使用，敬请期待。

## 参考资料

<https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/concurrent/CompletableFuture.html>

<https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/concurrent/CompletionStage.html>

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
