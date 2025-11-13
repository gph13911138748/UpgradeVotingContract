# 区块链投票系统 (Blockchain Voting System)

基于以太坊的透明、安全、不可篡改的投票智能合约系统。

## 🚀 功能特性

- **透明投票**: 所有投票记录公开透明，可验证
- **安全防护**: 防止重复投票，确保一人一票
- **奖励机制**: 投票者获得代币奖励
- **可升级架构**: 使用代理模式，支持合约升级
- **候选人管理**: 动态添加和管理候选人

## 📋 技术栈

- **Solidity ^0.8.22**: 智能合约开发语言
- **Foundry**: 以太坊开发框架
- **OpenZeppelin**: 安全的智能合约库
- **ERC1967**: 透明代理升级模式

## 🏗️ 项目结构

```
voting-contract/
├── src/                    # 智能合约源码
│   ├── VotingContract.sol     # 主投票合约
│   ├── VotingContractV2.sol   # V2升级版本
│   ├── RewardToken.sol        # 奖励代币合约
│   └── IVotingContract.sol    # 接口定义
├── script/                 # 部署和升级脚本
│   ├── Deploy.s.sol          # 部署脚本
│   └── Upgrade.s.sol         # 升级脚本
├── test/                   # 测试文件
│   └── VotingContract.t.sol  # 合约测试
├── lib/                    # 依赖库
└── scripts/                # 便捷脚本
    ├── deploy.sh             # 部署脚本
    └── upgrade.sh            # 升级脚本
```

## 🛠️ 快速开始

### 环境要求

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Git

### 安装依赖

```bash
# 克隆项目
git clone <your-repo-url>
cd voting-contract

# 安装 Foundry 依赖
forge install

# 编译合约
forge build
```

### 本地开发

1. **启动本地区块链**
```bash
anvil
```

2. **设置环境变量**
```bash
cp .env.example .env
# 编辑 .env 文件，设置你的私钥
```

3. **部署合约**
```bash
# 使用便捷脚本
./scripts/deploy.sh

# 或者直接使用 forge
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast -vvvv
```

4. **运行测试**
```bash
forge test
```

## 📝 合约接口

### 主要功能

```solidity
// 添加候选人
function addCandidate(string memory name) external onlyOwner

// 投票
function vote(uint256 candidateId) external

// 查看候选人信息
function CheckCandidate(uint256 id) external view returns (string memory, uint256)

// 查看投票状态
function hasVoted(address voter) external view returns (bool)
```

### 奖励代币

```solidity
// 铸造奖励代币 (仅所有者)
function mint(address to, uint256 amount) external onlyOwner
```

## 🔄 合约升级

系统支持透明代理升级模式：

```bash
# 设置代理合约地址
export PROXY_ADDRESS=0x你的代理合约地址

# 执行升级
./scripts/upgrade.sh
```

## 🧪 测试

```bash
# 运行所有测试
forge test

# 运行特定测试
forge test --match-test testVote

# 生成覆盖率报告
forge coverage

# 生成 gas 报告
forge test --gas-report
```

## 📊 部署信息

查看 [DEPLOYMENT.md](./DEPLOYMENT.md) 获取最新的部署地址和详细信息。

## 🔧 开发工具

### 常用命令

```bash
# 编译合约
forge build

# 格式化代码
forge fmt

# 检查合约大小
forge build --sizes

# 与合约交互
cast call <合约地址> "functionName()" --rpc-url <RPC_URL>
```

### 验证合约

```bash
# 在测试网上验证合约
forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
```

## 🤝 贡献指南

1. Fork 项目
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## ⚠️ 安全提醒

- 永远不要将私钥提交到版本控制系统
- 在主网部署前请进行充分测试
- 建议进行专业的安全审计

## 📞 联系方式

如有问题或建议，请提交 Issue 或联系项目维护者。

---

**注意**: 这是一个教育和演示项目，请在生产环境使用前进行充分的安全审计。