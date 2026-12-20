# k-identity-saml

K0488 · 联合身份断言 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

SAML 2.0 联合身份断言校验：验证签发者、受众匹配、签名有效位及 NotBefore/NotOnOrAfter 时钟偏移窗口。

## 架构与安装

根门面 [`identity_saml.k`](identity_saml.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import identity_saml;`：

```sh
k add kense-labs/k-identity-saml --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](identity_saml.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：有效断言、受众失配、签名无效、未生效与已过期时刻组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
