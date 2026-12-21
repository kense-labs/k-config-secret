# 敏感配置引用接口草案

建议导入名为 `config_secret`。以下为讨论用伪签名，未承诺 K ABI。

```text
put_secret(store, ns, key, value) -> bool
has_secret(store, ns, key) -> bool
remove_secret(store, ns, key) -> bool
is_secret_ref(expr) -> bool
resolve_secret(store, expr, out) -> i64
redact_secret(out) -> const u8[:]
secret_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 配置层与字段声明，首个夹具使用「为敏感配置引用构造最小有效配置层与字段声明，调用 resolve_secret。对照组覆盖默认值、空文件和显式覆盖」 |
| 成功 | 返回配置结果及来源，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。同层冲突返回键路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
