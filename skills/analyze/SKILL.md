---
name: analyze
description: 分析指定功能模块的代码，思考方案，整理为 Markdown 文档保存到资料目录
user-invocable: true
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash, Write, Agent
argument-hint: <功能模块描述>
effort: max
---

用户会描述一个功能模块或需求，你需要完成以下流程：

## 1. 分析代码

- 根据用户描述，在当前项目中定位相关代码文件
- 深入阅读和理解相关代码的实现逻辑、数据流、依赖关系
- 如果涉及多个模块，梳理模块间的调用关系

## 2. 思考方案

- 基于代码分析，结合用户的需求，设计实现方案
- 考虑现有架构、编码规范、边界情况
- 如有多种方案，列出各方案的优劣对比

## 3. 输出文档

- 将分析结果和方案整理为结构清晰的 Markdown 文档
- 文档应包含：背景/现状分析、方案设计、关键实现细节、注意事项等
- 文件名根据功能模块自动生成，使用中文短横线命名，如 `用户权限-方案.md`
- 保存到 `$DOCS_DIR` 目录下（默认 `~/Documents/docs/`，可通过环境变量自定义）
- 保存前告知用户文件名，确认后再写入

## 输入

$ARGUMENTS
