# 部署记录

## 最新部署 (Anvil 本地网络)

### 合约地址
- **RewardToken 实现合约**: `0x5FbDB2315678afecb367f032d93F642f64180aa3`
- **RewardToken 代理合约**: `0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512`
- **VotingContract 实现合约**: `0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0`
- **VotingContract 代理合约**: `0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9` ⭐

### 重要信息
- **主要交互地址**: `0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9` (VotingContract代理)
- **选举名称**: "2024 Presidential Election"
- **版本**: "1.0.0"
- **部署者**: `0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266`

### 验证命令
```bash
# 查看选举名称
cast call 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9 "electionName()" --rpc-url http://localhost:8545

# 查看版本
cast call 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9 "version()" --rpc-url http://localhost:8545

# 查看候选人数量
cast call 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9 "candidateCount()" --rpc-url http://localhost:8545
```

### 升级准备
升级时需要设置环境变量：
```bash
export PROXY_ADDRESS=0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9
```

## 部署步骤
1. ✅ 部署 RewardToken 实现合约
2. ✅ 部署 RewardToken 代理合约并初始化
3. ✅ 部署 VotingContract 实现合约  
4. ✅ 部署 VotingContract 代理合约并初始化
5. ✅ 转移 RewardToken 所有权给 VotingContract 代理
6. ✅ 验证部署状态

## Gas 使用情况
- 总 Gas 使用: 4,734,654
- 总费用: 0.004029832036237454 ETH