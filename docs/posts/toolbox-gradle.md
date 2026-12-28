---
title: 码农兵器谱：Gradle
series: 码农兵器谱
order: 2
date: 2024-10-01
---

# 码农兵器谱：Gradle

---
date: 2024-10-01
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

水哥最近接触了一个 Java project，用的是 gradle 做 build tool。之前一直用的是 maven，虽然多年前的 Android 项目也折腾过 gradle，但也没认真琢磨过。趁这次机会，简单学习了 gradle 的用法，特此写这篇文章以作记录。

## Gradle Core

![](../assets/toolbox-gradle-1.png)

<https://docs.gradle.org/current/userguide/img/gradle-basic-1.png>

### Settings File

每个 Gradle 项目都有一个 settings.gradle 文件，这是整个项目的入口。文件内容包含了项目名称和子项目。

```groovy
//settings.gradle
rootProject.name = 'root-project'   

include('sub-project-a')            
include('sub-project-b')
include('sub-project-c')
```

### Build File

每个子项目都有一个 build.gradle 的脚本，定义了 configuration, tasks, 和 plugins.

```groovy
//build.gradle
plugins {
    id 'application'                
}

application {
    mainClass = 'com.example.Main'  
}
```

### Gradle Wrapper

Gradle 官方推荐使用 Gradle Wrapper 执行所有的 Gradle build。Wrapper 包含了一个特定版本的可执行 jar 包，在第一次执行 Gradle build 的时候会自动下载到本地。

![](../assets/toolbox-gradle-2.png)

<https://docs.gradle.org/current/userguide/img/wrapper-workflow.png>

### 生成 Wrapper

初次生成 wrapper 的时候需要依赖一个已安装的 Gradle 运行时。生成 wrapper 后，便不再依赖这个运行时了。wrapper 的版本可以跟运行时的版本不一样，具体版本可以在命令行指定。

```bash
gradle wrapper --gradle-version 8.10 --distribution-type all
```

### Wrapper 目录结构

```bash
.
├── gradle
│   └── wrapper
│       ├── gradle-wrapper.jar  
│       └── gradle-wrapper.properties   
├── gradlew 
└── gradlew.bat
```

如果需要更新 wrapper 版本，运行下面的命令，不要手工改 wrapper 的文件。

```bash
./gradlew --version
./gradlew wrapper --gradle-version 7.2
```

## 常用命令

### 执行构建

```bash
# use gradle cli:
gradle build
# use gradle wrapper:
./gradlew build
# compare to maven cli:
# mvn build
```

### 查看依赖

```bash
./gradlew dependencies
# compare to maven cli:
# mvn dependency:tree
```

### 运行测试

```bash
# run test, but cannot run for the 2nd time if no update on test files
./gradlew test --tests RunCucumberTest --info -Pcucumber.filter.tags="@example"
# compare to maven cli:
# mvn test

# force to rerun all tasks, including test
./gradlew test --tests RunCucumberTest --rerun-tasks --info -Pcucumber.filter.tags="@example"
# compare to maven cli:
# mvn test

# clean test output in order to rerun test
./gradlew cleanTest test --tests RunCucumberTest --info -Pcucumber.filter.tags="@example"
# compare to maven cli:
# mvn clean test
```

### Remote Debug

很多时候需要在 Idea 做 remote debug，这时候需要加入额外的 jvm 参数。

```bash
./gradlew cleanTest test --tests RunCucumberTest --info -Pcucumber.filter.tags="@example" -Dorg.gradle.jvmargs='-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005'
```

本文完整的示例代码已放到 github，有需要的同学请自取：

<https://github.com/jasonwjdeng/java-blog-demo/tree/main/cucumber-junit5-gradle>

## 参考资料

<https://gradle.org>

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我（**码农水哥**），一起探索技术深度，享受敏捷之美。
