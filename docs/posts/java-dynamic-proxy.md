---
title: 探秘 Java：动态代理
series: 探秘 Java
order: 2
date: 2024-05-09
---

# 探秘 Java：动态代理

---
date: 2024-05-09
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

水哥今天想聊聊 Java 的动态代理。

## 什么是动态代理

Java动态代理是一种在运行时动态创建代理对象的技术，它允许你在不修改原有类代码的情况下，通过代理对象来控制和扩展对象的行为。

## 动态代理的用途

1. **实现中间件**：在访问实际对象之前，可以添加一些额外的处理逻辑，比如日志记录、事务管理、安全性检查等。
2. **解耦**：将控制逻辑与业务逻辑分离，提高代码的可维护性和可扩展性。
3. **AOP（面向切面编程）**：动态代理是实现AOP的一种技术手段，可以在不修改业务逻辑代码的情况下，实现如日志、事务、安全控制等横切关注点。

## 动态代理的实现方式

Java动态代理主要有两种实现方式：基于接口的代理和基于类的代理（CGLIB 或 ByteBuddy）。

### 1. 基于接口的代理

这种代理方式要求目标对象必须实现一个或多个接口。实现时用到Java的java.lang.reflect.Proxy类和java.lang.reflect.InvocationHandler接口。

示例代码：

```java
// 目标接口
public interface Service {
    void execute();
}

// 实现该接口的目标类
public class RealService implements Service {
    public void execute() {
        System.out.println("欢迎来到码农水哥的世界！");
    }
}

// 调用处理器
public class MyInvocationHandler implements InvocationHandler {

  private final Object target;

  public MyInvocationHandler(Object target) {
    this.target = target;
  }

  public Object invoke(Object proxy, Method method, Object[] args) throws Throwable {
    System.out.println("你好！");
    Object result = method.invoke(target, args);
    System.out.println("再见！");
    return result;
  }
}


public class Main {
  public static void main(String[] args) {

    // 创建代理
    Service serviceProxy = (Service) Proxy.newProxyInstance(
            RealService.class.getClassLoader(),
            new Class<?>[]{Service.class},
            new MyInvocationHandler(new RealService())
    );

    // 使用代理对象
    serviceProxy.execute();
  }
}
```

执行 execute 方法将会打印下面的信息：

```java
你好！
欢迎来到码农水哥的世界！
再见！
```

### MyInvocationHandler.invoke() 方法分析

![](../assets/java-dynamic-proxy-1.png)

- proxy：接口的具体实现类的代理对象实例
- method：被调用的接口的方法
- args：传入被调用的接口的方法的参数
- target：接口的具体实现类的对象实例

invoke() 所做的就是通过反射调用具体实现类的方法，在调用前后可以加入控制逻辑。本实例中只是打印两句话。

### 2. 基于类的代理（CGLIB）

CGLIB（Code Generation Library）是一个强大的高性能代码生成库，它可以在运行时扩展Java类和实现Java接口。当目标对象没有实现接口或者你想要代理整个类（包括私有方法）时，CGLIB是一个很好的选择。CGLIB通过字节码增强技术，在运行时动态生成目标类的子类，并在生成的子类中添加额外的逻辑，从而实现对目标类的代理。

实现时必须在项目的 pom.xml 文件中添加 CGLIB 的依赖：

```xml
<dependency>
  <groupId>cglib</groupId>
  <artifactId>cglib</artifactId>
  <version>3.3.0</version>
</dependency>
```

示例代码：

```java
// 假设有一个没有实现接口的类
public class RealClass {
    public void execute() {
        System.out.println("欢迎来到码农水哥的世界！");
    }
}

public class Main {
  public static void main(String[] args) {
    // 使用CGLIB创建代理
    Enhancer enhancer = new Enhancer();
    enhancer.setSuperclass(RealClass.class);
    enhancer.setCallback(new MethodInterceptor() {
      public Object intercept(Object obj, Method method, Object[] args, MethodProxy proxy) throws Throwable {
        System.out.println("你好！");
        Object result = proxy.invokeSuper(obj, args);
        System.out.println("再见！");
        return result;
      }
    });
    RealClass proxyInstance = (RealClass) enhancer.create();

    // 使用代理对象
    proxyInstance.execute();
  }
}
```

