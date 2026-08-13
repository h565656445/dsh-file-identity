---
name: dsh-file-identity
description: Win32 句柄文件身份与反重解析点逃逸校验技能 / Skill for Win32-handle file identity and reparse-point escape checks
---

# Hermes 文件身份 / Hermes File Identity

本技能用于文件身份校验：以句柄解析最终路径，拒绝 junction/symlink 逃逸，并断言句柄与期望路径绑定一致。

This skill covers file identity verification: resolving final paths from handles, refusing junction/symlink escapes, and asserting handle-to-path binding.

## When to use / 何时使用

需要以句柄安全读取文件、校验路径绑定或防止重解析点逃逸时。

Use when reading files safely by handle, verifying path binding, or preventing reparse-point escapes.

## Workflow / 工作流

1. 打开文件句柄（只读共享）。
2. 用 Assert-HermesFileHandlePath 断言最终路径。
3. 读取后释放句柄。

## References / 参考

- 项目 README: 见仓库根目录
- 作者: h565656445 (GitHub)