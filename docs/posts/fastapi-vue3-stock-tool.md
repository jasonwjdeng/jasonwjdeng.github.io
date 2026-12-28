---
title: 从0到1：如何用FastAPI+Vue3打造个人股票分析工具
date: 2026-05-01
---

# 从0到1：如何用FastAPI+Vue3打造个人股票分析工具

---
date: 2026-05-01
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

最近水哥在业余时间开发一个玩具项目。一个本地运行的股票分析工具，集成实时行情、技术指标、AI智能分析、模拟交易、自选股监控。数据存在本地，不用担心隐私。

做这个项目的另一个目的是探索AI编程的边界。一个人的项目，想知道AI到底能替代多少工作量，能走到什么程度。这个问题贯穿了整个开发过程，从需求分析到设计，还有最终的实现和测试。

### 技术栈怎么选的

我先让AI推荐，再让我最终拍板，不追新，实用为上。后端用FastAPI + Uvicorn，前端用Vue3 + Vite + Element Plus + ECharts，数据存SQLite，行情源接富途（可切换AkShare），AI服务支持Qwen / DeepSeek / 豆包。

一个人维护的项目，运维成本必须压到最低。SQLite不用装服务，FastAPI几行代码就能起一个带文档的API，Vue3+Vite一条命令起开发服务器。够了。

### 架构长什么样

```plain
backend/
├── main.py              # 入口，注册路由，建表
├── core/config.py      # 配置加载
├── api/                  # 路由层，处理HTTP
│   ├── market.py        # 行情
│   ├── analysis.py      # 指标计算
│   ├── ai_analysis.py  # AI分析
│   └── ...
├── modules/             # 业务逻辑，不碰HTTP
│   ├── ai/             # AI服务（适配器模式）
│   ├── market/         # 行情（策略模式）
│   └── ...
└── db/                  # SQLAlchemy + SQLite
```

前端差不多，views/放页面，components/放组件，api/封装接口调用。

原则就一条：**业务逻辑和HTTP处理严格分开。** modules/里的代码完全不感知自己是被API调用还是被CLI调用，换接口的时候不用改。

### 两个绕不开的设计模式

### 适配器模式：AI服务随时能换

AI供应商这事，换是常态。今年用Qwen，明年可能切DeepSeek，后年发现豆包又出了新模型——这种事完全可能发生。

如果代码里直接写 `qwen.analyze()`，切换就是一场灾难。我选择用适配器模式把变化封装起来：

```python
class AIModelAdapter(ABC):
    @abstractmethod
    def analyze(self, analysis_type: str, stock_code: str, data: Dict) -> Dict:
        pass

    @property
    @abstractmethod
    def provider_name(self) -> str:
        pass
```

然后每个供应商各自实现这个接口：

```python
class QwenAdapter(AIModelAdapter):
    def __init__(self, config: Dict):
        self.api_key = config["api_key"]
        self.model = config.get("model", "qwen-turbo")

    def analyze(self, analysis_type, stock_code, data) -> Dict:
        # 调用Qwen的具体逻辑
        ...

    @property
    def provider_name(self) -> str:
        return "qwen"
```

调用方完全不感知底下是哪个服务商，换个adapter实例就切换了。Prompt加载、错误处理全不用动。

### 策略模式：数据源随时能换

富途要开客户端，且专注港股市场，缺少A股市场的数据；AkShare是爬虫，有频率限制。理想情况是能无缝切换，但两个数据源的接口不一致。

用策略模式抽象出来：

```python
class MarketDataSource:
    def get_quote(self, code: str) -> Dict:
        raise NotImplementedError

    def get_kline(self, code: str, start_date: str = None,
                  end_date: str = None, ktype: str = "K_DAY") -> List[Dict]:
        raise NotImplementedError
```

富途和AkShare各自实现一份，具体用哪个，通过配置文件配置。业务逻辑只依赖接口，不关心实现。

### 实际用起来怎么样

一个窗口看K线和指标，一个窗口让AI做基本面分析，自选股设置价格提醒，模拟账户验证思路。信息不散落在各处了，这个感受很明显。

下次我会展开讲插件化架构的实战细节，重点是适配器和策略模式的完整代码，以及如何新增一个数据源。感兴趣的话，欢迎关注、转发、收藏。

---

> 如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。若您觉得有所收获，不妨点赞、分享，让更多人一同受益。您的支持是我前进的动力。想了解精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略，敬请关注我（码农水哥），一起探索技术深度，享受敏捷之美。
