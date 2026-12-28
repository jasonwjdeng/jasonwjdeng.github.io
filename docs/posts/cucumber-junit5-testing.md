---
title: 使用 Cucumber+JUnit5 做 Java 自动化测试
date: 2024-08-16
---

# 使用 Cucumber+JUnit5 做 Java 自动化测试

---
date: 2024-08-16
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

今天水哥想聊聊如何用 Cucumber+JUnit5 做 Java 的自动化测试。

之前我有一篇关于介绍用 Cucumber 做 Java 自动化测试的文章，当时用了 JUnit4 做例子。今天这篇算是续篇，把 JUnit5 的实现给补上。

## 引入依赖

添加以下依赖到 pom.xml 文件：

```xml
<dependency>
    <groupId>io.cucumber</groupId>
    <artifactId>cucumber-java</artifactId>
    <version>${cucumber.version}</version>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>io.cucumber</groupId>
    <artifactId>cucumber-junit-platform-engine</artifactId>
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

## 与 JUnit5 集成

需要在 pom.xml 文件引入依赖：

```xml
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter-api</artifactId>
    <version>${junit-jupiter.version}</version>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter-engine</artifactId>
    <version>${junit-jupiter.version}</version>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.junit.platform</groupId>
    <artifactId>junit-platform-suite</artifactId>
    <version>${junit-platform.version}</version>
    <scope>test</scope>
</dependency>
```

编写测试入口类：

```java
package org.example;

import static io.cucumber.core.options.Constants.GLUE_PROPERTY_NAME;
import static io.cucumber.core.options.Constants.PLUGIN_PROPERTY_NAME;

import lombok.extern.slf4j.Slf4j;
import org.junit.platform.suite.api.*;

@Slf4j
@Suite
@IncludeEngines("cucumber")
@SelectClasspathResource(".")
@ConfigurationParameter(key = GLUE_PROPERTY_NAME, value = "org.example")
@ConfigurationParameter(key = PLUGIN_PROPERTY_NAME, value = "pretty,html:target/demo-report.html")
public class RunCucumberTest {}
```

然后就可以通过 Maven 命令运行 JUnit 测试：

```shell
mvn clean test
```

完整的示例代码：

https://github.com/jasonwjdeng/java-blog-demo/tree/main/cucumber-junit5

## 参考资料

https://cucumber.io/docs/installation/java/#junit-5-integration

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
