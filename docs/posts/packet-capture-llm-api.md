---
title: 抓包分析：看懂 LLM API 的字段与账单
date: 2026-12-31
---

# 抓包分析：看懂 LLM API 的字段与账单

---
date: 2026-12-31
---

代码如诗，你我皆为诗人。大家好，我是水哥，一个在软件开发领域深耕多年的资深工程师。

当今AI应用开发当道，后端开发已经从小甜甜变成路边一条了。水哥当然不甘落后于人，就算一条底裤一张厕纸。。。得啦得啦，过往的老手艺如今也大有用处。水哥今天就用 curl 手搓两轮 Function Calling，把 LLM API 返回里的每个字段看明白。

## 一、实验环境

- 入口：阿里云百炼工作空间专属的 OpenAI 兼容地址。
- 模型：`deepseek-v4.1-flash-1017`。
- 方式：纯 curl，不引任何 SDK。

任务很简单。用户问一句「查询当前北京时间」。模型要自己决定调 `get_beijing_time`，再把工具返回的时间组织成一句话答上来。

## 二、强制模型调工具

请求里放一个工具定义，把 `tool_choice` 设成 `required`。

```bash
curl -sS "https://<workspace-id>.cn-beijing.maas.aliyuncs.com/compatible-mode/v1/chat/completions" \
  -H "Authorization: Bearer $DASHSCOPE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "deepseek-v4.1-flash-1017",
    "messages": [
      {
        "role": "user",
        "content": "查询当前北京时间"
      }
    ],
    "tools": [
      {
        "type": "function",
        "function": {
          "name": "get_beijing_time",
          "description": "获取北京时间",
          "parameters": {
            "type": "object",
            "properties": {},
            "required": []
          }
        }
      }
    ],
    "tool_choice": "required",
    "max_tokens": 256
  }'
```

返回如下。

```json
{
  "id": "e83317ce-a3c7-9066-adc6-2be14fff5edb",
  "object": "chat.completion",
  "created": 1798601257,
  "model": "deepseek-v4.1-flash-1017",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "",
        "reasoning_content": "The user wants the current Beijing time. I should call the tool.",
        "tool_calls": [
          {
            "index": 0,
            "id": "call_00_fwNCzOmcpttcqIyotkU69280",
            "type": "function",
            "function": {
              "name": "get_beijing_time",
              "arguments": "{}"
            }
          }
        ]
      },
      "logprobs": null,
      "finish_reason": "tool_calls"
    }
  ],
  "system_fingerprint": null,
  "usage": {
    "prompt_tokens": 278,
    "completion_tokens": 39,
    "total_tokens": 317,
    "prompt_tokens_details": {
      "cached_tokens": 0,
      "image_tokens": 0,
      "text_tokens": 278
    },
    "completion_tokens_details": {
      "reasoning_tokens": 14,
      "text_tokens": 24
    }
  }
}
```

这一段里有四个坑。

## 三、第一轮返回里，四个必须记住的细节

**第一，`content` 是空字符串 `""`，不是 `null`。** 按「`content` 不为空就当回答」来判断，你会把这一轮当成空回复。判要不要调工具，只看 `tool_calls` 非空，再对照 `finish_reason: "tool_calls"`。

**第二，顶层 `id` 和 `tool_calls[].id` 不是同一个 id。** 顶层 `e83317ce-a3c7-9066-adc6-2be14fff5edb` 是这次响应的编号。你要原样回填的是 `call_00_fwNCzOmcpttcqIyotkU69280`。

**第三，`arguments` 是字符串，不是对象。** 这一轮返回 `"{}"`。你要先反序列化，再传给工具。`index: 0` 给并行工具调用和流式分片预留。代码要遍历整个 `tool_calls` 数组，不能只取 `[0]`。

**第四，`tool_choice: "required"` 下一轮必须撤掉。** 这一轮用它强制模型出工具调用。下一轮还留着，模型会继续调工具，进入死循环。

## 四、回填工具结果

messages 变成三条。第一条是原来的 user。第二条是完整的 assistant 消息，保留 `content: ""` 和 `tool_calls`。第三条是 `role: "tool"`，`tool_call_id` 原样填 `call_00_fwNCzOmcpttcqIyotkU69280`，`content` 填工具执行结果 `2026-12-30 11:32:39`。`tool_choice` 改成 `"auto"`。完整命令如下。

