---
title: 使用 Cucumber 做 Java 自动化测试
date: 2024-05-19
---

# 使用 Cucumber 做 Java 自动化测试

---
date: 2024-05-19
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天水哥想聊聊如何用 Cucumber 做 Java 的自动化测试。

## 概念

Cucumber是一个开源的遵循 BDD 风格的自动化测试框架。它使用 Gherkin 语言来编写测试用例，然后这些测试用例可以被转换为自动化测试脚本。

Cucumber的主要目标是促进开发人员、测试人员和非技术团队成员之间的沟通和协作。  
Gherkins 是一种语法定义，写在 feature 文件中。  
Cucumber 解析 feature 文件，把对应的 Step Definitions 和代码连接起来，执行代码。

Cucumber 支持多种测试框架，包括 JUnit4、JUnit5、TestNG。

## 使用场景

Cucumber 的使用很广泛，包括 API 测试、功能和非功能性测试、集成测试、验收测试、回归测试、CI 持续集成。

## 引入依赖

添加以下依赖到 pom.xml 文件：

```xml
<dependency>
	<groupId>io.cucumber</groupId>
	<artifactId>cucumber-java</artifactId>
	<version>${cucumber.version}</version>
	<scope>test</scope>
</dependency>
```

## 编写测试用例

编写测试用例文件 demo.feature：

```plain
Feature: Validate HTTPBin GET Response

  Scenario: Validate the response from HTTPBin GET request
    Given the HTTPBin service is up and running
    When a GET request is made to "http://httpbin.org/get"
    Then the response status should be 200
    And the response should contain the "args" property
    And the response should contain the "headers" property
    And the response should contain the "origin" property
```

定义 Step Definitions，把 feature 文件的每一个 Step 都跟 Java 测试代码连接起来：

```java
public class Stepdefs {
    // ...
    
    @Before
    public void setup(Scenario scenario) {
        client = HttpClient.newHttpClient();
        request = HttpRequest.newBuilder().uri(URI.create("http://httpbin.org/get")).build();
    }

    @Given("the HTTPBin service is up and running")
    public void the_HTTPBin_service_is_up_and_running() {
        // This step is just a placeholder. In a real test, you might check the service status.
    }

    @When("a GET request is made to {string}")
    public void a_GET_request_is_made_to(String url) throws IOException, InterruptedException {
        //...
    }

    @Then("the response status should be {int}")
    public void the_response_status_should_be(int expectedStatus) {
        assertEquals(expectedStatus, response.statusCode());
    }

    @And("the response should contain the {string} property")
    public void the_response_should_contain_the_property(String property)
    throws JsonProcessingException {
        JsonNode jsonResponse = objectMapper.readTree(response.body());
        assertTrue(jsonResponse.has(property));
    }
}
```

## 运行 Cucumber

运行 Cucumber 有几种方式：Java 命令行、JUnit4/5（通过 Maven test）。

### 命令行

使用 Java 命令行运行 Cucumber 测试可以用下面类似的格式：

```shell
java -cp "path/to/each/jar:path/to/compiled/.class/files" io.cucumber.core.cli.Main /path/to/your/feature/files --glue hellocucumber --glue anotherpackage
```

上述方式比较少用，通常我们都是通过 Maven test 去调用 JUnit 的测试代码。

### JUnit4

需要在 pom.xml 文件引入依赖：

```xml
<dependency>
	<groupId>io.cucumber</groupId>
	<artifactId>cucumber-junit</artifactId>
	<version>${cucumber.version}</version>
	<scope>test</scope>
</dependency>
```

编写测试入口类：

```java
package com.example;

import io.cucumber.junit.Cucumber;
import io.cucumber.junit.CucumberOptions;
import org.junit.runner.RunWith;

@RunWith(Cucumber.class)
@CucumberOptions(glue = "com.example.application.one", features = "classpath:com/example/application.one")
public class RunCucumberTest {
}
```

然后就可以通过 Maven 命令运行 JUnit 测试。

### JUnit5

本文示例用了 JUnit4。JUnit5 的方式不再叙述，感兴趣请详见：  
<https://cucumber.io/docs/cucumber/api/?lang=java#running-cucumber>

### Maven

定义好 Maven test 要运行的入口类：

```xml
<plugin>  
  <groupId>org.apache.maven.plugins</groupId>  
  <artifactId>maven-surefire-plugin</artifactId>  
  <configuration>
    <includes>  
      <include>**/RunCucumberTest.java</include>  
    </includes>
  </configuration>
</plugin>
```

执行 Maven test 命令：

```shell
mvn clean test
```

输出结果类似这样：

```plain
// 这里省略了很多无用的输出
[INFO] --- surefire:3.2.2:test (default-test) @ cucumber-junit4 ---
[INFO] Using auto detected provider org.apache.maven.surefire.junit4.JUnit4Provider
[INFO] 
[INFO] -------------------------------------------------------
[INFO]  T E S T S
[INFO] -------------------------------------------------------
[INFO] Running org.example.RunCucumberTest
[INFO] Tests run: 1, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 1.773 s -- in org.example.RunCucumberTest
[INFO] 
[INFO] Results:
[INFO] 
[INFO] Tests run: 1, Failures: 0, Errors: 0, Skipped: 0
[INFO] 
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
[INFO] Total time:  4.527 s
[INFO] Finished at: 2024-05-18T23:21:54+08:00
[INFO] ------------------------------------------------------------------------
```

生成的 test report 类似这样：

![](../assets/cucumber-java-testing-1.png)

水哥把一个完整的能运行成功的示例代码放到 GitHub，有需要请自取：

<https://github.com/jasonwjdeng/java-blog-demo/tree/main/cucumber-junit4>

## 参考资料

https://github.com/cucumber/cucumber-jvm/tree/main/cucumber-java

https://cucumber.io/docs/cucumber/api/?lang=java

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