执行 execute 方法将会打印下面的信息：

```java
你好！
欢迎来到码农水哥的世界！
再见！
```

如果执行 main 方法如果有下面的报错信息：

```shell
Exception in thread "main" java.lang.ExceptionInInitializerError
	at org.example.Main.main(Main.java:14)
Caused by: net.sf.cglib.core.CodeGenerationException: java.lang.reflect.InaccessibleObjectException-->Unable to make protected final java.lang.Class java.lang.ClassLoader.defineClass(java.lang.String,byte[],int,int,java.security.ProtectionDomain) throws java.lang.ClassFormatError accessible: module java.base does not "opens java.lang" to unnamed module @4d5804c6
	at net.sf.cglib.core.ReflectUtils.defineClass(ReflectUtils.java:464)
	at net.sf.cglib.core.AbstractClassGenerator.generate(AbstractClassGenerator.java:339)
	at net.sf.cglib.core.AbstractClassGenerator$ClassLoaderData$3.apply(AbstractClassGenerator.java:96)
	at net.sf.cglib.core.AbstractClassGenerator$ClassLoaderData$3.apply(AbstractClassGenerator.java:94)
	at net.sf.cglib.core.internal.LoadingCache$2.call(LoadingCache.java:54)
	at java.base/java.util.concurrent.FutureTask.run(FutureTask.java:317)
	at net.sf.cglib.core.internal.LoadingCache.createEntry(LoadingCache.java:61)
	at net.sf.cglib.core.internal.LoadingCache.get(LoadingCache.java:34)
	at net.sf.cglib.core.AbstractClassGenerator$ClassLoaderData.get(AbstractClassGenerator.java:119)
	at net.sf.cglib.core.AbstractClassGenerator.create(AbstractClassGenerator.java:294)
	at net.sf.cglib.core.KeyFactory$Generator.create(KeyFactory.java:221)
	at net.sf.cglib.core.KeyFactory.create(KeyFactory.java:174)
	at net.sf.cglib.core.KeyFactory.create(KeyFactory.java:153)
	at net.sf.cglib.proxy.Enhancer.<clinit>(Enhancer.java:73)
	... 1 more
Caused by: java.lang.reflect.InaccessibleObjectException: Unable to make protected final java.lang.Class java.lang.ClassLoader.defineClass(java.lang.String,byte[],int,int,java.security.ProtectionDomain) throws java.lang.ClassFormatError accessible: module java.base does not "opens java.lang" to unnamed module @4d5804c6
	at java.base/java.lang.reflect.AccessibleObject.throwInaccessibleObjectException(AccessibleObject.java:391)
	at java.base/java.lang.reflect.AccessibleObject.checkCanSetAccessible(AccessibleObject.java:367)
	at java.base/java.lang.reflect.AccessibleObject.checkCanSetAccessible(AccessibleObject.java:315)
	at java.base/java.lang.reflect.Method.checkCanSetAccessible(Method.java:203)
	at java.base/java.lang.reflect.Method.setAccessible(Method.java:197)
	at net.sf.cglib.core.ReflectUtils$1.run(ReflectUtils.java:61)
	at java.base/java.security.AccessController.doPrivileged(AccessController.java:571)
	at net.sf.cglib.core.ReflectUtils.<clinit>(ReflectUtils.java:52)
	at net.sf.cglib.core.KeyFactory$Generator.generateClass(KeyFactory.java:243)
	at net.sf.cglib.core.DefaultGeneratorStrategy.generate(DefaultGeneratorStrategy.java:25)
	at net.sf.cglib.core.AbstractClassGenerator.generate(AbstractClassGenerator.java:332)
	... 13 more

Process finished with exit code 1
```

需要在 java 命令行添加参数：

- --add-opens java.base/java.lang=ALL-UNNAMED

### MethodInterceptor.intercept()方法分析

![](../assets/java-dynamic-proxy-2.png)

- obj：具体实现类的代理对象实例
- method：被调用的类的方法

- args：传入被调用的接口的方法的参数
- proxy：具体实现类的方法代理