```bash
curl -sS "https://<workspace-id>.cn-beijing.maas.aliyuncs.com/compatible-mode/v1/chat/completions" \
  -H "Authorization: Bearer $DASHSCOPE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "deepseek-v4.1-flash-1017",
    "messages": [
      {
        "role": "user",
        "content": "查询当前北京时间"
      },
      {
        "role": "assistant",
        "content": "",
        "tool_calls": [
          {
            "id": "call_00_fwNCzOmcpttcqIyotkU69280",
            "type": "function",
            "function": {
              "name": "get_beijing_time",
              "arguments": "{}"
            }
          }
        ]
      },
      {
        "role": "tool",
        "tool_call_id": "call_00_fwNCzOmcpttcqIyotkU69280",
        "content": "2026-12-30 11:32:39"
      }
    ],
    "tools": [
      {
        "type": "function",
        "function": {
          "name": "get_beijing_time",
          "description": "获取北京时间",
          "parameters": {
            "type": "object",
            "properties": {},
            "required": []
          }
        }
      }
    ],
    "tool_choice": "auto",
    "max_tokens": 256
  }'
```

返回如下。

```json
{
  "id": "6a656505-07af-93ac-b99c-64473103ac69",
  "object": "chat.completion",
  "created": 1798601830,
  "model": "deepseek-v4.1-flash-1017",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "当前北京时间是 **2026年12月30日 11:32:39**（星期三）。",
        "reasoning_content": ""
      },
      "logprobs": null,
      "finish_reason": "stop"
    }
  ],
  "system_fingerprint": null,
  "usage": {
    "prompt_tokens": 326,
    "completion_tokens": 23,
    "total_tokens": 349,
    "prompt_tokens_details": {
      "cached_tokens": 320,
      "image_tokens": 0,
      "text_tokens": 326
    },
    "completion_tokens_details": {
      "reasoning_tokens": 0,
      "text_tokens": 22
    }
  }
}
```

这一轮 `reasoning_content` 是 `""`，`reasoning_tokens` 是 0。第一轮这两个字段分别是英文思考文本和 14。**思考按轮触发，每轮的 token 不固定。**

## 五、账单只按顶层 token 对账

下面统一按忙时单价算，方便比较。输入 2，输出 8，缓存命中输入 0.04，单位都是元每百万 token。


| 轮次   | 输入计费                              | 输出计费          | 小计          |
| :------- | :-------------------------------------- | :------------------ | :-------------- |
| 第一轮 | 278×2 = 0.000556                     | 39×8 = 0.000312  | 0.000868 元   |
| 第二轮 | (326−320)×2 + 320×0.04 = 0.0000248 | 23×8 = 0.000184  | 0.0002088 元  |
| 合计   | 0.0005808（≈54%）                    | 0.000496（≈46%） | ≈0.001077 元 |

**细分项加起来对不上顶层。** 第一轮 `reasoning_tokens: 14` + `text_tokens: 24` = 38，`completion_tokens` 是 39。第二轮 0 + 22 = 22，`completion_tokens` 是 23。两轮都差 1。对账只用顶层 `prompt_tokens` 和 `completion_tokens`。

两轮合计 0.0010768 元，输入 0.0005808 元，占 54%，输出 0.000496 元，占 46%。省钱靠缓存。第二轮 `cached_tokens: 320`，326 个输入 token 里只有 6 个按全价计费，这一轮输入花 0.0000248 元。输出按 8 元每百万 token 计费，包含思维链和答案。

## 六、最后几句

**第一，手写一遍请求，能看清四个字段。** `content` 是空串。`tool_call_id` 填 `tool_calls[].id`。`arguments` 要先反序列化。`required` 下一轮得撤。

**第二，对账只按顶层 token。** 顶层 `completion_tokens` 比细分项之和多 1，用细分项算费用就对不上账单。

如果您在技术探索的旅途中偶遇了这篇文章，水哥感到十分荣幸。感谢您抽出宝贵时间阅读至此。

若您觉得有所收获，不妨**点赞、分享**，让更多人一同受益。您的支持是我前进的动力。

想了解**精粹的软件开发技术、前沿的云计算实践、高效的敏捷管理策略**，敬请关注我的公众号（**码农水哥：manongshuige**），一起探索技术深度，享受敏捷之美。
