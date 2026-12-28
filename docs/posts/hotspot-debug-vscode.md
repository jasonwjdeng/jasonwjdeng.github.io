---
title: 解密 HotSpot：用 VSCode 本地调试 OpenJDK
date: 2024-04-30
---

# 解密 HotSpot：用 VSCode 本地调试 OpenJDK

---
date: 2024-04-30
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

有时候，我们可能想要深入了解HotSpot虚拟机（VM）的工作原理。为了达到这个目的，我们需要阅读HotSpot的源代码。HotSpot的源码可以在OpenJDK项目中找到。今天，水哥想简要介绍如何编译OpenJDK，并使用Visual Studio Code（VSCode）来调试其源代码。掌握了这些技能，未来我们就可以对HotSpot的任意代码段设置断点并进行调试了。

## 编译 OpenJDK

编译环境：

- macOS Monterey 12.7.4
- XCode 12.4

下载 OpenJDK 源码：

```shell
git clone https://github.com/openjdk/jdk.git
```

进入项目根目录，设置编译参数：

```shell
bash configure --disable-warnings-as-errors \
--with-debug-level=slowdebug --with-jvm-variants=server
```

编译 OpenJDK：

```shell
make images
```

编译成后执行下面的命令看下生成的 JDK 版本：

```shell
./build/*/jdk/bin/java -version
```

如果成功就会有下面类似的输出：

```json
openjdk version "21-internal" 2023-09-19
OpenJDK Runtime Environment (slowdebug build 21-internal-adhoc.shuige.openjdk)
OpenJDK 64-Bit Server VM (slowdebug build 21-internal-adhoc.shuige.openjdk, mixed mode)
```

## 使用 VSCode 调试源码

在 VSCode 安装好 C/C++ 插件, Code Runner, CodeLLDB，打开下载好的 OpenJDK 目录。

点截图的圈圈那里修改 Run and Debug 的配置文件 launch.json：

![](../assets/hotspot-debug-vscode-1.png)

```json
{
  // Use IntelliSense to learn about possible attributes.
  // Hover to view descriptions of existing attributes.
  // For more information, visit: https://go.microsoft.com/fwlink/?linkid=830387
  "version": "0.2.0",
  "configurations": [
    {
      "type": "lldb",
      "request": "launch",
      "name": "Debug",
      "program": "${workspaceFolder}/build/macosx-x86_64-server-slowdebug/jdk/bin/java",
      "args": ["-version"],
      "cwd": "${workspaceFolder}"
    }
  ]
}
```

在 `src/java.base/share/native/launcher/main.c` 的 main 方法中设置断点：

![](../assets/hotspot-debug-vscode-2.png)

运行 Debug 将进入到上面的 main 方法，这就是 java 命令的入口：

![](../assets/hotspot-debug-vscode-3.png)

跑完剩下的代码将在 Debug 控制台会有下面类似的输出：

```json
openjdk version "21-internal" 2023-09-19
OpenJDK Runtime Environment (slowdebug build 21-internal-adhoc.shuige.openjdk)
OpenJDK 64-Bit Server VM (slowdebug build 21-internal-adhoc.shuige.openjdk, mixed mode)
```

今天讲了如何编译 OpenJDK 和用 VSCode 调试代码，希望大家喜欢~

参考资料

https://github.com/openjdk/jdk

https://openjdk.org/groups/build/doc/building.html

https://wiki.openjdk.org/display/Build/Supported+Build+Platforms

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。
>
> 若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。
>
> 想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我的公众号（**码农水哥：manongshuige**），一起探索技术深度，享受敏捷之美。
