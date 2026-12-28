---
title: 浅谈 Spring AOP：解锁面向切面编程的强大力量
date: 2024-09-30
---

# 浅谈 Spring AOP：解锁面向切面编程的强大力量

---
date: 2024-09-30
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

水哥今天想聊聊 Spring AOP。想必有经验的 Java 后端一定对 AOP 非常熟悉了，小白背的八股也不少提及，什么横切关注点分离、基于动态代理实现等等。

本文将首先对相关概念进行简要总结，随后通过示例代码进行讲解。我们会直接通过代码展示，让你在实际操作中理解各种不同的 pointcut 和 advice 还有 joinpoint 。

## **Spring AOP（面向切面编程）的定义和作用**

### 定义

Spring AOP（Aspect-Oriented Programming，面向切面编程）是Spring框架中的一个模块，旨在将与业务逻辑无关的、通用的功能（如日志记录、事务管理、权限控制等）从业务逻辑中分离出来，减少代码的冗余。AOP通过切面（Aspect）实现功能的解耦和模块化，使程序更易于维护和扩展。

### 作用

1. **横切关注点分离**：AOP将某些横切关注点（如日志、权限、安全、事务）从核心业务逻辑中分离，避免将这些关注点散布在代码的各个地方，提高代码的可读性和可维护性。
2. **代码复用性增强**：通过AOP，开发者可以在一个地方定义公共功能，然后应用到多个业务模块，减少重复代码。
3. **解耦和灵活性**：业务代码与横切关注点解耦，使业务逻辑更加专注于其核心功能。AOP使得添加或更改横切功能（如日志或安全策略）变得更加灵活，且不需要修改现有的业务代码。
4. **动态代理机制**：Spring AOP基于动态代理技术，在方法调用前后或异常抛出时进行干预，帮助开发者在特定位置添加自定义逻辑，而不直接修改原始代码。

### 典型应用场景

- **日志记录**：自动在方法执行的前后记录日志，而无需在每个方法中手动添加日志代码。
- **事务管理**：通过切面控制事务的开启、提交和回滚操作。
- **权限控制**：在执行某些敏感操作前，检查用户的权限。
- **异常处理**：集中处理特定业务逻辑中的异常，而无需在每个方法中手动处理。

## 示例代码

先定义个注解 MyAnnotation 待用，添加一属性 options。

```java
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface MyAnnotation {
  String[] options();
}
```

定义 Main Controller 如下，每个处理请求的方法加上 MyAnnotation 注解。

```java
@Slf4j
@RestController
@EnableAspectJAutoProxy
@SpringBootApplication
public class Main {
  @Autowired
  @Qualifier("executor")
  private Executor executor;

  @RequestMapping("/")
  @MyAnnotation(options = {"home"})
  public String home() {
    return "Welcome to my world";
  }

  @RequestMapping("/me")
  @MyAnnotation(options = {"me"})
  public ResponseEntity<String> me() {
    return ResponseEntity.ok().body("I am Shuige");
  }

  @RequestMapping("/greeting")
  @MyAnnotation(options = {"greeting"})
  public CompletableFuture<ResponseEntity<String>> greeting(
    @RequestParam(value = "name", required = false) String name) {
    return CompletableFuture.supplyAsync(
      () -> {
        log.debug("sleep 3 seconds");
        try {
          TimeUnit.SECONDS.sleep(3);
        } catch (InterruptedException e) {
          throw new MyException(e);
        }
        String greeting = "欢迎来到码农水哥的世界！";
        if (!Strings.isNullOrEmpty(name)) {
          greeting = name + "," + greeting;
        }
        return greeting;
      },
      executor)
    .thenApplyAsync(
      s -> {
        log.debug("handling request");
        return ResponseEntity.ok().body(s);
      },
      executor);
  }

  @RequestMapping("/boom")
  @MyAnnotation(options = {"boom"})
  public String boom() {
    throw new MyException("BOOM!");
  }

  @RequestMapping("/bang")
  @MyAnnotation(options = {"bang"})
  public CompletableFuture<String> bang() {
    return CompletableFuture.failedFuture(new MyException("BANG!"));
  }

  public static void main(String[] args) {
    SpringApplication.run(Main.class, args);
  }
}
```

定义 MyAspect 切面，添加多个 advice 方法。

