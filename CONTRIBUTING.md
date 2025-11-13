# 贡献指南

感谢你对区块链投票系统项目的关注！我们欢迎各种形式的贡献。

## 🤝 如何贡献

### 报告 Bug

如果你发现了 bug，请：

1. 检查 [Issues](../../issues) 确认问题尚未被报告
2. 创建新的 Issue，包含：
   - 清晰的标题和描述
   - 重现步骤
   - 预期行为 vs 实际行为
   - 环境信息（Foundry版本、操作系统等）

### 提出功能请求

1. 检查现有的 Issues 和 Pull Requests
2. 创建新的 Issue 描述你的想法
3. 解释为什么这个功能有用

### 代码贡献

1. **Fork 项目**
   ```bash
   git clone https://github.com/your-username/voting-contract.git
   cd voting-contract
   ```

2. **创建功能分支**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **设置开发环境**
   ```bash
   forge install
   forge build
   ```

4. **进行更改**
   - 遵循现有的代码风格
   - 添加必要的测试
   - 更新文档

5. **运行测试**
   ```bash
   forge test
   forge fmt --check
   ```

6. **提交更改**
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   ```

7. **推送并创建 PR**
   ```bash
   git push origin feature/your-feature-name
   ```

## 📝 代码规范

### Solidity 代码风格

- 使用 4 个空格缩进
- 函数名使用 camelCase
- 常量使用 UPPER_CASE
- 合约名使用 PascalCase
- 添加详细的 NatSpec 注释

### 提交信息格式

使用 [Conventional Commits](https://www.conventionalcommits.org/) 格式：

```
type(scope): description

[optional body]

[optional footer]
```

类型包括：
- `feat`: 新功能
- `fix`: 修复 bug
- `docs`: 文档更新
- `style`: 代码格式化
- `refactor`: 重构
- `test`: 测试相关
- `chore`: 构建过程或辅助工具的变动

### 测试要求

- 所有新功能必须包含测试
- 测试覆盖率应保持在 90% 以上
- 使用描述性的测试名称

## 🔍 代码审查

所有的 Pull Request 都需要经过代码审查：

1. 自动化测试必须通过
2. 至少一个维护者的批准
3. 解决所有审查意见

## 📋 开发流程

1. **Issue 讨论**: 大的更改请先创建 Issue 讨论
2. **分支策略**: 从 `main` 分支创建功能分支
3. **小步提交**: 保持提交的原子性和逻辑性
4. **文档更新**: 更新相关文档和 README

## 🛡️ 安全考虑

- 智能合约的更改需要特别谨慎
- 考虑 gas 优化和安全最佳实践
- 重大更改建议进行安全审计

## 📞 获取帮助

如果你需要帮助：

1. 查看现有的 Issues 和文档
2. 在 Issue 中提问
3. 联系项目维护者

感谢你的贡献！🎉