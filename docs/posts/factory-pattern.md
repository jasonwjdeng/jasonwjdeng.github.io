---
title: 工厂模式的三种子模式
series: 探秘设计模式
order: 1
date: 2024-04-07
---

# 工厂模式的三种子模式

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天我想跟大家浅谈一下软件开发中最常见且重要的一个设计模式：**工厂模式**。

无论是面试还是在日常的开发工作中，设计模式是大家逃不过的一个知识点。工厂模式是最为常见的一种。大学的时候读GoF的《设计模式》以及后来的《Head First 设计模式》，水哥也是经常容易混淆工厂模式的几个子模式。正所谓好记性不如烂笔头，作为**探秘设计模式**的开篇之作（**是的，我会把探秘设计模式写成一个系列**），必须好好聊一下工厂模式这个老朋友了。

工厂模式指的是通过将对象的创建逻辑封装在一个单独的类中，以便在不暴露对象创建细节的情况下生成对象。这个跟其他创建对象的设计模式类似，也是为了不暴露具体对象的创建细节。但工厂模式最简单，更着重于隐藏细节，而不像其他创建模式那样提供很多特殊的特性方法和使用场景。

工厂模式虽说简单，但又细分为三种主要的子模式：

- 简单工厂模式
- 工厂方法模式
- 抽象工厂模式

这几个子模式经常很容易被混淆。本文将对这三种子模式进行简单解析，并秉承 “**Talk is cheap**” 的理念结合 Java 语言给出示例代码。

## 1. 简单工厂模式（Simple Factory Pattern）

**简单工厂模式是工厂模式中最简单的一种形式，它由一个工厂类负责根据参数来创建不同的产品对象。简单工厂模式的核心是一个工厂类，它包含一个方法用于根据给定的参数来创建产品对象。**

示例代码：

```java
// 产品接口
interface Product {
    void operation();
}

// 具体产品类 A
class ConcreteProductA implements Product {
    @Override
    public void operation() {
        System.out.println("ConcreteProductA operation");
    }
}

// 具体产品类 B
class ConcreteProductB implements Product {
    @Override
    public void operation() {
        System.out.println("ConcreteProductB operation");
    }
}

// 简单工厂类
class SimpleFactory {
    public static Product createProduct(String type) {
        switch (type) {
            case "A":
                return new ConcreteProductA();
            case "B":
                return new ConcreteProductB();
            default:
                throw new IllegalArgumentException("Invalid product type: " + type);
        }
    }
}

// 客户端代码
public class SimpleFactoryExample {
    public static void main(String[] args) {
        Product productA = SimpleFactory.createProduct("A");
        productA.operation();

        Product productB = SimpleFactory.createProduct("B");
        productB.operation();
    }
}
```

## 2. 工厂方法模式（Factory Method Pattern）

**工厂方法模式将对象的创建延迟到子类中实现。它定义了一个创建对象的接口，但将具体对象的创建延迟到子类中。每个具体工厂类都负责创建自己特定的产品。**

示例代码：

```java
// 产品接口
interface Product {
    void operation();
}

// 具体产品类 A
class ConcreteProductA implements Product {
    @Override
    public void operation() {
        System.out.println("ConcreteProductA operation");
    }
}

// 具体产品类 B
class ConcreteProductB implements Product {
    @Override
    public void operation() {
        System.out.println("ConcreteProductB operation");
    }
}

// 工厂接口
interface Factory {
    Product createProduct();
}

// 具体工厂类 A
class ConcreteFactoryA implements Factory {
    @Override
    public Product createProduct() {
        return new ConcreteProductA();
    }
}

// 具体工厂类 B
class ConcreteFactoryB implements Factory {
    @Override
    public Product createProduct() {
        return new ConcreteProductB();
    }
}

// 客户端代码
public class FactoryMethodExample {
    public static void main(String[] args) {
        Factory factoryA = new ConcreteFactoryA();
        Product productA = factoryA.createProduct();
        productA.operation();

        Factory factoryB = new ConcreteFactoryB();
        Product productB = factoryB.createProduct();
        productB.operation();
    }
}
```

## 3. 抽象工厂模式（Abstract Factory Pattern）

**抽象工厂模式提供一个接口来创建一系列相关或依赖的产品家族，而不需要指定具体的类。它通过工厂接口和多个工厂实现类来实现对象的创建。**

示例代码：

```java
// 产品族 A 接口
interface AbstractProductA {
    void operationA();
}

// 产品族 B 接口
interface AbstractProductB {
    void operationB();
}

// 具体产品 A1
class ConcreteProductA1 implements AbstractProductA {
    @Override
    public void operationA() {
        System.out.println("ConcreteProductA1 operationA");
    }
}

// 具体产品 A2
class ConcreteProductA2 implements AbstractProductA {
    @Override
    public void operationA() {
        System.out.println("ConcreteProductA2 operationA");
    }
}

// 具体产品 B1
class ConcreteProductB1 implements AbstractProductB {
    @Override
    public void operationB() {
        System.out.println("ConcreteProductB1 operationB");
    }
}

// 具体产品 B2
class ConcreteProductB2 implements AbstractProductB {
    @Override
    public void operationB() {
        System.out.println("ConcreteProductB2 operationB");
    }
}

// 抽象工厂接口
interface AbstractFactory {
    AbstractProductA createProductA();
    AbstractProductB createProductB();
}

// 具体工厂 1，用于创建产品族 1
class ConcreteFactory1 implements AbstractFactory {
    @Override
    public AbstractProductA createProductA() {
        return new ConcreteProductA1();
    }

    @Override
    public AbstractProductB createProductB() {
        return new ConcreteProductB1();
    }
}

// 具体工厂 2，用于创建产品族 2
class ConcreteFactory2 implements AbstractFactory {
    @Override
    public AbstractProductA createProductA() {
        return new ConcreteProductA2();
    }

    @Override
    public AbstractProductB createProductB() {
        return new ConcreteProductB2();
    }
}

// 客户端代码
public class AbstractFactoryExample {
    public static void main(String[] args) {
        AbstractFactory factory1 = new ConcreteFactory1();
        AbstractProductA productA1 = factory1.createProductA();
        AbstractProductB productB1 = factory1.createProductB();
        productA1.operationA();
        productB1.operationB();

        AbstractFactory factory2 = new ConcreteFactory2();
        AbstractProductA productA2 = factory2.createProductA();
        AbstractProductB productB2 = factory2.createProductB();
        productA2.operationA();
        productB2.operationB();
    }
}
```

以上便是工厂模式的三种子模式的简单描述。每种子模式都有其特点和适用场景，在实际项目中可以根据具体需求选择合适的模式来使用。

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨点赞、分享，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略，敬请关注我的公众号（码农水哥：manongshuige），一起探索技术深度，享受敏捷之美。