当执行 execute 方法的时候，其实是调用 enhancer 的实例的方法，然后通过反射对目标方法进行了拦截，调用 intercept 方法，对其注入控制逻辑。

水哥在 CGLIB GitHub 网站看到这段话：

***IMPORTANT NOTE: cglib is unmaintained and does not work well (or possibly at all?) in newer JDKs, particularly JDK17+. If you need to support newer JDKs, we will accept well-tested well-thought-out patches... but you'll probably have better luck migrating to something like*** [ByteBuddy](https://bytebuddy.net/)***.***

意思就是 CGLIB 已经停止维护，在新版本的 JDK17 以上可能不能正常工作，所以为什么上面用 JDK21 跑的时候会报错。CGLIB 官方建议用 ByteBuddy 作为替代方案。

### 3. CGLIB 的替代方案——ByteBuddy

那 ByteBuddy 是什么，工作原理是怎样的？我们来看下官方说明：

Byte Buddy is a code generation and manipulation library for creating and modifying Java classes during the runtime of a Java application and without the help of a compiler. Other than the code generation utilities that ship with the Java Class Library, Byte Buddy allows the creation of arbitrary classes and is not limited to implementing interfaces for the creation of runtime proxies. Furthermore, Byte Buddy offers a convenient API for changing classes either manually, using a Java agent or during a build.

翻译如下：

Byte Buddy是一个代码生成和操作库，用于在Java应用程序的运行时创建和修改Java类，无需编译器的帮助。除了Java类库附带的代码生成实用程序外，Byte Buddy允许创建任意类，并且不限于实现用于创建运行时代理的接口。此外，Byte Buddy提供了一个方便的API，用于手动、使用Java代理或在构建期间更改类。

所以 ByteBuddy 用了并不是反射那一套，而是用了跟 CGLIB 一样的字节码增强技术，运行时动态生成代理类。

水哥跟着 ByteBuddy 官方教程写了个 demo。

需要在项目的 pom.xml 文件中添加 ByteBuddy 的依赖：

```xml
<dependency>
  <groupId>net.bytebuddy</groupId>
  <artifactId>byte-buddy</artifactId>
  <version>1.14.14</version>
</dependency>
```

示例代码：

```java
// 假设有一个没有实现接口的类
public class RealClass {
  public void execute() {
    System.out.println("欢迎来到码农水哥的世界！");
  }
}

// 通过ByteBuddy插入控制逻辑
public class MyInterceptor {

  @RuntimeType
  public Object intercept(@SuperCall Callable<?> callable) throws Exception {
    System.out.println("你好！");
    Object result = callable.call();
    System.out.println("再见！");
    return result;
  }
}

public class Main {
  public static void main(String[] args) 
    throws InstantiationException, IllegalAccessException {

    //通过ByteBuddy创建动态类型
    Class<? extends RealClass> dynamicType =
        new ByteBuddy()
            .subclass(RealClass.class)
            .method(ElementMatchers.named("execute"))
            .intercept(MethodDelegation.to(new MyInterceptor()))
            .make()
            .load(Main.class.getClassLoader())
            .getLoaded();

    //创建动态类型的实例，调用execute方法
    dynamicType.newInstance().execute();
  }
}
```

执行 execute 方法将会打印下面的信息：

```java
你好！
欢迎来到码农水哥的世界！
再见！
```

分析下运行时的方法调用情况：

![](../assets/java-dynamic-proxy-3.png)

可以看到，ByteBuddy 根据被代理的类创建了新的类型，用 intercept 方法去注入控制逻辑。

## 示例代码

水哥把本文所有示例代码都放到 github，欢迎自取：

https://github.com/jasonwjdeng/java-blog-demo/tree/main/dynamic-proxy-java

https://github.com/jasonwjdeng/java-blog-demo/tree/main/dynamic-proxy-cglib

https://github.com/jasonwjdeng/java-blog-demo/tree/main/dynamic-proxy-bytebuddy

## 参考资料

https://docs.oracle.com/javase/8/docs/technotes/guides/reflection/proxy.html

https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/lang/reflect/Proxy.html

https://github.com/cglib/cglib

https://github.com/raphw/byte-buddy

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