```java
@Aspect
@Component
@Slf4j
@Order(10)
public class MyAspect {

  @Before("@annotation(org.example.MyAnnotation)")
  public void before(JoinPoint joinPoint) {
    log.debug("before");

    // Method Information
    MethodSignature signature = (MethodSignature) joinPoint.getSignature();

    log.debug("full method description: " + signature.getMethod());
    log.debug("method name: " + signature.getMethod().getName());
    log.debug("declaring type: " + signature.getDeclaringType());

    // Method args
    log.debug("signature.getParameterNames()=" + signature.getParameterNames());
    log.debug("Method args names:");
    Arrays.stream(signature.getParameterNames()).forEach(s -> log.debug("arg name: " + s));

    log.debug("Method args types:");
    Arrays.stream(signature.getParameterTypes()).forEach(s -> log.debug("arg type: " + s));

    log.debug("Method args values:");
    Arrays.stream(joinPoint.getArgs()).forEach(o -> log.debug("arg value: " + o));

    // Additional Information
    log.debug("returning type: " + signature.getReturnType());
    log.debug("method modifier: " + Modifier.toString(signature.getModifiers()));
    Arrays.stream(signature.getExceptionTypes())
    .forEach(aClass -> log.debug("exception type: " + aClass));

    // Method annotation
    Method method = signature.getMethod();
    MyAnnotation annotation = method.getAnnotation(MyAnnotation.class);
    log.debug("Account operation annotation: " + annotation);
    log.debug("Account operation value: " + Arrays.asList(annotation.options()));
  }

  @Before("execution(* greeting(..)) && args(name)")
  public void beforeGreeting(String name) {
    log.debug("beforeGreeting, name={}", name);
  }

  @AfterReturning(pointcut = "@annotation(org.example.MyAnnotation)", returning = "retVal")
  public void afterReturning(Object retVal) {
    log.debug("afterReturning, retVal={}", retVal);
  }

  @AfterThrowing(pointcut = "@annotation(org.example.MyAnnotation)", throwing = "ex")
  public void afterThrowing(Throwable ex) {
    log.debug("afterThrowing, ex={}", ex.getMessage());
  }

  @After("@annotation(org.example.MyAnnotation)")
  public void after() {
    log.debug("after");
  }

  @Around("@annotation(annotation)")
  public Object around(ProceedingJoinPoint pjp, MyAnnotation annotation) throws Throwable {
    log.debug("around, before proceed");
    log.debug("options={}", Arrays.asList(annotation.options()));
    Object result = pjp.proceed();
    log.debug("around, after proceed");
    return result;
  }
}
```

定义另外一个切面，用来与 MyAspect 的 advice 方法进行比较。

```java
@Aspect
@Component
@Slf4j
@Order(20)
public class AnotherAspect {

  @Before("@annotation(org.example.MyAnnotation)")
  public void before() {
    log.debug("before");
  }

  @AfterReturning(pointcut = "@annotation(org.example.MyAnnotation)", returning = "retVal")
  public void afterReturning(Object retVal) {
    log.debug("afterReturning, retVal={}", retVal);
  }

  @AfterThrowing(pointcut = "@annotation(org.example.MyAnnotation)", throwing = "ex")
  public void afterThrowing(Throwable ex) {
    log.debug("afterThrowing, ex={}", ex.getMessage());
  }

  @After("@annotation(org.example.MyAnnotation)")
  public void after() {
    log.debug("after");
  }

  @Around("@annotation(annotation)")
  public Object around(ProceedingJoinPoint pjp, MyAnnotation annotation) throws Throwable {
    log.debug("around, before proceed");
    log.debug("options={}", Arrays.asList(annotation.options()));
    Object result = pjp.proceed();
    log.debug("around, after proceed");
    return result;
  }
}
```

## 代码分析

MyAspect 切面的所有方法的切点，对应的是有 MyAnnotation 注解的方法，或者某个特定的方法。

启动 Main 后，访问 http://localhost:8080，看控制台输出：

![](../assets/spring-aop-1.png)

从红框处的日志我们可以得出 AOP 的 advice 的执行顺序：

- 高优先级切面的 Around(before proceed)
- 高优先级切面的 Before
- 低优先级切面的 Around(before proceed)
- 低优先级切面的 Before
- 低优先级切面的 AfterReturning
- 低优先级切面的 After
- 低优先级切面的 Around(after proceed)
- 高优先级切面的 AfterReturning
- 高优先级切面的 After
- 高优先级切面的 Around(after proceed)

绿框显示的是 Before 方法里头，打印的 JoinPoint 的信息。可以看到 JointPoint 对应的就是我们访问地址对应的 home 方法。如果需要访问 JoinPoint，必须声明在 AOP 的 advice 方法参数表第一参数。对于 Around 方法，我们可以获取 ProceedingJoinPoint，一个 JoinPoint 的子类。他比 JoinPoint 单纯获取切点信息不同，可以通过 proceed 方法执行 joinpoint 的方法。

上面是正常返回的场景，我们看看异常场景。访问 http://localhost:8080/boom，看控制台输出：

![](../assets/spring-aop-2.png)

从红框处的日志我们可以得出 AOP 的 advice 的执行顺序：

- 高优先级切面的 Around(before proceed)
- 高优先级切面的 Before
- 低优先级切面的 Around(before proceed)
- 低优先级切面的 Before
- 低优先级切面的 AfterThrowing
- 低优先级切面的 After
- 高优先级切面的 AfterThrowing
- 高优先级切面的 After

可以看到，正常场景的时候 AfterReturning 会被执行，相反在异常场景则是执行 AfterThrowing 方法。After 方法是两个场景都会被执行，类似异常处理 try-catch 的 finally block，可以执行一些清理工作。

你可能还留意到，切面 MyAspect 有两个 Before 的 advice，对于同一个 pointcut，这两个 advice 方法的处理顺序是不确定的。一般我们会将两个相同切点和相同 advice 的方法进行合并，在方法内部对处理逻辑实行顺序化处理。另一种方式是把两个 advice 方法定义到两个不用的 aspect 里去，通过指定 Order 进行排序。

通过Spring AOP，可以使代码更简洁、清晰，并且便于管理横切功能，极大提高了软件开发的效率。

本文完整的示例代码已放到 github，有需要的同学请自取：

<https://github.com/jasonwjdeng/java-blog-demo/tree/main/spring-aop>

## 参考资料

<https://docs.spring.io/spring-framework/reference/core/aop.html>

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
